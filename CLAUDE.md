# Kampoeng Tedoeh — notes for Claude

Roblox farming game in Luau, built with Rojo. Owner plays it and gives feedback; Claude writes all code and docs.

## Start here
- Branch: `feat/v.7`. Build for release is not set up yet.
- Read `docs/Home.md` first (map of all docs). Read only the section you need: grep the headings first (`grep -n "^## " docs/<file>.md`), never load all of `docs/01_GDD…` at once.
- Status source of truth: `docs/06_Roadmap.md`, the **Status** column. Start each session at its **Handoff** block.

## Checks (run before every commit)
- `selene src`: 0 errors. Warning baseline is **75**; it must not go up.
- `rojo build default.project.json -o "$TEMP/kt_check.rbxl"`: exit 0.
- Self-checks and Studio playtest steps: `docs/dev/QA_Claude_Code.md`. Claude Code runs them itself; the owner does not test until gameplay through house building is done.

## Rules
- One task = one commit: `<type>(<id>): <short>`, e.g. `fix(T0): …`.
- Docs that describe the changed behavior are updated in the same commit (GDD, GUI 05, Quest 03, Roadmap).
- Never mark a task DONE without the self-checks in `docs/dev/QA_Claude_Code.md`. Say how it was run (Studio, which steps). Anything the UI could not do is labelled "remote path, not UI" and stays DONE-CODE.
- After each task, update the Handoff block in `docs/06_Roadmap.md`.

## Tutorial GUI rules (LOCKED, from owner playtests)
- Spotlight dim only for first-time steps that target a fixed HUD button: one overlay with a hole, never blocks the joystick, releases after 25 s.
- Floating GUI and world targets: yellow outline only, first time only.
- Repeat steps: toast only.
- One instruction surface per step.
- One toast system in one place under the Koin/Bunga bar (GUI 4.2). No module makes its own hint label.
- Aksi-slot buttons are one round component.

## Working with the repo
- Ignore `kmpgtdh/` (not ours; do not stage or delete it).
- Obsidian per-machine files in `docs/.obsidian/` stay ignored; only `app.json` is tracked.
- Owner decisions are logged in `docs/02_Keputusan.md` (K-nn). Add a K-nn there, not in code comments. Change GDD, Quest, or GUI rules (including GUI section 0) only when the owner asks.

## Agent skills

### Issue tracker

GitHub Issues via `gh`, repo `mfahmifauzii-ui/kampoengtedoeh`. See `docs/agents/issue-tracker.md`.

### Domain docs

Single-context: `GLOSSARY.md` and `docs/adr/` at the repo root. See `docs/agents/domain.md`.
