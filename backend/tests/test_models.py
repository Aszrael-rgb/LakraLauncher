import unittest
from pydantic import ValidationError

from app.main import CatalogGame, CatalogSync


class CatalogModelTests(unittest.TestCase):
    def test_accepts_https_metadata(self) -> None:
        item = CatalogGame.model_validate(
            {
                "id": "test",
                "title": "Test Game",
                "url": "https://catalog.example/games/test",
                "coverUrl": "https://catalog.example/test.jpg",
            }
        )
        self.assertEqual(item.title, "Test Game")

    def test_rejects_non_https_and_embedded_credentials(self) -> None:
        for url in (
            "http://catalog.example/game",
            "https://user:password@catalog.example/game",
        ):
            with self.subTest(url=url), self.assertRaises(ValidationError):
                CatalogGame.model_validate({"id": "bad", "title": "Bad", "url": url})

    def test_rejects_oversized_catalog(self) -> None:
        with self.assertRaises(ValidationError):
            CatalogSync.model_validate(
                {
                    "sourceName": "Example",
                    "games": [
                        {
                            "id": str(index),
                            "title": "Game",
                            "url": f"https://catalog.example/{index}",
                        }
                        for index in range(121)
                    ],
                }
            )

    def test_rejects_unknown_download_metadata(self) -> None:
        with self.assertRaises(ValidationError):
            CatalogGame.model_validate(
                {
                    "id": "test",
                    "title": "Test Game",
                    "url": "https://catalog.example/games/test",
                    "downloadLinks": [{"url": "https://downloads.example/file"}],
                }
            )


if __name__ == "__main__":
    unittest.main()
