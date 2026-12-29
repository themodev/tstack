---
name: boat-sandbox
description: >-
  Boat.dev runtime traps beyond the built-in boat skill: non-interactive host CLI env, _port_auth
  cookie checks, persistent systemd previews, RAM/SwiftShader limits, and Modal GPU traps. Load
  when exposing previews, running persistent services, or running heavy/3D compute on Boat.dev.
---

# Boat Sandbox Traps

## Previews & Persistence
- **Non-interactive env:** `~/.bashrc` is skipped; always pass `ASCII_API_URL` explicitly:
  ```bash
  ASCII_API_URL="https://boat.dev" host <port> --title "<app-name>"
  ```
- **Reachability:** Never return `localhost` or `10.x` WireGuard URLs. Never use paid `modal serve` when Boat `host` works.
- **Verify gateway:** `host` URLs return `302` setting `_port_auth` before `200`. Probe with `curl -sS -L -c "$CJ" -b "$CJ" "<url>"`, not `curl -I`.
- **Persistent previews:** Keep dev servers bound to your shell unless persistence across restarts is requested; then create an enabled `systemd --user` unit (`Linger=yes`, `--host 0.0.0.0 --port <port> --strictPort`, `Restart=always`) serving a persistent path (never `/tmp`).
- **Idle TTL & `/etc`:** Never fake keepalives with cron/loops — run `boat extend` or report remaining TTL. Boat wipes `/etc` on resume (`~/.t3/userdata/settings.json` persists; `/etc/machine-info` does not).

## Compute, Browser & GPU
- **Headless Chromium:** Run max **1** headless SwiftShader browser at a time on 8-vCPU/15 GiB boxes (isolated `--user-data-dir` + unique debug ports; `chrome-devtools-mcp` must pass `--headless --isolated --no-usage-statistics`).
- **Native builds/solvers:** Run foreground single-process (`OMP_NUM_THREADS=4`). Never background (`&`) alongside Vite/Chromium.
- **Modal GPU:** CUDA/batch compute only with explicit small budget. **Never** run Playwright/Chromium on Modal GPU — gVisor hides `/dev/dri` (CPU SwiftShader at GPU cost).
- **CAPTCHA:** Stop after 1 CAPTCHA block and ask user.
