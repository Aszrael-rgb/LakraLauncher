import hmac
import os
from contextlib import asynccontextmanager
from uuid import UUID

import uvicorn
from fastapi import Depends, FastAPI, Header, HTTPException, Query
from pydantic import AnyHttpUrl, BaseModel, ConfigDict, Field, field_validator

from app.database import (
    catalog_age_seconds,
    get_catalog,
    init_db,
    is_catalog_stale,
    replace_catalog,
)
from app.scrapers import SCRAPERS

CATALOG_MAX_AGE_SECONDS = 6 * 60 * 60

LIVE_SEARCH_SOURCE_IDS = {
    "9f3e1d88-0af4-4a5f-a51c-0a6cd52f0f11",  # GOG
    "c1e726dc-a1c9-4f83-b81e-3d1f04f8d131",  # SteamRip
    "45b31b49-11dd-4b7d-b3b7-659d295e5aa8",  # SteamUnlocked
    "6b0f5c2e-3d47-4e8a-9c1f-7a2d8e4b9f63",  # PiviGames
}


class CatalogGame(BaseModel):
    model_config = ConfigDict(extra="forbid")

    id: str = Field(min_length=1, max_length=512)
    title: str = Field(min_length=1, max_length=120)
    url: AnyHttpUrl
    cover_url: AnyHttpUrl | None = Field(default=None, alias="coverUrl")

    @field_validator("id", "title")
    @classmethod
    def reject_blank_values(cls, value: str) -> str:
        if not value.strip():
            raise ValueError("El campo no puede estar vacío.")
        return value.strip()

    @field_validator("url", "cover_url")
    @classmethod
    def require_https_without_credentials(cls, value: AnyHttpUrl | None) -> AnyHttpUrl | None:
        if value is not None and (
            value.scheme != "https" or value.username is not None or value.password is not None
        ):
            raise ValueError("Las URLs de catálogos y carátulas deben usar HTTPS sin credenciales.")
        return value


class CatalogSync(BaseModel):
    model_config = ConfigDict(extra="forbid")

    source_name: str = Field(min_length=1, max_length=40, alias="sourceName")
    games: list[CatalogGame] = Field(max_length=120)

    @field_validator("source_name")
    @classmethod
    def reject_blank_source_name(cls, value: str) -> str:
        if not value.strip():
            raise ValueError("El nombre de la fuente no puede estar vacío.")
        return value.strip()


@asynccontextmanager
async def lifespan(_: FastAPI):
    init_db()
    yield


app = FastAPI(title="Corner Local Catalog API", docs_url=None, redoc_url=None, lifespan=lifespan)


def authorize_catalog_request(authorization: str | None = Header(default=None)) -> None:
    expected_token = os.environ.get("CORNER_API_TOKEN")
    if not expected_token:
        raise HTTPException(status_code=503, detail="El servicio local no está configurado.")
    if not authorization or not hmac.compare_digest(
        authorization, f"Bearer {expected_token}"
    ):
        raise HTTPException(status_code=401, detail="Autorización requerida.")


@app.get("/health", dependencies=[Depends(authorize_catalog_request)])
def health() -> dict[str, str]:
    return {"status": "online"}


@app.get("/sources", dependencies=[Depends(authorize_catalog_request)])
def list_sources() -> dict[str, list[dict[str, str]]]:
    return {
        "sources": [
            {"id": source_id, "name": source_name}
            for source_id, (source_name, _) in SCRAPERS.items()
        ]
    }


@app.post("/scrapers/{source_id}/refresh", dependencies=[Depends(authorize_catalog_request)])
def refresh_scraper(source_id: UUID, query: str = Query(default="", max_length=120)) -> dict[str, int]:
    source = SCRAPERS.get(str(source_id))
    if source is None:
        raise HTTPException(status_code=404, detail="Fuente desconocida.")
    source_name, scraper = source
    games = scraper(query)
    replace_catalog(
        str(source_id),
        source_name,
        [
            {
                "id": game["id"],
                "title": game["title"],
                "url": game["url"],
                "cover_url": game.get("cover_url"),
            }
            for game in games
        ],
    )
    return {"saved": len(games)}


@app.get("/catalog/{source_id}", dependencies=[Depends(authorize_catalog_request)])
def read_catalog(
    source_id: UUID,
    query: str = Query(default="", max_length=120),
    limit: int = Query(default=120, ge=1, le=120),
) -> dict[str, list[dict[str, object]]]:
    source_key = str(source_id)
    source = SCRAPERS.get(source_key)

    # These sources contain far more games than the local 120-item cache.
    # Search the source directly so matches outside the initial page are found.
    if query.strip() and source_key in LIVE_SEARCH_SOURCE_IDS and source is not None:
        _, scraper = source
        return {
            "games": [
                {
                    "id": game["id"],
                    "title": game["title"],
                    "url": game["url"],
                    **({"coverUrl": game["cover_url"]} if game.get("cover_url") else {}),
                }
                for game in scraper(query)[:limit]
            ]
        }

    games = get_catalog(source_key, query, limit)
    # Re-scraping on every request made each store search take seconds, even
    # when the cache was fresh; only refresh an empty or stale catalog, or one
    # written by older scrapers (see CATALOG_CACHE_VERSION).
    age = catalog_age_seconds(source_key)
    is_stale = (
        age is None or age > CATALOG_MAX_AGE_SECONDS or is_catalog_stale(source_key)
    )
    if source is not None and (not games or is_stale):
        source_name, scraper = source
        try:
            scraped = scraper("")
        except Exception:
            # Serve the old cache rather than failing when the site is down.
            if games:
                return {"games": games}
            raise
        replace_catalog(
            source_key,
            source_name,
            [
                {
                    "id": game["id"],
                    "title": game["title"],
                    "url": game["url"],
                    "cover_url": game.get("cover_url"),
                }
                for game in scraped
            ],
        )
        games = get_catalog(source_key, query, limit)
    return {"games": games}


@app.put("/catalog/{source_id}", dependencies=[Depends(authorize_catalog_request)])
def sync_catalog(source_id: UUID, payload: CatalogSync) -> dict[str, int]:
    games = [
        {
            "id": game.id,
            "title": game.title,
            "url": str(game.url),
            "cover_url": str(game.cover_url) if game.cover_url else None,
        }
        for game in payload.games
    ]
    replace_catalog(str(source_id), payload.source_name, games)
    return {"saved": len(games)}


if __name__ == "__main__":
    uvicorn.run(
        app,
        host="127.0.0.1",
        port=int(os.environ.get("CORNER_API_PORT", "18765")),
        access_log=False,
        log_level="warning",
        workers=1,
    )
