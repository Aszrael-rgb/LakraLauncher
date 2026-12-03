import unittest
from unittest.mock import patch

from app import scrapers


class GogCoverTests(unittest.TestCase):
    def test_uses_resized_horizontal_cover(self) -> None:
        cover = scrapers._gog_cover(
            {"coverHorizontal": "https://images.gog-statics.com/abc123.png"}
        )
        self.assertEqual(cover, "https://images.gog-statics.com/abc123_product_tile_398.jpg")

    def test_falls_back_to_vertical_and_legacy_fields(self) -> None:
        self.assertEqual(
            scrapers._gog_cover({"coverVertical": "https://example.test/v.jpg"}),
            "https://example.test/v.jpg",
        )
        self.assertEqual(
            scrapers._gog_cover({"images": {"cover": "//example.test/c.jpg"}}),
            "https://example.test/c.jpg",
        )
        self.assertIsNone(scrapers._gog_cover({"coverHorizontal": "http://example.test/x.jpg"}))


class SteamCoverTests(unittest.TestCase):
    def test_prefers_api_header_over_legacy_path(self) -> None:
        payload = {
            "specials": {
                "items": [
                    {"id": 7, "name": "New", "header_image": "https://cdn.test/7/hash/header.jpg"},
                    {"id": 8, "name": "Old"},
                ]
            }
        }
        with patch.object(scrapers, "_get_json", return_value=payload):
            games = scrapers.scrape_steam()
        self.assertEqual(games[0]["cover_url"], "https://cdn.test/7/hash/header.jpg")
        self.assertEqual(
            games[1]["cover_url"], "https://cdn.akamai.steamstatic.com/steam/apps/8/header.jpg"
        )


class PiviGamesTests(unittest.TestCase):
    def test_reads_posts_and_unescapes_titles(self) -> None:
        posts = [
            {
                "slug": "some-game",
                "link": "https://pivigames.blog/some-game/",
                "title": {"rendered": "SOME GAME PC ESPA&#209;OL"},
                "jetpack_featured_media_url": "https://pivigames.blog/cover.jpg",
            },
            {
                "slug": "elsewhere",
                "link": "https://elsewhere.test/post/",
                "title": {"rendered": "Elsewhere"},
            },
        ]
        with patch.object(scrapers, "_get_json", return_value=posts) as get_json:
            games = scrapers.scrape_pivigames("some")
        self.assertEqual(
            games,
            [
                {
                    "id": "pivigames:some-game",
                    "title": "SOME GAME PC ESPAÑOL",
                    "url": "https://pivigames.blog/some-game/",
                    "cover_url": "https://pivigames.blog/cover.jpg",
                }
            ],
        )
        url = get_json.call_args.args[0]
        self.assertIn("search=some", url)
        self.assertIn("categories_exclude=", url)


if __name__ == "__main__":
    unittest.main()
