# Project Verification Skill Template (`verify-<app>`)

When an app grows complex enough that agents keep missing surfaces or regressions, scaffold a
project-local verification skill instead of adding prose to `AGENTS.md`:

```text
.agents/skills/verify-<app>/
├── SKILL.md                    # launch, doctor/healthcheck, drive commands, clean up
└── references/
    └── features/
        ├── README.md           # feature index, preconditions, sweep order
        └── <area>.md           # 1 short behavior-level file per surface/feature
```

## Each `<area>.md` answers only 4 questions
1. **What exists:** user-visible controls and states (not internal component names).
2. **How a user reaches it:** exact route, nav click, or shortcut.
3. **How to drive & prove it:** CLI/browser steps + assertions (success, cancel, error, empty, reload).
4. **What usually lies:** known false positives (e.g., green mocked unit tests hiding broken layout
   or stale cache).

Update the relevant `<area>.md` in the same PR whenever UI or behavior changes.
