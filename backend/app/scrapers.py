import html
import json
from concurrent.futures import ThreadPoolExecutor
from typing import Any
from urllib.parse import quote, urlencode, urljoin
from urllib.request import Request, urlopen

from bs4 import BeautifulSoup


def _get_json(url: str) -> Any:
    request = Request(
        url,
        headers={
            "Accept": "application/json",
            "User-Agent": "LakraLauncher/1.0",
        },
    )
    with urlopen(request, timeout=12) as response:
        if response.status != 200:
            raise RuntimeError(f"El catálogo respondió HTTP {response.status}")
        return json.loads(response.read().decode("utf-8"))


def _get_html(url: str, *, timeout: int = 20) -> str:
    request = Request(
        url,
        headers={
            "Accept": "text/html,application/xhtml+xml",
            "Accept-Language": "en-US,en;q=0.9",
            "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/131.0.0.0 Safari/537.36 LakraLauncher/1.0",
        },
    )
    with urlopen(request, timeout=timeout) as response:
        if response.status != 200:
            raise RuntimeError(f"El catálogo respondió HTTP {response.status}")
        return response.read().decode("utf-8", errors="replace")


def _scrape_game_links(
    url: str, selector: str, prefix: str, *, limit: int = 120
) -> list[dict[str, str]]:
    soup = BeautifulSoup(_get_html(url), "html.parser")
    games: list[dict[str, str]] = []
    seen: set[str] = set()
    for entry in soup.select(selector):
        link = entry if entry.name == "a" else entry.find("a", href=True)
        if link is None:
            continue
        href = link.get("href")
        title = " ".join(link.get_text(" ", strip=True).split())
        if not isinstance(href, str) or not title:
            continue
        href = urljoin(url, href)
        if not href.startswith("https://") or href in seen:
            continue
        seen.add(href)
        item: dict[str, str] = {
            "id": f"{prefix}:{href.rstrip('/').rsplit('/', 1)[-1]}",
            "title": title[:120],
            "url": href,
        }
        image = link.find("img")
        if image:
            cover = image.get("data-src") or image.get("src")
            if isinstance(cover, str) and cover.startswith("https://"):
                item["cover_url"] = cover
        games.append(item)
        if len(games) >= limit:
            break
    return games


def _wordpress_cover_map(games: list[dict[str, str]]) -> dict[str, str]:
    """Load SteamRip thumbnails for several posts in one WordPress REST call."""
    slugs = [game["url"].rstrip("/").rsplit("/", 1)[-1] for game in games]
    covers: dict[str, str] = {}
    for offset in range(0, len(slugs), 50):
        batch = slugs[offset : offset + 50]
        params = urlencode({"slug": ",".join(batch), "_embed": "1", "per_page": str(len(batch))})
        try:
            posts = _get_json(f"https://steamrip.com/wp-json/wp/v2/posts?{params}")
        except Exception:
            continue
        if not isinstance(posts, list):
            continue
        for post in posts:
            if not isinstance(post, dict) or not isinstance(post.get("slug"), str):
                continue
            embedded = post.get("_embedded")
            media = embedded.get("wp:featuredmedia") if isinstance(embedded, dict) else None
            if not isinstance(media, list) or not media or not isinstance(media[0], dict):
                continue
            image = media[0].get("source_url")
            if isinstance(image, str) and image.startswith("https://"):
                covers[post["slug"]] = image
    return covers


def _add_steamrip_covers(games: list[dict[str, str]]) -> list[dict[str, str]]:
    covers = _wordpress_cover_map(games)
    for game in games:
        slug = game["url"].rstrip("/").rsplit("/", 1)[-1]
        if slug in covers:
            game["cover_url"] = covers[slug]
    return games


def _scrape_steamunlocked_cover(url: str) -> str | None:
    for attempt in range(2):
        try:
            soup = BeautifulSoup(_get_html(url, timeout=8), "html.parser")
            image = soup.select_one('meta[property="og:image"]')
            if image is None:
                image = soup.select_one('meta[name="twitter:image"]')
            cover = image.get("content") if image else None
            if isinstance(cover, str) and cover.startswith("https://steamunlocked.org/"):
                return cover
        except Exception:
            if attempt == 0:
                continue
    return None


def _add_steamunlocked_covers(games: list[dict[str, str]]) -> list[dict[str, str]]:
    missing = [game for game in games if not game.get("cover_url")]
    with ThreadPoolExecutor(max_workers=8) as executor:
        covers = executor.map(_scrape_steamunlocked_cover, (game["url"] for game in missing))
        for game, cover in zip(missing, covers):
            if cover:
                game["cover_url"] = cover
    return games


