---
name: mcp-authoring
description: >-
  Best practices for building agent-first MCP servers compatible with Executor MCP, Antigravity
  ACP, and Claude Code. Use whenever designing, building, or debugging an MCP server.
---

# MCP Authoring (Agent-First)

1. **Schema budget (`< 36 KB`):** Keep total `tools/list` JSON under `36 KB` (Antigravity ACP caps
   eager MCP tool schemas around `40 KB` smallest-first and silently drops oversized tools).
2. **Auth (`OAuth 2.1 + Bearer`):** Support OAuth 2.1 (RFC 9728 + 8414 + DCR/CIMD + PKCE S256)
   alongside static Bearer tokens so 1-click gateways connect cleanly. On Cloudflare Workers with
   Static Assets, exclude `/.well-known/*` and `/mcp*` from SPA fallback (`runWorkerFirst`) so
   discovery returns JSON, not `200 text/html`.
3. **Tools-only compatibility:** Gateways like Executor do **not** expose MCP `resources/read` or
   `prompts`. Mirror every essential playbook, schema, or export as a read-only tool
   (e.g., `get_reference`).
4. **Compact responses & media:** Default list/get tools to slim payloads (`include_heavy: false`,
   pagination, granular patch tools instead of rewriting large blobs). Return short-lived signed
   HTTPS URLs for audio, image, or binary assets so agents can inspect them directly.
