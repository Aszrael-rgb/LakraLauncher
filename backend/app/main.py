import hmac
import os
from contextlib import asynccontextmanager
from uuid import UUID

import uvicorn
from fastapi import Depends, FastAPI, Header, HTTPException, Query
from pydantic import AnyHttpUrl, BaseModel, ConfigDict, Field, field_validator

from app.database import get_catalog, init_db, replace_catalog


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


@app.get("/catalog/{source_id}", dependencies=[Depends(authorize_catalog_request)])
def read_catalog(
    source_id: UUID,
    query: str = Query(default="", max_length=120),
    limit: int = Query(default=120, ge=1, le=120),
) -> dict[str, list[dict[str, object]]]:
    return {"games": get_catalog(str(source_id), query, limit)}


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
        port=18765,
        access_log=False,
        log_level="warning",
        workers=1,
    )
