---
name: ui-craft
description: >-
  Visual reference discipline, 3-option prototyping, Implementer prompting, and DPR-2 visual QA.
  Load alongside deslop-ui for new screens, redesigns, Mobbin references, or 3D/DPR-2 QA.
---

# UI Craft

Always load `deslop-ui` alongside this skill.

## 1. Visual Truth
Maintain a lean `DESIGN.md` (`<= 120` lines): tokens, surfaces, layout rules, **Customization Ledger** (explicit divergences from references), and **Anti-Degradation Guardrails** (preventing review/a11y passes from trading restraint for harsh wireframe borders or bolted-on controls).

## 2. Full-Res & Neutral References
- Fetch references via Executor `mobbin` (or local files) at full resolution (`>= 1000px` wide) and inspect with `MediaResolution: "high"`. Never design from thumbnails, metadata alone, or guessed screens.
- **Never name third-party reference apps** in prompts, docs, code, or comments sent to Claude models. Pass full-res images under neutral filenames paired with the Customization Ledger.
- **AI ideation (`fal_ai` / image-edit):** Anchor on real DPR-2 screenshots of the live prototype — never crude wireframes or unconstrained prompts.

## 3. Build Sequence (New Screens & Redesigns)
1. Inspect full-res references (`MediaResolution: "high"`).
2. Build **3 structurally different interactive HTML options** before production code.
3. Audit options against `deslop-ui` and strip excess before presenting.
4. Delegate production build to **Implementer** (`AGENTS.md` role, `effort: "medium"`), including `"Make visuals look better."` on visual/UI/3D passes. Never code UI/shaders/3D inline from Gemini.
5. Delete obsolete plumbing and dead UI code when replacing surfaces.

## 4. DPR-2 QA & Dual Review
- Capture **individual full-res DPR-2 PNGs (`deviceScaleFactor: 2`)** in headless Chrome at `1440×900`, `768×900`, `390×844` — never contact sheets.
- Run **Dual Review** (`sol-loop`): **Code Reviewer** (`high`) + fresh **UI Reviewer** (`high`, audited against `deslop-ui` + `DESIGN.md`).
- For 3D, WebGPU/TSL, or shaders, read [`references/3d-qa.md`](references/3d-qa.md).
