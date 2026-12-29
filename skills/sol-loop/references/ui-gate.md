# Dual UI Review Gate

Whenever `git diff --name-only <base>` touches UI files (`*.tsx`, `*.jsx`, `*.css`, `*.html`,
`*.svelte`, `*.vue`, shaders, or 3D assets), pair the **Code Reviewer** with a fresh **UI Reviewer**
(from `AGENTS.md`'s role table) running in parallel:

1. **Evidence required:** Capture individual full-resolution **DPR-2 PNGs** (`deviceScaleFactor: 2`)
   in a real headless browser across `1440×900`, `768×900`, and `390×844` — never shrunken contact
   sheets.
2. **Audit against:** `deslop-ui` + repo `DESIGN.md` (if present).
3. **Anti-degradation guardrail:** Bind review fixes to `DESIGN.md` so accessibility or review
   tweaks never trade away layout softness, restraint, or typography for harsh wireframe borders or
   bolted-on controls.
4. **Interactive states:** Check hover, focus, empty, loading, narrow-width overflow, and reverse
   paths (every way in needs a way out).
