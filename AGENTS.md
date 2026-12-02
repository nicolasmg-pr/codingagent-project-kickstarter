# AGENTS.md

This file provides guidance to coding agents working in this repository (`CLAUDE.md` includes this file via `@AGENTS.md`).

## What this is

A multi-agent plugin (`project-kickstart`, marketplace `niko-plugins`) supporting **Claude Code**, **Antigravity**, **Cursor**, **OpenAI Codex**, and **OpenCode**. It ships shared Agent Skills (`skills/`) and platform-native lightweight subagents (`test-runner`, `lint-fixer`, `commit-writer`) that other repos install to get clean scaffolding and token-saving habits. There is no build, no app, no test suite — the "code" is Markdown/TOML skill and agent definitions, JSON manifests, and `install.sh`.

## Validate

```bash
claude plugin validate . --strict   # Claude Code
agy plugin validate .               # Antigravity
bash -n install.sh && ./install.sh all --dry-run
```

Run validation after any change to manifests, `skills/*/SKILL.md`, subagent files, or `install.sh`.

## Structure

- `plugin.json` — Agent Plugins 1.0 universal manifest (`agent-plugins.org` closed schema + `extensions.com.openai`)
- `.claude-plugin/` — Claude Code `plugin.json` and `marketplace.json` (`niko-plugins`)
- `.antigravity-plugin/` — Antigravity native `plugin.json` and `agents/*.md` (`subagent: true`, native tool names)
- `.cursor-plugin/` + `.cursor/agents/` — Cursor `plugin.json`, `marketplace.json`, and `model: fast` subagents
- `.codex-plugin/` + `.agents/plugins/marketplace.json` + `.codex/agents/*.toml` — Codex manifest, marketplace, and TOML subagents
- `.opencode/agents/*.md` — OpenCode `mode: subagent` definitions (provider-agnostic)
- `skills/<name>/SKILL.md` — shared Agent Skills: YAML frontmatter (`name`, `description`, optional `argument-hint`) + numbered-step instructions
- `skills/<name>/references/` — supporting templates/docs a skill links to by relative path (e.g. `[references/foo.md](foo.md)`, matching this repo's convention)
- `agents/<name>.md` — Claude Code root subagents: frontmatter (`name`, `description`, `tools`, `model: haiku`) + a short system prompt
- `install.sh` — cross-agent installer that auto-discovers all `skills/*/` and `agents/*.md`

`.claude-plugin/plugin.json` intentionally omits `version` — every commit to `main` is treated as a new version in Claude Code (`/plugin update project-kickstart`).

## Conventions specific to this repo

- All generated skill/agent/template content is **English only** — the project-kickoff skill enforces this for downstream projects, and it applies here too (non-English tokenizes ~26-30% worse).
- `SKILL.md` files are lean and imperative (numbered steps, not prose explanation). Keep that style when editing them.
- Keep all five agent subagent sets (`agents/`, `.antigravity-plugin/agents/`, `.cursor/agents/`, `.codex/agents/`, `.opencode/agents/`) in sync when changing `test-runner`, `lint-fixer`, or `commit-writer` instructions. Keep them pinned to cheap/fast tiers and minimal permissions.
- Skills must not encourage roleplay hierarchies (PM/Scrum Master/senior-junior simulation) or reliance on unguided auto-compaction — both are explicit anti-patterns this plugin's `context-hygiene` and `feature-start` skills push back on. Keep new skills consistent with that stance.
- Reference templates (`skills/project-kickoff/references/*.md`) are templates *for other projects'* `AGENTS.md`/`CLAUDE.md`/`docs/` — don't confuse their content rules (e.g. "under 60 lines") with rules for this repo's own files.
- Vendored skills are kept **verbatim** from upstream, each with its `LICENSE.txt` beside its `SKILL.md`: `frontend-design` (anthropics/skills, Apache-2.0) and the eight motion/design skills from emilkowalski/skills (MIT) — `emil-design-eng`, `apple-design`, `animation-vocabulary`, `find-animation-opportunities`, `improve-animations`, `review-animations`, `pick-ui-library`, `prototype`. Do not edit them to match this repo's house style; re-sync from upstream instead.
- Skills authored here that cite external docs put the source URL and fetch date at the top of the reference file (see `skills/caching-strategy/references/`).

## Sources

Built from vault notes: Claude Code Token Saving Tips, Context Learnings, Clear good practice, Project Review – Lessons Learnt, Solving the Training Cutoff Problem, Pulling in Fresh Docs with Web Search, Main Info About Skills, Plugins.
