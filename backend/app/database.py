import os
import sqlite3
from pathlib import Path
from typing import Any

# Bump when the scrapers change what they store, so old caches are rebuilt.
CATALOG_CACHE_VERSION = 2
CATALOG_CACHE_MAX_AGE_HOURS = 6


def database_path() -> Path:
    data_directory = Path(
        os.environ.get(
            "CORNER_APP_DATA_DIR",
            str(Path(__file__).resolve().parents[1]),
        )
    )
    data_directory.mkdir(parents=True, exist_ok=True)
    return data_directory / "launcher_catalog.db"


def connect() -> sqlite3.Connection:
    connection = sqlite3.connect(database_path(), timeout=5)
    connection.row_factory = sqlite3.Row
    connection.execute("PRAGMA busy_timeout = 5000")
    return connection


def init_db() -> None:
    connection = connect()
    try:
        connection.execute(
            """
            CREATE TABLE IF NOT EXISTS catalog_items (
                source_id TEXT NOT NULL,
                source_name TEXT NOT NULL,
                id TEXT NOT NULL,
                title TEXT NOT NULL,
                normalized_title TEXT NOT NULL,
                cover_url TEXT,
                url TEXT NOT NULL,
                updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                PRIMARY KEY (source_id, id)
            )
            """
        )
        connection.execute(
            "CREATE INDEX IF NOT EXISTS idx_catalog_source_title "
            "ON catalog_items(source_id, normalized_title)"
        )
        connection.execute(
            """
            CREATE TABLE IF NOT EXISTS catalog_sources (
                source_id TEXT PRIMARY KEY,
                cache_version INTEGER NOT NULL,
                refreshed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
            )
            """
        )
        connection.commit()
    finally:
        connection.close()


def replace_catalog(source_id: str, source_name: str, games: list[dict[str, Any]]) -> None:
    connection = connect()
    try:
        connection.execute("BEGIN IMMEDIATE")
        connection.execute("DELETE FROM catalog_items WHERE source_id = ?", (source_id,))
        connection.executemany(
            """
            INSERT INTO catalog_items (
                source_id, source_name, id, title, normalized_title, cover_url, url
            ) VALUES (?, ?, ?, ?, ?, ?, ?)
            """,
            [
                (
                    source_id,
                    source_name,
                    game["id"],
                    game["title"],
                    game["title"].casefold(),
                    game.get("cover_url"),
                    game["url"],
                )
                for game in games
            ],
        )
        connection.execute(
            """
            INSERT INTO catalog_sources (source_id, cache_version, refreshed_at)
            VALUES (?, ?, CURRENT_TIMESTAMP)
            ON CONFLICT(source_id) DO UPDATE SET
                cache_version = excluded.cache_version,
                refreshed_at = excluded.refreshed_at
            """,
            (source_id, CATALOG_CACHE_VERSION),
        )
        connection.commit()
    finally:
        connection.close()


def catalog_age_seconds(source_id: str) -> float | None:
    """Seconds since the source's cached catalog was written, or None if empty."""
    connection = connect()
    try:
        row = connection.execute(
            """
            SELECT (julianday('now') - julianday(MIN(updated_at))) * 86400.0 AS age
            FROM catalog_items
            WHERE source_id = ?
            """,
            (source_id,),
        ).fetchone()
    finally:
        connection.close()
    if row is None or row["age"] is None:
        return None
    return float(row["age"])


def get_catalog(
    source_id: str,
    query: str = "",
    limit: int = 120,
) -> list[dict[str, Any]]:
    normalized_query = query.strip().casefold()
    connection = connect()
    try:
        rows = connection.execute(
            """
            SELECT id, title, cover_url, url
            FROM catalog_items
            WHERE source_id = ? AND normalized_title LIKE ? ESCAPE '\\'
            ORDER BY title COLLATE NOCASE
            LIMIT ?
            """,
            (source_id, f"%{escape_like(normalized_query)}%", limit),
        ).fetchall()
    finally:
        connection.close()
    return [
        {
            "id": row["id"],
            "title": row["title"],
            "url": row["url"],
            **({"coverUrl": row["cover_url"]} if row["cover_url"] else {}),
        }
        for row in rows
    ]


def is_catalog_stale(source_id: str) -> bool:
    """True when the cache was written by older scrapers or is too old."""
    connection = connect()
    try:
        row = connection.execute(
            """
            SELECT cache_version,
                   refreshed_at < datetime('now', ?) AS expired
            FROM catalog_sources
            WHERE source_id = ?
            """,
            (f"-{CATALOG_CACHE_MAX_AGE_HOURS} hours", source_id),
        ).fetchone()
    finally:
        connection.close()
    return row is None or row["cache_version"] != CATALOG_CACHE_VERSION or bool(row["expired"])


def escape_like(value: str) -> str:
    return value.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_")
