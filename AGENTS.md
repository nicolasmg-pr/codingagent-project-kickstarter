# AGENTS.md

This file provides guidance to coding agents working in this repository (`CLAUDE.md` includes this file via `@AGENTS.md`).

## What this is

A multi-agent plugin (`project-kickstart`, marketplace `niko-plugins`) supporting **Claude Code**, **Antigravity**, **OpenCode**, **Cursor**, **OpenAI Codex**, and **GitHub Copilot**. It ships shared Agent Skills (`skills/`, including `caveman`), platform-native lightweight subagents (`test-runner`, `lint-fixer`, `commit-writer`), and native **RTK** terminal compression hooks/plugins. There is no build, no app, no test suite — the "code" is Markdown/TOML skill and agent definitions, JSON manifests, small shell/TypeScript RTK hook wrappers, and `install.sh`.

## Validate

```bash
claude plugin validate . --strict   # Claude Code
agy plugin validate .               # Antigravity
bash -n install.sh hooks/rtk-claude.sh hooks/rtk-antigravity.sh .cursor/hooks/rtk-cursor.sh com.github.copilot/hooks/rtk-copilot.sh
./install.sh all --dry-run
```

Run validation after any change to manifests, `skills/*/SKILL.md`, subagent files, hooks, or `install.sh`.

## Structure

- `plugin.json` — Agent Plugins 1.0 universal manifest (`agent-plugins.org` closed schema + `extensions.com.openai` + `extensions.com.github.copilot`)
- `.claude-plugin/` + `.claude/agents/` + `hooks/hooks.json` — Claude Code manifests, subagents (`model: haiku`), and `PreToolUse` RTK hook
- `.antigravity-plugin/plugin.json`, `.antigravity/agents/*.md` (`subagent: true`, `model: flash`, native tool names), and root `hooks.json` + `hooks/rtk-antigravity.sh` (`PreToolUse` RTK rewrite)
- `.opencode/` — OpenCode `agents/*.md` (`mode: subagent`, provider-agnostic) and `plugins/rtk.ts` (`tool.execute.before` RTK plugin)
- `.cursor-plugin/` + `.cursor/` — Cursor manifests, `agents/*.md` (`model: fast`), and `hooks.json` + `hooks/rtk-cursor.sh`
- `.codex-plugin/` + `.agents/plugins/marketplace.json` + `.codex/agents/*.toml` — Codex manifests and TOML subagents
- `com.github.copilot/` — GitHub Copilot `agents/*.agent.md` and `hooks/hooks.json` + `hooks/rtk-copilot.sh`
- `skills/<name>/SKILL.md` — shared Agent Skills: YAML frontmatter (`name`, `description`, optional `argument-hint`) + numbered-step instructions
- `skills/<name>/references/` — supporting templates/docs a skill links to by relative path (e.g. `[references/foo.md](references/foo.md)`, matching this repo's convention)
- `.claude/agents/<name>.md` — Claude Code subagents: frontmatter (`name`, `description`, `tools`, `model: haiku`) + a short system prompt
- `install.sh` — cross-agent installer that auto-discovers all `skills/*/` and `agents/*.md`, installs native RTK hooks/plugins, and optionally enables always-on Caveman rules via `--caveman-default`

`.claude-plugin/plugin.json` intentionally omits `version` — every commit to `main` is treated as a new version in Claude Code (`/plugin update project-kickstart`).

## Conventions specific to this repo

- All generated skill/agent/template content is **English only** — the project-kickoff skill enforces this for downstream projects, and it applies here too (non-English tokenizes ~26-30% worse).
- `SKILL.md` files are lean and imperative (numbered steps, not prose explanation). Keep that style when editing them.
- Keep all six agent subagent sets (`.claude/agents/`, `.antigravity/agents/`, `.opencode/agents/`, `.cursor/agents/`, `.codex/agents/`, `com.github.copilot/agents/`) in sync when changing `test-runner`, `lint-fixer`, or `commit-writer` instructions. Keep them pinned to cheap/fast tiers and minimal permissions.
- Every RTK hook/plugin must fail-safe (silent no-op) when the `rtk` binary is absent, and must never auto-approve mutating or unsandboxed commands.
- Skills must not encourage roleplay hierarchies (PM/Scrum Master/senior-junior simulation) or reliance on unguided auto-compaction — both are explicit anti-patterns this plugin's `context-hygiene` and `feature-start` skills push back on. Keep new skills consistent with that stance.
- Reference templates (`skills/project-kickoff/references/*.md`) are templates *for other projects'* `AGENTS.md`/`CLAUDE.md`/`docs/` — don't confuse their content rules (e.g. "under 60 lines") with rules for this repo's own files.
- Vendored skills are kept **verbatim** from upstream, each with its `LICENSE.txt` beside its `SKILL.md`: `caveman` (JuliusBrussee/caveman, MIT), `frontend-design` (anthropics/skills, Apache-2.0), and the eight motion/design skills from emilkowalski/skills (MIT) — `emil-design-eng`, `apple-design`, `animation-vocabulary`, `find-animation-opportunities`, `improve-animations`, `review-animations`, `pick-ui-library`, `prototype`. Do not edit them to match this repo's house style; re-sync from upstream instead.
- Skills authored here that cite external docs put the source URL and fetch date at the top of the reference file (see `skills/caching-strategy/references/`).

## Sources

Built from vault notes: Claude Code Token Saving Tips, Context Learnings, Clear good practice, Project Review – Lessons Learnt, Solving the Training Cutoff Problem, Pulling in Fresh Docs with Web Search, Main Info About Skills, Plugins.
