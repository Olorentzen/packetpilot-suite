# PacketPilot Analyze Suite

Self-hosted network ops + AI diagnostics. Deploy on your own hardware.

## What's in this bundle

| Service | Description |
|---------|-------------|
| **Analyze UI** | Web interface — submit captures, view AI findings |
| **Analyze API** | REST API for integrations |
| **License Server** | Free tier auto-provisioning |
| **PostgreSQL** | Persistent case storage |
| **Ollama** | Local AI — no external API calls |

**Not included:** PacketPilot Config is a separate Windows desktop application. It is not part of this bundle.

## Quick Start

```bash
# 1. Generate a random Postgres password (writes to .env, gitignored)
./init.sh        # Linux / Mac
init.bat         # Windows

# 2. Start the stack
docker compose up -d
```

Wait 45 seconds. Then open http://localhost:3000

See `docs/QUICK_START.md` for full instructions.

**Back up `.env`** alongside your `./data/` directory — losing it means the
database becomes inaccessible.

## Requirements

- Docker + Docker Compose
- 4GB RAM minimum (8GB recommended)
- Ports: 3000, 8000, 9000, 5432, 11434

## PacketPilot Config — Separate Download

PacketPilot Config is a Windows desktop application for SSH-based device configuration. It is distributed separately and is not part of this bundle.

Download: https://packetpilot.db-electronics.no

Config activates its free tier automatically on first launch — no license key needed upfront.

## Documentation

- [Quick Start](docs/QUICK_START.md) — 5-minute setup
- [Lab Guide](docs/LAB_GUIDE.pdf) — Full hands-on walkthrough

## Support

Email: support@db-electronics.no
