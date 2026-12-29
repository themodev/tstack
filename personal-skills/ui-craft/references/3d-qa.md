# 3D, Shader & WebGPU QA Reference

Apply when building or auditing Three.js, WebGPU/TSL, WebGL2, or custom shader scenes:

- **Pixel-level blind gate:** Before handing off any new/rebuilt 3D scene or asset, run a fresh
  blind **Implementer** (`effort: "medium"`) pixel-level audit over individual DPR-2 multi-angle +
  close-up + symmetric-detail shots (never contact sheets).
- **WebKit & Linux/Wayland stability:**
  - Default Apple WebKit (Safari & all iOS browsers) to **WebGL2** with `alpha: true` unless WebGPU
    is explicitly requested (avoids black flashes and frame-pacing stutter). Never resize the canvas
    mid-drag; pre-render shadow maps before the main pass.
  - Prefer `WebGPURenderer` + TSL / `MeshPhysicalMaterial`, lean LODs, and standard shadows over
    heavy multi-shell overdraw, 120Hz main-thread loops, or single-frame warmup floods that trip
    GPU watchdogs.
- **Browser capture safety:** Follow `boat-sandbox` — strictly one headless SwiftShader Chromium at
  a time on CPU-only sandboxes, and never run Playwright/Chromium on Modal GPU containers.
