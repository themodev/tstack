---
name: mcp-authoring
description: >-
  Constraints for building MCP servers compatible with Executor MCP, Antigravity ACP, and Claude
  Code. Load when designing, building, or debugging an MCP server.
---

# MCP Authoring

1. **Schema cap (`< 36 KB`):** Keep total `tools/list` JSON under `36 KB` (Antigravity ACP caps eager schemas ~`40 KB` smallest-first and drops oversized tools).
2. **Auth (`OAuth 2.1 + Bearer`):** Support OAuth 2.1 (RFC 9728, 8414, DCR/CIMD, PKCE S256) plus static Bearer. On Cloudflare Workers Static Assets, exclude `/.well-known/*` and `/mcp*` from SPA fallback (`runWorkerFirst`) so discovery returns JSON, not HTML.
3. **Tools-only gateways:** Executor does not expose `resources/read` or `prompts`; mirror playbooks, schemas, and exports as read-only tools (e.g., `get_reference`).
4. **Slim payloads & media:** Default list/get tools to compact output (`include_heavy: false`, pagination, granular patch tools). Return short-lived signed HTTPS URLs for audio/image/binary assets.
