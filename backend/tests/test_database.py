import os
import tempfile
import unittest
from unittest.mock import patch
from uuid import uuid4

from app.database import (
    catalog_age_seconds,
    connect,
    get_catalog,
    init_db,
    is_catalog_stale,
    replace_catalog,
)


class CatalogDatabaseTests(unittest.TestCase):
    def setUp(self) -> None:
        self.temporary_directory = tempfile.TemporaryDirectory()
        self.environment = patch.dict(
            os.environ,
            {"CORNER_APP_DATA_DIR": self.temporary_directory.name},
        )
        self.environment.start()
        init_db()
        self.source_id = str(uuid4())

    def tearDown(self) -> None:
        self.environment.stop()
        self.temporary_directory.cleanup()

    def test_replaces_catalog_and_only_returns_public_metadata(self) -> None:
        replace_catalog(
            self.source_id,
            "Example",
            [
                {
                    "id": "one",
                    "title": "Game One",
                    "url": "https://example.test/games/one",
                    "cover_url": "https://example.test/one.jpg",
                    "download_links": [{"url": "https://invalid.test"}],
                },
                {
                    "id": "two",
                    "title": "Game Two",
                    "url": "https://example.test/games/two",
                },
            ],
        )

        games = get_catalog(self.source_id)

        self.assertEqual(len(games), 2)
        self.assertEqual(
            games[0],
            {
                "id": "one",
                "title": "Game One",
                "url": "https://example.test/games/one",
                "coverUrl": "https://example.test/one.jpg",
            },
        )
        self.assertNotIn("download_links", games[0])

        replace_catalog(
            self.source_id,
            "Example",
            [{"id": "new", "title": "New Game", "url": "https://example.test/new"}],
        )
        self.assertEqual([game["id"] for game in get_catalog(self.source_id)], ["new"])

    def test_search_escapes_sql_wildcard_characters(self) -> None:
        replace_catalog(
            self.source_id,
            "Example",
            [
                {"id": "literal", "title": "100% Fun", "url": "https://example.test/1"},
                {"id": "other", "title": "1000 Fun", "url": "https://example.test/2"},
            ],
        )

        self.assertEqual(
            [game["id"] for game in get_catalog(self.source_id, query="%")],
            ["literal"],
        )

    def test_search_does_not_read_other_sources(self) -> None:
        other_source_id = str(uuid4())
        replace_catalog(
            other_source_id,
            "Other",
            [{"id": "other", "title": "Game", "url": "https://other.test/game"}],
        )

        self.assertEqual(get_catalog(self.source_id), [])
        self.assertEqual(get_catalog(other_source_id)[0]["title"], "Game")

    def test_catalog_is_stale_until_refreshed_and_after_version_bump(self) -> None:
        self.assertTrue(is_catalog_stale(self.source_id))
        replace_catalog(self.source_id, "Example", [])
        self.assertFalse(is_catalog_stale(self.source_id))

        connection = connect()
        try:
            connection.execute(
                "UPDATE catalog_sources SET cache_version = 1 WHERE source_id = ?",
                (self.source_id,),
            )
            connection.commit()
        finally:
            connection.close()
        self.assertTrue(is_catalog_stale(self.source_id))

    def test_catalog_age_is_none_when_empty_and_small_after_write(self) -> None:
        self.assertIsNone(catalog_age_seconds(self.source_id))
        replace_catalog(
            self.source_id,
            "Example",
            [{"id": "one", "title": "Game", "url": "https://example.test/one"}],
        )
        age = catalog_age_seconds(self.source_id)
        self.assertIsNotNone(age)
        self.assertLess(age, 60)


if __name__ == "__main__":
    unittest.main()
