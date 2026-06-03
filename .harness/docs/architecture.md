# Architecture — packetpilot-suite

The bundle orchestrates **five containerized services** that customers run on their own hardware via `docker compose up -d`. This repo owns the orchestration — the application code lives in four separate repos and ships as pre-built container images from `ghcr.io/olorentzen/`.

## The five services

| Service | Image | Port (loopback) | Purpose | Owning repo |
|---|---|---|---|---|
| **license-server** | `ghcr.io/olorentzen/packetpilot-license-server:latest` | `127.0.0.1:9000` | Issues license keys for the Analyze free tier; customer-facing admin UI at `/admin` | `packetpilot-license-server` |
| **analyze-api** | `ghcr.io/olorentzen/packetpilot-analyze:latest` | `127.0.0.1:8000` | FastAPI backend — REST endpoints for case ingestion, AI analysis orchestration, license validation | `packetpilot-analyze` |
| **analyze-db** | `postgres:16-alpine` | `127.0.0.1:5432` | Persistent case storage | (upstream image — no repo) |
| **ollama** | `ollama/ollama:latest` | `127.0.0.1:11434` | Local AI inference — analyze-api calls it for findings; customer's data never leaves the box | (upstream image — no repo) |
| **analyze-ui** | `ghcr.io/olorentzen/packetpilot-analyze-ui:latest` | `127.0.0.1:3000` | Next.js web UI — submit captures, view AI findings | part of `packetpilot-analyze` (UI subdir) |

## Startup order (`depends_on`)

```text
license-server  (no deps)
analyze-db      (no deps)
ollama          (no deps)
analyze-api  →  analyze-db, ollama, license-server
analyze-ui   →  analyze-api
```

`depends_on` is a startup hint (the service started), **not** a health gate. None of the services currently has a `healthcheck` block — the customer waits 45s after `docker compose up -d` per the README. This is a known gap, not a regression.

## Data flow

```text
analyze-ui (browser)  →  analyze-api  →  ollama (AI)
                            ↓               ↓
                       analyze-db      (no persistence)
                            ↑
                       license-server  (validates license on each request)
```

The browser hits `analyze-ui` (port 3000), which calls `analyze-api` (port 8000) for everything. The API reads/writes cases to Postgres (5432), calls Ollama (11434) for AI analysis, and validates the license against `license-server` (9000) on each gated request.

## Volumes (all bind-mounts into `./data/`)

| Service | Host path | Container path | Why bind-mount |
|---|---|---|---|
| `license-server` | `./data/licenses` | `/data` | License DB — customer needs to back it up |
| `analyze-db` | `./data/postgres` | `/var/lib/postgresql/data` | Cases and findings — the customer-facing data store |
| `ollama` | `./data/ollama` | `/root/.ollama` | Downloaded AI models (~4GB) — caching across restarts |
| `analyze-api` | (none) | — | Stateless |
| `analyze-ui` | (none) | — | Stateless |

The `data/` directory is **the customer's data**. README has a bold warning to back it up alongside `.env`. Losing `./data/postgres` means losing all cases. Losing `./data/licenses` means the license DB is gone (regenerable from the upstream license server if the customer still has their keys).

## Where this repo's responsibility starts and ends

**Owns:**
- The compose topology (services, ports, deps, env, volumes, bind addresses)
- The first-run env generator (`init.sh` / `init.bat` / `.env.example`)
- The Makefile and `release.bat` (release packaging)
- The customer-facing docs (README, QUICK_START, LAB_GUIDE, keys/SETUP_GUIDE.txt)
- The `.harness/` team definition for this bundle

**Does NOT own:**
- The application code in any of the five service repos
- The container images themselves
- The customer's reverse proxy, firewall, or remote-access setup
- The license server's license-validation logic (lives in the license-server repo)

## When you change a service image

1. Verify the new image exists at `ghcr.io/olorentzen/<service>:latest` (or the dated tag if pinning)
2. Update the tag in `docker-compose.yml` — one line
3. Run `make test` against the running stack
4. If the new image changed a port, an env var, or the service count: update the **service table** in README, QUICK_START, and SETUP_GUIDE in the same commit
5. If the new image requires a new env var: update the init trio (`.env.example` + `init.sh` + `init.bat`) in the same commit
6. Cut a new zip via `make release` (Windows: `release.bat`)
