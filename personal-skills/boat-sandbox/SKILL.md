---
name: boat-sandbox
description: >-
  Non-obvious Boat.dev sandbox gotchas beyond the built-in boat skill: non-interactive host CLI
  env, _port_auth cookie verification, persistent systemd previews, RAM/SwiftShader limits, and
  Modal GPU traps. Use when exposing previews, running services, or heavy/3D compute on Boat.dev.
---

# Boat Sandbox Gotchas

Supplements the sandbox's built-in `boat` skill with hard-won runtime traps — do not duplicate
basic `host` usage.

## Live Previews & Persistence
- **Non-interactive shell env:** Boat exports `ASCII_API_URL` only in `~/.bashrc`, which
  non-interactive agent shells skip. Always pass it explicitly when calling `host`:
  ```bash
  ASCII_API_URL="https://boat.dev" host <port> --title "<app-name>"
  ```
- **Never give `localhost` or internal `10.x` WireGuard URLs** — they are unreachable from phone
  and laptop. Never pay for `modal serve` when Boat `host` is free.
- **Cookie-jar verification:** Boat's preview gateway returns `302` setting `_port_auth` before
  `200`. Verify public URLs with `curl -sS -L -c "$CJ" -b "$CJ" "<url>"`, not plain `curl -I`.
- **Persistent previews:** Keep ordinary dev servers tied to your shell. Only when asked for a
  preview that survives session/VM restarts, create an enabled `systemd --user` unit
  (`Linger=yes`, `--host 0.0.0.0 --port <port> --strictPort`, `Restart=always`) serving a
  persistent directory (never `/tmp`).
- **VM idle TTL:** Never fake keepalives with cron/timers/loops — use `boat extend` or report
  remaining TTL plainly. Note that Boat wipes `/etc` on resume (`t3 environment name` persists in
  `~/.t3/userdata/settings.json`; `/etc/machine-info` does not).

## CPU, RAM, Browser & Paid GPU Limits
- **Headless Chromium:** On 8-vCPU / 15 GiB sandboxes, run strictly **one** headless SwiftShader
  browser at a time (use isolated `--user-data-dir` + unique debug ports if needed; for
  `chrome-devtools-mcp`, always pass `--headless --isolated --no-usage-statistics`).
- **Heavy native builds/solvers:** Run C++/Rust/cloth-drape jobs foreground single-process
  (`OMP_NUM_THREADS=4`). Never background (`&`) heavy native builds alongside Vite or Chromium
  (starves RAM and hangs the VM).
- **Modal GPU trap:** Use Modal strictly for CUDA/GPU compute or bounded batch jobs with an
  explicit small budget. **Never run Playwright / headless Chromium on Modal GPU containers** —
  gVisor hides `/dev/dri`, so Chromium silently runs CPU SwiftShader while billing GPU rates.
- **CAPTCHA fail-fast:** Datacenter/headless Chrome fails reCAPTCHA. Stop after 1 CAPTCHA block
  and ask the user instead of burning retries.
