---
name: ui-craft
description: >-
  Amine's UI craft, Mobbin full-res reference discipline, 3-option prototyping, and DPR-2 visual
  QA playbook. Use alongside deslop-ui for new screens, redesigns, visual references, or 3D/DPR-2 QA.
---

# UI Craft

Always load and apply `deslop-ui` alongside this skill. Do not repeat its rules here — this skill
covers visual references, prototyping, model prompting, and pixel-level verification.

## 1. Lock Visual Truth First
- Read or create a lean `DESIGN.md` (`<= 120` lines): tokens, surfaces, layout rules,
  **Customization Ledger** (explicit divergences from references), and **Anti-Degradation
  Guardrails** (so review/a11y passes never trade soft hairlines or restraint for harsh wireframe
  borders or bolted-on controls).

## 2. Full-Res & Neutral Visual References
- Pull references via Executor `mobbin` (or local refs) at **full resolution (`>= 1000px` wide)**
  and inspect every image with `MediaResolution: "high"`. Never design from low-res thumbnails,
  compressed previews, or metadata alone, and never guess missing screens.
- **Never name third-party reference apps** in prompts, docs, code, or comments passed to Claude
  models (named apps trigger drift or refusals). Pass raw full-res images under neutral filenames
  paired with the Customization Ledger.
- **AI visual ideation (`fal_ai` / image-edit models):** Anchor edits on real DPR-2 screenshots of
  the live prototype using high-craft views — never send unconstrained creative directors or crude
  box mockups.

## 3. UI Winning Playbook (New Screens & Redesigns)
1. Study full-res references (`MediaResolution: "high"`).
2. Build **3 structurally different interactive HTML options** before writing production app code.
3. Critique your own options against `deslop-ui` and delete excess before presenting them.
4. Implement with the **Implementer** role from `AGENTS.md` (`effort: "medium"`), adding
   `"Make visuals look better."` on visual, UI, or 3D build passes. Never implement UI/shaders/3D
   directly from Gemini when orchestrating.
5. Delete obsolete plumbing and zombie code whenever removing or replacing UI.

## 4. DPR-2 Live Verification & Dual Review
- Capture **individual full-resolution DPR-2 PNGs (`deviceScaleFactor: 2`)** in live headless
  Chrome at `1440×900`, `768×900`, and `390×844` — never shrunken contact sheets.
- Run **Dual Review** (`sol-loop`): **Code Reviewer** (`high`, code/state/Clauderail) + fresh
  **UI Reviewer** (`high`, DPR-2 visual audit bound to `deslop-ui` + `DESIGN.md`).
- For 3D, WebGPU/TSL, or shader scenes, also read [`references/3d-qa.md`](references/3d-qa.md).