def scrape_steamrip(query: str = "") -> list[dict[str, str]]:
    if query.strip():
        params = urlencode({"search": query.strip(), "per_page": "100"})
        results = _get_json(f"https://steamrip.com/wp-json/wp/v2/search?{params}")
        games = []
        if isinstance(results, list):
            for result in results:
                if not isinstance(result, dict):
                    continue
                title = result.get("title")
                url = result.get("url")
                if not isinstance(title, str) or not isinstance(url, str):
                    continue
                if not url.startswith("https://steamrip.com/"):
                    continue
                slug = url.rstrip("/").rsplit("/", 1)[-1]
                games.append({"id": f"steamrip:{slug}", "title": title[:120], "url": url})
        return _add_steamrip_covers(games[:120])

    games = _scrape_game_links(
        "https://steamrip.com/games-list-page/", "li.az-list-item", "steamrip"
    )
    return _add_steamrip_covers(games)


def scrape_steamunlocked(query: str = "") -> list[dict[str, str]]:
    if query.strip():
        search_url = "https://steamunlocked.org/?" + urlencode({"s": query.strip()})
        games = _scrape_game_links(search_url, "a.su-cat__card", "steamunlocked")
        return _add_steamunlocked_covers(games)

    # The landing page links to alphabetic indexes; each index contains the
    # actual game pages. Walk indexes until the local catalog limit is filled.
    games: list[dict[str, str]] = []
    seen: set[str] = set()
    letters = ["0-9", *"abcdefghijklmnopqrstuvwxyz"]
    for letter in letters:
        page = _scrape_game_links(
            f"https://steamunlocked.org/all-games/{letter}/", "a.game-link", "steamunlocked"
        )
        for game in page:
            if game["url"] not in seen:
                seen.add(game["url"])
                games.append(game)
            if len(games) >= 120:
                break
        if len(games) >= 120:
            break
    return _add_steamunlocked_covers(games)


def scrape_steam(query: str = "") -> list[dict[str, str]]:
    if query.strip():
        params = urlencode({"term": query.strip(), "l": "spanish", "cc": "ES"})
        payload = _get_json(f"https://store.steampowered.com/api/storesearch/?{params}")
        raw_items = payload.get("items", []) if isinstance(payload, dict) else []
    else:
        payload = _get_json(
            "https://store.steampowered.com/api/featuredcategories/?l=spanish&cc=ES"
        )
        raw_items = []
        if isinstance(payload, dict):
            for key in ("top_sellers", "specials", "new_releases"):
                section = payload.get(key)
                if isinstance(section, dict):
                    raw_items.extend(section.get("items", []))

    seen: set[int] = set()
    games: list[dict[str, str]] = []
    for raw in raw_items:
        if not isinstance(raw, dict):
            continue
        game_id = raw.get("id")
        title = raw.get("name")
        if not isinstance(game_id, int) or not isinstance(title, str):
            continue
        if game_id in seen:
            continue
        seen.add(game_id)
        cover_url = _https_or_none(raw.get("header_image")) or _https_or_none(
            raw.get("tiny_image")
        )
        games.append(
            {
                "id": f"steam:{game_id}",
                "title": title,
                "url": f"https://store.steampowered.com/app/{game_id}/",
                "cover_url": cover_url
                or f"https://cdn.akamai.steamstatic.com/steam/apps/{game_id}/header.jpg",
            }
        )
        if len(games) >= 120:
            break
    if query.strip():
        _add_steam_headers(games)
    return games


def _https_or_none(value: object) -> str | None:
    return value if isinstance(value, str) and value.startswith("https://") else None


def _add_steam_headers(games: list[dict[str, str]]) -> None:
    """Search results only carry a small capsule; recent games keep their
    header under a hashed path, so ask the store for the real asset URLs."""
    if not games:
        return
    request = {
        "ids": [{"appid": int(game["id"].split(":", 1)[1])} for game in games],
        "context": {"language": "spanish", "country_code": "ES"},
        "data_request": {"include_assets": True},
    }
    try:
        payload = _get_json(
            "https://api.steampowered.com/IStoreBrowseService/GetItems/v1/?"
            + urlencode({"input_json": json.dumps(request)})
        )
    except Exception:
        return
    response = payload.get("response") if isinstance(payload, dict) else None
    items = response.get("store_items") if isinstance(response, dict) else None
    if not isinstance(items, list):
        return
    headers: dict[str, str] = {}
    for item in items:
        if not isinstance(item, dict):
            continue
        assets = item.get("assets")
        app_id = item.get("appid", item.get("id"))
        if not isinstance(assets, dict) or not isinstance(app_id, int):
            continue
        url_format = assets.get("asset_url_format")
        header = assets.get("header")
        if isinstance(url_format, str) and isinstance(header, str):
            headers[f"steam:{app_id}"] = (
                "https://shared.akamai.steamstatic.com/store_item_assets/"
                + url_format.replace("${FILENAME}", header)
            )
    for game in games:
        if game["id"] in headers:
            game["cover_url"] = headers[game["id"]]


