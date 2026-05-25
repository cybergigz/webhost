# webhost — Multi-Language Docker Dev Stack

Three web servers running on the same Docker network, accessible from your browser on localhost.

| Service | Language | URL | Status Page |
|---------|----------|-----|-------------|
| Python Flask | Python 3.12 | http://localhost:8001 | http://localhost:8001/status |
| PHP Apache | PHP 8.3 | http://localhost:8002 | http://localhost:8002/status.php |
| Next.js | Node 20 / React 18 | http://localhost:8003 | http://localhost:8003/status |

All containers share the `webnet` bridge network and can reach each other by container name:
- `http://python_app:5000`
- `http://php_app:80`
- `http://nextjs_app:3000`

## Requirements

- [Docker Desktop](https://www.docker.com/products/docker-desktop/)

## Quick Start

```bash
docker compose up --build
```

First build downloads base images (~500 MB). Subsequent starts are fast.

To stop:

```bash
docker compose down
```

## Project Structure

```
webhost/
├── docker-compose.yml
├── python/
│   ├── Dockerfile        # python:3.12-slim
│   ├── requirements.txt
│   └── app.py            # Flask app + /status route
├── php/
│   ├── Dockerfile        # php:8.3-apache
│   ├── index.php
│   └── status.php        # System info page
└── nextjs/
    ├── Dockerfile        # node:20-alpine multi-stage build
    ├── next.config.js
    ├── package.json
    └── app/
        ├── layout.js
        ├── page.js
        └── status/
            └── page.js   # System info page (dynamic SSR)
```

## Status Pages

Each service exposes a `/status` page showing:
- Runtime version (Python / PHP / Node.js)
- Platform, OS, hostname
- CPU count & model
- Memory usage
- Current timestamp (UTC)
- All environment variables
