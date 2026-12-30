import os
import re
import secrets
import tempfile
from pathlib import Path
from urllib.parse import urlparse

import yt_dlp
from fastapi import FastAPI, Header, HTTPException, Query
from fastapi.responses import FileResponse
from starlette.background import BackgroundTask

app = FastAPI(title="VID4 authorized media downloader", version="0.1.0")

API_KEY = os.environ.get("VID4_DOWNLOADER_API_KEY", "")
MAX_FILE_BYTES = int(os.environ.get("VID4_MAX_FILE_BYTES", str(1536 * 1024 * 1024)))
MAX_DURATION_SECONDS = int(os.environ.get("VID4_MAX_DURATION_SECONDS", "10800"))
YOUTUBE_HOSTS = {"youtube.com", "www.youtube.com", "m.youtube.com", "youtu.be", "www.youtu.be"}

def _check_auth(authorization: str | None) -> None:
    if not API_KEY:
        raise HTTPException(status_code=503, detail="Downloader service is not configured.")
    supplied = authorization.removeprefix("Bearer ").strip() if authorization else ""
    if not secrets.compare_digest(supplied, API_KEY):
        raise HTTPException(status_code=401, detail="Invalid downloader service key.")

def _validate_url(raw_url: str) -> str:
    parsed = urlparse(raw_url)
    host = (parsed.hostname or "").lower()
    if parsed.scheme not in {"http", "https"} or host not in YOUTUBE_HOSTS:
        raise HTTPException(status_code=400, detail="Only public YouTube video URLs are accepted.")
    if parsed.username or parsed.password:
        raise HTTPException(status_code=400, detail="Credentials in URLs are not accepted.")
    if parsed.path.startswith("/shorts/") or parsed.path.startswith("/watch") or host.endswith("youtu.be"):
        return raw_url
    raise HTTPException(status_code=400, detail="Provide a YouTube video URL, not a channel or playlist.")

@app.get("/health")
def health():
    return {"status": "ok", "engine": "yt-dlp"}

@app.get("/v1/youtube/download")
def download_youtube(
    url: str = Query(..., min_length=12, max_length=2048),
    authorization: str | None = Header(default=None),
    x_content_authorization: str | None = Header(default=None),
):
    _check_auth(authorization)
    if x_content_authorization != "user-rights-confirmed":
        raise HTTPException(status_code=403, detail="Confirm that you own the content or have permission to download it.")
    video_url = _validate_url(url)

    temp_dir = tempfile.mkdtemp(prefix="vid4-")
    output_template = str(Path(temp_dir) / "%(title).120B [%(id)s].%(ext)s")
    options = {
        "format": "bestvideo[height<=1080]+bestaudio/best[height<=1080]/best",
        "outtmpl": output_template,
        "merge_output_format": "mp4",
        "noplaylist": True,
        "max_filesize": MAX_FILE_BYTES,
        "socket_timeout": 25,
        "retries": 2,
        "fragment_retries": 2,
        "ignoreerrors": False,
        "quiet": True,
        "no_warnings": True,
        "restrictfilenames": True,
        "windowsfilenames": True,
        "overwrites": False,
        "js_runtimes": {"deno": {}},
    }

    try:
        with yt_dlp.YoutubeDL(options) as ydl:
            info = ydl.extract_info(video_url, download=False)
            if not info or info.get("_type") == "playlist":
                raise HTTPException(status_code=400, detail="Playlists and channel feeds are not supported.")
            duration = info.get("duration")
            if duration and duration > MAX_DURATION_SECONDS:
                raise HTTPException(status_code=413, detail="Video exceeds the configured duration limit.")
            size = info.get("filesize") or info.get("filesize_approx")
            if size and size > MAX_FILE_BYTES:
                raise HTTPException(status_code=413, detail="Video exceeds the configured file-size limit.")
            ydl.download([video_url])

        candidates = [p for p in Path(temp_dir).iterdir() if p.is_file() and not p.name.endswith((".part", ".ytdl"))]
        if not candidates:
            raise RuntimeError("yt-dlp completed without producing a media file.")
        media_file = max(candidates, key=lambda p: p.stat().st_size)
        actual_size = media_file.stat().st_size
        if actual_size <= 0 or actual_size > MAX_FILE_BYTES:
            raise HTTPException(status_code=413, detail="Downloaded file is empty or exceeds the configured size limit.")

        safe_name = re.sub(r"[^A-Za-z0-9._ -]", "_", media_file.name)[:180] or "vid4-youtube.mp4"
        return FileResponse(
            media_file,
            media_type="video/mp4" if media_file.suffix.lower() == ".mp4" else "application/octet-stream",
            filename=safe_name,
            background=BackgroundTask(lambda: __import__("shutil").rmtree(temp_dir, ignore_errors=True)),
        )
    except HTTPException:
        __import__("shutil").rmtree(temp_dir, ignore_errors=True)
        raise
    except Exception as exc:
        __import__("shutil").rmtree(temp_dir, ignore_errors=True)
        raise HTTPException(status_code=422, detail=f"Download failed: {type(exc).__name__}") from exc