def scrape_gog(query: str = "") -> list[dict[str, str]]:
    params = {
        "limit": "120",
        "order": "desc:trending",
        "productType": "in:game",
        "locale": "en-US",
        "currency": "USD",
    }
    if query.strip():
        params["query"] = query.strip()
    payload = _get_json(f"https://catalog.gog.com/v1/catalog?{urlencode(params)}")
    raw_items = payload.get("products", []) if isinstance(payload, dict) else []

    games: list[dict[str, str]] = []
    for raw in raw_items:
        if not isinstance(raw, dict):
            continue
        title = raw.get("title")
        slug = raw.get("slug")
        if not isinstance(title, str) or not isinstance(slug, str):
            continue
        cover_url = _gog_cover(raw)
        games.append(
            {
                "id": f"gog:{slug}",
                "title": title,
                "url": f"https://www.gog.com/en/game/{slug}",
                **({"cover_url": cover_url} if cover_url else {}),
            }
        )
    return games


def _gog_cover(raw: dict[str, Any]) -> str | None:
    """The catalog API returns `coverHorizontal` (the old `images.cover` field
    is gone). The original is a multi-megabyte PNG, so request GOG's resized
    store tile instead."""
    candidates = [raw.get("coverHorizontal"), raw.get("coverVertical")]
    images = raw.get("images")
    if isinstance(images, dict):
        candidates.append(images.get("cover"))
    for cover in candidates:
        if not isinstance(cover, str) or not cover:
            continue
        if cover.startswith("//"):
            cover = f"https:{cover}"
        if not cover.startswith("https://"):
            continue
        if cover.startswith("https://images.gog-statics.com/"):
            stem = cover.split("?", 1)[0].rsplit(".", 1)[0]
            if "_" not in stem.rsplit("/", 1)[-1]:
                return f"{stem}_product_tile_398.jpg"
        return cover
    return None


# Categories that hold offers, ads, raffles or software instead of games.
PIVIGAMES_EXCLUDED_CATEGORIES = "20,21,32,66,99,109,110,111,475"


def scrape_pivigames(query: str = "") -> list[dict[str, str]]:
    games: list[dict[str, str]] = []
    seen: set[str] = set()
    for page in (1, 2):
        params = {
            "per_page": "60",
            "page": str(page),
            "categories_exclude": PIVIGAMES_EXCLUDED_CATEGORIES,
            "_fields": "slug,link,title,jetpack_featured_media_url",
        }
        if query.strip():
            params["search"] = query.strip()
        try:
            posts = _get_json(
                "https://pivigames.blog/wp-json/wp/v2/posts?" + urlencode(params, quote_via=quote)
            )
        except Exception:
            if page == 1:
                raise
            break
        if not isinstance(posts, list):
            break
        for post in posts:
            if not isinstance(post, dict):
                continue
            url = post.get("link")
            slug = post.get("slug")
            rendered = post.get("title")
            title = rendered.get("rendered") if isinstance(rendered, dict) else None
            if not isinstance(url, str) or not url.startswith("https://pivigames.blog/"):
                continue
            if not isinstance(slug, str) or not isinstance(title, str) or url in seen:
                continue
            title = " ".join(html.unescape(title).split())
            if not title:
                continue
            seen.add(url)
            cover = _https_or_none(post.get("jetpack_featured_media_url"))
            games.append(
                {
                    "id": f"pivigames:{slug}",
                    "title": title[:120],
                    "url": url,
                    **({"cover_url": cover} if cover else {}),
                }
            )
        if len(posts) < 60:
            break
    return games[:120]


SCRAPERS = {
    "2d6c7f2c-7be1-4a65-9a5d-6c4a3e56c5a1": ("Steam", scrape_steam),
    "9f3e1d88-0af4-4a5f-a51c-0a6cd52f0f11": ("GOG", scrape_gog),
    "c1e726dc-a1c9-4f83-b81e-3d1f04f8d131": ("SteamRip", scrape_steamrip),
    "45b31b49-11dd-4b7d-b3b7-659d295e5aa8": ("SteamUnlocked", scrape_steamunlocked),
    "6b0f5c2e-3d47-4e8a-9c1f-7a2d8e4b9f63": ("PiviGames", scrape_pivigames),
}
