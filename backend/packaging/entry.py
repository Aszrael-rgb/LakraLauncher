"""Entry point used by PyInstaller to build corner-catalog-api.exe.

Importing through the ``app`` package (instead of running ``app/main.py`` as a
script) keeps the absolute ``app.*`` imports working inside the frozen build.
"""

import os

import uvicorn

from app.main import app

if __name__ == "__main__":
    uvicorn.run(
        app,
        host="127.0.0.1",
        port=int(os.environ.get("CORNER_API_PORT", "18765")),
        access_log=False,
        log_level="warning",
        workers=1,
    )
