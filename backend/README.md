# Corner local catalog backend

The desktop app bundles this FastAPI service as a local sidecar. It listens only on `127.0.0.1:18765`, stores normalized catalog metadata in the app-data SQLite database, and requires a per-launch bearer token for catalog reads and writes.

The frontend fetches a configurable HTTPS JSON feed and sends only validated game metadata to this service. Supported feeds are a JSON array or `{"games":[...]}`; each item requires `title` and `url`, and may include `id` and `coverUrl`. The frontend and backend enforce HTTPS URLs and item-count limits.

Build the bundled service from the repository root with:

```powershell
python -m pip install -r backend/requirements.txt
npm run build:catalog-backend
```

This service is optional and is not wired into the Flutter app yet.
