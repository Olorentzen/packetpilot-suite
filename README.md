# PacketPilot Suite

**Network Ops + AI Diagnostics — Self-Hosted**

PacketPilot Suite gives you enterprise-grade network management and AI-powered issue analysis. Deploy in 5 minutes. Own your data forever.

## What's Included

| Component | Description |
|-----------|-------------|
| **License Server** | Hardware-bound license management for PacketPilot apps |
| **Analyze API** | AI-powered network issue analysis with Ollama |
| **Analyze UI** | Web interface for submitting and reviewing analyses |
| **PostgreSQL** | Persistent storage for analysis results |
| **Ollama** | Local LLM inference (no cloud required) |

## Quick Start

```bash
docker compose up -d
```

Then generate a license key and configure your apps. See [docs/QUICK_START.md](docs/QUICK_START.md) for full instructions.

## Requirements

- Docker + Docker Compose
- 4GB RAM (8GB recommended)
- Ports: 9000, 8000, 3000, 5432, 11434

## Documentation

- [Quick Start Guide](docs/QUICK_START.md) — 5-minute setup
- [License Key Setup](keys/SETUP_GUIDE.txt) — Generating keys for customers

## Support

Email: support@db-electronics.no
