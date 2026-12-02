---
name: context-hygiene
description: Audit and reduce token usage in the current session and project setup. Use when the session gets long, output quality degrades, costs climb, or when asked to save tokens, compact context, or clean up AGENTS.md or CLAUDE.md.
---

# Context Hygiene

Audit the session and project setup for token waste. Work the checklist, report findings, apply only the fixes the user approves.

## Checklist

1. **English everywhere.** `AGENTS.md`, `CLAUDE.md`, skills, and prompts in other languages tokenize ~26-30% worse. Offer to translate.
2. **Scoped project instructions (`AGENTS.md` / `CLAUDE.md`).** Flag generic guidelines, unused skills, duplicate instruction files (prefer `AGENTS.md` with a one-line `@AGENTS.md` in `CLAUDE.md`), and anything not specific to this project — context rot eats startup context and degrades output. Move long, sometimes-relevant material to `docs/`.
3. **Session boundaries.** Topic switch → user starts a fresh session (`/clear` in Claude Code, `/new` in Codex/OpenCode, or a new chat in Cursor/Antigravity/Copilot). Long session → guided compaction: draft an explicit `/compact` instruction (or a compact keep/discard handoff summary for a fresh session if the agent has no `/compact` command). Never rely on unguided auto-compaction.
4. **Delegation.** Tests, lint fixes, commit messages → the bundled lightweight subagents (`test-runner`, `lint-fixer`, `commit-writer`). Subagents start with a clean context on a faster, cheaper model tier.
5. **No roleplay hierarchies.** Simulating PM / Scrum Master / senior-junior teams forces useless planning and reporting loops. The user plans; the agent executes.
6. **Memory.** A flat `memory.md` is injected in full into every prompt — cost grows with knowledge. Prefer semantic memory via MCP (e.g. Mem0): structured storage, retrieve only what is relevant.
7. **Prompt caching.** Any repeated LLM call with a stable prefix (system prompt, tool definitions, RAG documents) should cache it — reads cost ~0.1x on Anthropic. Order the prompt stable-first, volatile last, and verify `cached_tokens` is non-zero → `caching-strategy` skill.
8. **Terminal I/O & response compression.** RTK compresses tool output by 60–90% via the plugin's bundled hooks/plugins (verify with `rtk gain`); the bundled `caveman` skill trims response verbosity (toggle with `"caveman mode"` / `"normal mode"`). Setup & per-agent details: [references/rtk-caveman.md](references/rtk-caveman.md).

## Output

End with a short report: what was found, what was changed, estimated impact.
