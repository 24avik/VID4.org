# VID4 yt-dlp downloader engine

A separately deployed Python service that lets VID4 request a single **public YouTube video** and receive a merged MP4. It is intended only for content the user owns or is explicitly authorized to download.

## Included safeguards

- Accepts only YouTube video URL hosts; rejects arbitrary URLs, channels and playlists.
- Requires a server-side bearer API key and an explicit rights-confirmation header.
- Does not accept cookies, login credentials, proxy settings, custom extractor arguments or arbitrary output paths.
- Does not bypass DRM, private videos, account restrictions or other access controls.
- Configurable maximum file size (default 1.5 GiB) and duration (default 3 hours).
- Uses a non-root container user and a temporary per-request download directory.
- Selects up to 1080p video plus audio and merges to MP4 with FFmpeg.

A confirmation header is a user acknowledgement, not proof of copyright ownership or permission. Operators must follow applicable law, platform terms and rights-holder permissions. YouTube's terms restrict downloading except where the service or rights holder authorizes it.

## Run

```sh
cd downloader-engine
export VID4_DOWNLOADER_API_KEY="$(python -c 'import secrets; print(secrets.token_urlsafe(32))')"
docker build -t vid4-ytdlp .
docker run --rm -p 8787:8787 \
  -e VID4_DOWNLOADER_API_KEY="$VID4_DOWNLOADER_API_KEY" \
  -v vid4-ytdlp-tmp:/tmp/vid4-downloads \
  vid4-ytdlp
```

The API key must remain on the server. Configure the Flutter app with the service URL and a client API key using build-time defines; do not commit production secrets. For production, put the service behind HTTPS, authentication/rate limiting and request-size/time limits. Do not expose an unauthenticated instance to the public internet.

## API

- `GET /health`
- `GET /v1/youtube/download?url=<encoded-video-url>`
  - `Authorization: Bearer <VID4_DOWNLOADER_API_KEY>`
  - `X-Content-Authorization: user-rights-confirmed`
  - Returns the merged media file as an attachment.

## Runtime requirements

Python 3.12, yt-dlp with its default dependencies, Deno JavaScript runtime, FFmpeg and FFprobe. Keep yt-dlp and its EJS dependencies updated; YouTube changes can temporarily break extraction.
