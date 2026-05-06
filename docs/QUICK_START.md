# PacketPilot Suite - Quick Start

Get up and running in 5 minutes.

## Prerequisites

- **Docker** installed and running ([Get Docker](https://docs.docker.com/get-docker/))
- **4GB RAM** minimum (8GB recommended)
- **Ports available:** 9000, 8000, 3000, 5432, 11434

## Step 1: Run the Suite

Extract the release package and start all services:

```bash
docker compose up -d
```

Or use the included `release.bat` on Windows.

Wait 30 seconds for all services to initialize.

## Step 2: Generate a License Key

The license server is the backbone of PacketPilot. Generate your first key:

```bash
curl -X POST http://localhost:9000/licenses \
  -H "Content-Type: application/json" \
  -d '{
    "user": "Your Name",
    "expiry": "2027-12-31",
    "features": {"analyze_pro": true, "config_pro": true}
  }'
```

Copy the returned key (format: `PPRO-XXXXXX-YY`).

## Step 3: Configure PacketPilot Config App

**Requires a valid license key to run.** The app will not start without one. Get a key from your license administrator (see Step 2 above).

Set the license key:
- Environment: `PPRO_LICENSE_KEY=PPRO-XXXXXX-YY`
- Or in the app: Settings → License (the app will prompt you on first run if no key is set)

**Offline grace:** If the license server cannot be reached, Config allows up to 30 days of offline use after the last successful validation.

| Variable | Value |
|----------|-------|
| `LICENSE_SERVER_URL` | `http://localhost:9000` |
| `PPRO_LICENSE_KEY` | Your generated key |

## Step 4: Configure PacketPilot Analyze App

**Can run without a license** — shows a warning banner but remains fully usable. In the future, some premium features may require a license.

For full features, set:
- Environment: `PPRO_LICENSE_KEY=PPRO-XXXXXX-YY`
- Or in the app Settings

**Offline grace:** Same as Config — up to 30 days of offline use after last successful check.

| Variable | Value |
|----------|-------|
| `LICENSE_SERVER_URL` | `http://localhost:9000` |
| `PPRO_LICENSE_KEY` | Your generated key (optional) |

| Variable | Value |
|----------|-------|
| `LICENSE_SERVER_URL` | `http://localhost:9000` |
| `PPRO_LICENSE_KEY` | Your generated key (optional) |

## Step 5: Start Using PacketPilot

| Service | URL |
|---------|-----|
| License Server | http://localhost:9000 |
| Analyze API | http://localhost:8000 |
| Analyze UI | http://localhost:3000 |

## Stopping the Suite

```bash
docker compose down
```

To also remove data volumes:
```bash
docker compose down -v
```

## Troubleshooting

**License server not responding?**
Check that the container is running: `docker ps`

**Analyze API returning 401?**
Verify your license key is valid at http://localhost:9000/admin

**Ollama models not loading?**
Run `docker compose logs ollama` to check model download status.

## Need Help?

Email: support@db-electronics.no
