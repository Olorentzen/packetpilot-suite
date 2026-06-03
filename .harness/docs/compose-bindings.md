# Compose Bindings — port security model

The `docker-compose.yml` in this repo binds every service to **`127.0.0.1:`** (loopback only). This is a deliberate security decision, not a style choice. This document explains the model so that future changes don't accidentally open services to the customer's LAN.

## The rule

```yaml
ports:
  - "127.0.0.1:9000:9000"     # ✅ loopback only — what every service in this bundle uses
  - "0.0.0.0:9000:9000"       # ❌ all interfaces — exposes to customer's LAN
  - "9000:9000"               # ❌ shorthand for 0.0.0.0 — same exposure
```

**Every port in `docker-compose.yml` must start with `127.0.0.1:`.** No exceptions. If a customer needs remote access, they add their own reverse proxy (Caddy, nginx, Traefik) with auth in front of the loopback-only services. That proxy is **their** responsibility, not this bundle's.

## Why loopback-only

The five services have **no built-in auth** in the way customers might expect:

- **license-server** — admin UI at `/admin` is open by default. The license API at `POST /licenses` is operator-facing, not customer-facing
- **analyze-api** — auth is opt-in via the `ANALYZE_API_KEY` env var; default is no auth (LAN exposure = anyone on the network can read cases)
- **analyze-db** — postgres port 5432 with no password exposure to the LAN = read/write the entire case database
- **ollama** — the upstream image has no auth at all; LAN exposure = anyone can submit inference requests
- **analyze-ui** — Next.js dev server has no auth; LAN exposure = anyone on the network can submit captures and read findings

If any of these bind to `0.0.0.0:`, the customer is one misconfigured firewall rule away from leaking cases, license keys, or arbitrary AI inference usage.

## `env_file` vs `environment:` for secrets

```yaml
# ✅ correct — secret lives in .env (gitignored), injected at runtime
services:
  analyze-api:
    env_file:
      - .env
    environment:
      DATABASE_URL: postgresql+asyncpg://${POSTGRES_USER}:${POSTGRES_PASSWORD}@analyze-db:5432/${POSTGRES_DB}
      # ^ this is a composition: env_file injects POSTGRES_PASSWORD, then
      #   the :// URL is built from the env_file values. No secret in compose.

# ❌ wrong — secret is in the compose file. `docker compose config` prints it.
services:
  analyze-api:
    environment:
      POSTGRES_PASSWORD: "actual-password-here"
```

The current `docker-compose.yml` uses `env_file: - .env` for the password-bearing vars and `environment:` only for non-secret values (URLs that reference the password, internal service names, feature flags). Keep that split.

## Restart policies

Every service in the bundle uses `restart: unless-stopped`. That means:
- Docker daemon restart → all 5 services come back up
- `docker compose stop` → they stay stopped until `docker compose start`
- A single container crash → Docker restarts it (with backoff)

If a customer wants different restart behavior, they override the policy in their own `docker-compose.override.yml` (Compose's standard extension point). We don't ship overrides.

## `depends_on` is a startup hint, not a health gate

`depends_on: - analyze-db` means "start `analyze-api` after `analyze-db` has *started*." It does **not** wait for Postgres to be ready to accept connections. On a cold start, `analyze-api` may launch before `analyze-db` has finished initializing, fail the first health check, and restart. The 45-second wait in the README covers this.

A proper fix would add `healthcheck:` blocks to `analyze-db` and `ollama` and reference them in `depends_on: condition: service_healthy`. That's a known gap; not a hotfix, but worth landing eventually.

## Adding a new port

1. Pick the next free loopback port (the current set is 3000, 8000, 9000, 5432, 11434)
2. Add it to `docker-compose.yml` with the `127.0.0.1:` prefix — **never** `0.0.0.0:` or bare `:`
3. Add the URL to README, QUICK_START ("Step 3 — Verify"), and any service table in the same commit
4. If the new port is the primary access pattern for a new service, add a "first run" smoke test to `Makefile test`
5. **code-reviewer** must approve before merge

## Customer's reverse proxy (out of scope)

If a customer wants remote access:
- They put Caddy / nginx / Traefik in front of `127.0.0.1:3000` (or 8000 for direct API access)
- They add auth at the proxy (basic auth, OAuth proxy, Cloudflare Access, etc.)
- They update the README's "Back up `.env`" warning is unchanged — losing `.env` still kills the database

This is a customer-side decision. The bundle does not document or support a "remote access mode" because that would require shipping a proxy + auth surface that we'd then have to maintain.
