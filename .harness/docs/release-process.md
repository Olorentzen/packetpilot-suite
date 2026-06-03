# Release Process — packetpilot-suite

The customer-facing artifact is `packetpilot-suite.zip` — a single archive the customer downloads, extracts, and runs. This document is the operational runbook for cutting a new release of the bundle.

## What ships in the zip

The zip is **flat** (no top-level subdirectory). Customer opens the zip, drags the contents to a folder, double-clicks `init.bat` (or runs `init.sh`), then `docker compose up -d`. A nested folder means they have to navigate into it first — that's a support ticket waiting to happen.

**Included files** (from `Makefile release` and `release.bat`):

```text
docker-compose.yml
Makefile
init.sh
init.bat
release.bat
README.md
.env.example
keys/                   (whole directory — contains SETUP_GUIDE.txt)
docs/                   (whole directory — contains QUICK_START.md, LAB_GUIDE.md, LAB_GUIDE.pdf)
```

**Excluded** (must never appear in the zip):

```text
data/                   # runtime state, gitignored, regenerable
.env                    # secrets, gitignored
.git/                   # git internals
.harness/               # team definition (this directory)
packetpilot-suite.zip   # the zip itself
__pycache__/            # python bytecode (not present here, but defensive)
```

## Build flow

### Cross-platform (`make release`)

```bash
cd C:/Users/Olore/workspace/packetpilot-suite
make release
```

What it does:
1. `rm -f packetpilot-suite.zip` (clean previous build)
2. `zip -r packetpilot-suite.zip <file list>` (see above)
3. Prints `Done: packetpilot-suite.zip`

### Windows-only (`release.bat`)

```cmd
cd C:\Users\Olore\workspace\packetpilot-suite
release.bat
```

What it does:
1. `docker compose build` — smoke test for the local Docker install. If Docker is broken, fail early (with `pause` so the user sees the error in a Windows terminal).
2. `powershell -Command "Compress-Archive -Path <file list> -DestinationPath packetpilot-suite.zip -Force"`

Both paths produce the same set of files in the zip. Cross-platform parity is the contract — if you add a file to one list, add it to the other in the same commit.

## Pre-release checklist

1. `git status` is clean on `master`, and `git log` shows the commit(s) you want to ship
2. `docker compose config` exits 0 (validates YAML + env interpolation)
3. The init trio works in dry-run: delete `.env`, run `init.bat` / `init.sh`, confirm a 24-char URL-safe password; re-run, confirm no-op
4. `make start` brings the stack up; `make test` exits 0 (license server returns a key, analyze API returns `{"status":"ok"}`)
5. The service table in README matches `docker-compose.yml` (same 5 services, same ports, same bind addresses)
6. The "Back up `.env`" warning is in README, untouched
7. The "Config is separate" note is in README, untouched
8. If `docs/LAB_GUIDE.md` changed, `docs/LAB_GUIDE.pdf` is regenerated
9. **code-reviewer** has signed off on any port-binding / env-handling / password-generation change in the diff

## Build

```bash
# Cross-platform
make release
# → produces packetpilot-suite.zip in the repo root

# OR Windows-only (with the docker smoke test baked in)
release.bat
# → produces packetpilot-suite.zip in the repo root
```

## Verify the zip

```bash
# On Linux/Mac:
unzip -l packetpilot-suite.zip

# On Windows (PowerShell):
Expand-Archive packetpilot-suite.zip -DestinationPath verify-tmp
Get-ChildItem verify-tmp -Recurse | Select-Object FullName
Remove-Item verify-tmp -Recurse -Force
```

The file list should match the **Included** list above. If `data/`, `.env`, `.git/`, `.harness/`, or `packetpilot-suite.zip` appears, **do not ship** — fix the exclude rule in `Makefile release` and `release.bat` and rebuild.

## Smoke-test the extracted zip

```bash
mkdir smoke-test && cd smoke-test
unzip ../packetpilot-suite.zip
./init.sh    # or init.bat on Windows
docker compose config    # should exit 0
# Optional: docker compose up -d && sleep 45 && docker ps
# (only if Docker is available in the test environment)
cd .. && rm -rf smoke-test
```

## Upload

The zip is uploaded to wherever the customer-facing download lives — typically the landing site (Vercel Blob). This is **out of scope** for this repo, owned by the user (and the `packetpilot-landing` repo's release flow). The download URL is stable at `https://packetpilot.db-electronics.no/api/download/suite` (or similar — confirm with the user / the landing repo).

## Record the release

Add a row to `C:\Users\Olore\workspace\RELEASE_NOTES.md` (workspace-level, not this repo):

```markdown
- **packetpilot-suite @ <commit-sha>** — <one-line summary of what shipped>. Zip: `packetpilot-suite.zip` (size: <X> MB). Tag: <bundle-vX.Y.Z> or "latest".
```

If this is a customer-facing flow change (new env var, new port, new service), update the **Bundle** row specifically and cross-link from the affected product's release notes (Config and Analyze).

## Commit and tag

```bash
cd C:/Users/Olore/workspace/packetpilot-suite
git status
git add -A
git commit -m "chore(release): packetpilot-suite @ <commit-sha>"
git push origin master
# Optional: git tag bundle-vX.Y.Z && git push origin bundle-vX.Y.Z
```

## Gotchas (don't relearn these)

- **No version in the zip filename.** The download URL is stable; the version is the commit SHA + the manifest inside. If a customer wants a specific version, they pull a specific tag and run `make release` themselves.
- **`docker compose build` in `release.bat` is a smoke test, not a build step.** The compose file uses `:latest` tags, so `compose build` rebuilds from upstream — that can take a long time and is unnecessary. If you want a real pre-release build, run `docker compose pull` first to update the `:latest` tags to current upstream.
- **`Compress-Archive` does not support globs the same way `zip` does.** `Compress-Archive -Path docs` includes the `docs` *directory*, not its files. Both `release.bat` and `Makefile release` pass the directory, not a glob, so the result is consistent — but if you refactor either, keep the directory-vs-glob shape the same.
- **PowerShell's `Compress-Archive` cannot read a file that's open by another process.** Don't run `release.bat` while `docker compose` is mid-operation on the same files.
- **Customer-side env file is `init.sh` / `init.bat`, not the zip's `.env.example`.** The zip ships `.env.example` (template, committed) — the customer's actual `.env` is generated by the init script on first run.
