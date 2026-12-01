# Corner local catalog backend

The desktop app bundles this FastAPI service as a local sidecar. It listens only on `127.0.0.1:18765`, stores normalized catalog metadata in the app-data SQLite database, and requires a per-launch bearer token for catalog reads and writes.

The frontend fetches a configurable HTTPS JSON feed and sends only validated game metadata to this service. Supported feeds are a JSON array or `{"games":[...]}`; each item requires `title` and `url`, and may include `id` and `coverUrl`. The frontend and backend enforce HTTPS URLs and item-count limits.

Build the bundled service from the repository root with:

```powershell
python -m pip install -r backend/requirements.txt
python -m PyInstaller --clean --noconfirm backend/packaging/corner-catalog-api.spec
```

This service is started automatically by the Flutter app for the Steam, GOG,
SteamRip, and SteamUnlocked catalog sections. The SteamRip and SteamUnlocked
scrapers read their public game indexes and store each game's original page URL
with its title and available cover art in the local SQLite database. Scraping
failures are returned to the app without exposing download metadata or
credentials.
