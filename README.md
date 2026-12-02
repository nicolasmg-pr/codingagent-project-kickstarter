# project-kickstart

Multi-agent plugin that starts every project with clean structure and token-saving practices — including built-in **RTK** (60–90% shell output compression) and **Caveman** (terse response compression). Works natively across **Claude Code**, **Google Antigravity**, **OpenCode**, **Cursor**, **OpenAI Codex**, and **GitHub Copilot**.

## Contents

### Token-efficiency tools (built in across all 6 agents)

- **RTK hooks & plugins** — transparently rewrites dev commands (`git status`, `git diff`, `pytest`, `cargo test`, `ls`, `grep`, etc.) through [`rtk`](https://github.com/rtk-ai/rtk) before execution. Every hook is fail-safe: silent no-op if `rtk` isn't installed yet, and never auto-approves mutating/unsandboxed commands.
- **caveman** (`skills/caveman/`, vendored from [JuliusBrussee/caveman](https://github.com/JuliusBrussee/caveman), MIT) — cuts response filler while keeping code, paths, commands, and errors verbatim. Toggle with `/caveman` / `"caveman mode"` / `"normal mode"`.

### Skills (Agent Skills open standard — shared across all 6 agents)

- **project-kickoff** — scaffold git, a correct `src/`/`tests/`/`docs/` layout, a curated English `AGENTS.md` (plus optional `CLAUDE.md` `@AGENTS.md` pointer), and token-saving setup
- **feature-start** — fresh session (`/clear`, `/new`, or new chat) + new branch discipline at every feature boundary
- **fresh-docs** — search → paste → cite current official docs before framework work
- **context-hygiene** — token audit: scoped `AGENTS.md`/`CLAUDE.md`, guided compaction, delegation, prompt caching, RTK/Caveman
- **caveman** — terse caveman output mode to cut response tokens (vendored from JuliusBrussee/caveman, MIT)
- **caching-strategy** — cache and pool repeated, expensive work: LLM prompt caching, DB connection pooling, HTTP/CDN, memoization
- **retrieval-quality** — RAG precision: retrieve-then-rerank with a cross-encoder, hybrid retrieval, measured before/after
- **solution-critique** — end-of-phase review across usability, security, operability, and prompt engineering: ranked findings, then the approved fixes
- **stack-audit** — read-only audit of a Python repo against nine fixed stack constraints (Streamlit, async FastAPI, layered backend, uv, python-dotenv, pydantic, file-backed SQLite, frontend/backend separation, Makefile): MET / NOT MET with quoted evidence
- **frontend-design** — distinctive, intentional visual design guidance for UI work (from anthropics/skills, Apache-2.0)

Motion and design-engineering skills (vendored from [emilkowalski/skills](https://github.com/emilkowalski/skills), MIT):

- **emil-design-eng** — UI polish, component design, animation and transition decisions
- **apple-design** — Apple's fluid-motion and interface principles, translated to the web
- **animation-vocabulary** — name a motion effect from a loose description (crossfade, shared element transition, rubber-banding)
- **find-animation-opportunities** — sweep a UI for what should animate, and what should not
- **improve-animations** — audit a codebase's motion, emit prioritized plans for cheaper agents to execute
- **review-animations** — strict review of motion code against a craft bar (manual invoke only)
- **pick-ui-library** — curated library picks per task instead of hand-rolled components (manual invoke only)
- **prototype** — build several variants of a UI piece behind a live picker (manual invoke only)

### Subagents (native definitions per coding agent)

- **test-runner** — runs tests, reports failures only (read-only)
- **lint-fixer** — fixes mechanical lint violations, never logic
- **commit-writer** — conventional commit message from the staged diff (read-only)

| Coding Agent | Manifest / Discovery | Native Subagents | Native RTK Integration | Caveman |
| :--- | :--- | :--- | :--- | :--- |
| **Claude Code** | `.claude-plugin/plugin.json` + `marketplace.json` | `.claude/agents/*.md` (`model: haiku`) | `hooks/hooks.json` + `rtk-claude.sh` (`PreToolUse`) | Bundled skill; `--caveman-default` -> `rules/caveman.md` |
| **Antigravity** | `.antigravity-plugin/plugin.json` + root `plugin.json` | `.antigravity/agents/*.md` (`subagent: true`, `model: flash`) | `hooks.json` + `hooks/rtk-antigravity.sh` (`PreToolUse` overwrite) | Bundled skill; `--caveman-default` -> plugin `rules/caveman.md` |
| **OpenCode** | Standard `skills/` (`~/.config/opencode/skills/`) | `.opencode/agents/*.md` (`mode: subagent`) | `.opencode/plugins/rtk.ts` (`tool.execute.before`) | Bundled skill; `--caveman-default` -> `AGENTS.md` block |
| **Cursor** | `.cursor-plugin/plugin.json` + `marketplace.json` | `.cursor/agents/*.md` (`model: fast`) | `.cursor/hooks.json` + `rtk-cursor.sh` (`preToolUse`) | Bundled skill; `--caveman-default` -> `rules/caveman.mdc` |
| **Codex** | Root `plugin.json` + `.codex-plugin/plugin.json` + `.agents/plugins/marketplace.json` | `.codex/agents/*.toml` (`model_reasoning_effort = "low"`) | `rtk init -g --codex` (`RTK.md` + `AGENTS.md`) | Bundled skill; `--caveman-default` -> `AGENTS.md` block |
| **GitHub Copilot** | Root `plugin.json` (`extensions.com.github.copilot`) | `com.github.copilot/agents/*.agent.md` | `com.github.copilot/hooks/hooks.json` + `rtk-copilot.sh` (`PreToolUse`) | Bundled skill; `--caveman-default` -> `copilot-instructions.md` / `caveman.instructions.md` |

## Install

### 1. Optional prerequisite for RTK compression

All RTK hooks fail-safe if `rtk` isn't installed yet. To activate 60–90% shell output compression:

```bash
brew install rtk
# or: cargo install --git https://github.com/rtk-ai/rtk
rtk gain   # verify
```

### 2. Universal installer (skills + Caveman + native subagents + RTK hooks)

Clone the repo and run [`install.sh`](./install.sh) for any combination of agents (`install.sh` auto-discovers every skill in `skills/`):

```bash
git clone https://github.com/nicolasmg-pr/codingagent-project-kickstarter.git
cd codingagent-project-kickstarter

# Install globally for all 6 agents:
./install.sh all

# Install globally and enable Caveman by default across all 6 agents:
./install.sh all --caveman-default

# Or pick specific agents:
./install.sh antigravity opencode
./install.sh claude cursor codex copilot

# Or install into a specific project directory:
./install.sh opencode copilot --project /path/to/your-project

# Options: --link (symlinks), --skip-rtk, --caveman-default, --no-caveman-default, --dry-run, --uninstall
./install.sh all --link
./install.sh all --no-caveman-default
./install.sh all --uninstall
```

### 3. Native per-agent install methods

#### Claude Code

```text
/plugin marketplace add nicolasmg-pr/codingagent-project-kickstarter
/plugin install project-kickstart@niko-plugins
```

Local clone: `/plugin marketplace add /path/to/codingagent-project-kickstarter`.
Updates: `version` is intentionally unset in `.claude-plugin/plugin.json`, so every commit to `main` is a new version — update with `/plugin update project-kickstart`.

#### Google Antigravity

Install the complete native bundle (manifest + all 18 skills including Caveman + 3 `flash` subagents + native `PreToolUse` RTK hook):

```bash
./install.sh antigravity
```

Or install all 18 skills + the native RTK hook directly from the repo via Antigravity CLI:

```bash
agy plugin install https://github.com/nicolasmg-pr/codingagent-project-kickstarter
```

#### OpenCode

Install all 18 skills (including Caveman), native subagents (`.opencode/agents/*.md`), and the native RTK plugin (`.opencode/plugins/rtk.ts`):

```bash
./install.sh opencode
```

#### Cursor

Add the repository as a Cursor plugin/marketplace source (reads `.cursor-plugin/plugin.json`, `skills/`, `.cursor/agents/`, and `.cursor/hooks.json`), or run:

```bash
./install.sh cursor
```

#### OpenAI Codex

Install skills via the Codex plugin marketplace:

```bash
codex plugin marketplace add nicolasmg-pr/codingagent-project-kickstarter
codex plugin add project-kickstart@niko-plugins
```

To also install the native TOML subagents (`~/.codex/agents/*.toml`) and RTK instructions (`RTK.md`), run:

```bash
./install.sh codex
```

#### GitHub Copilot (CLI & VS Code)

Install natively via GitHub Copilot CLI (reads root `plugin.json` + `com.github.copilot/`):

```bash
copilot plugin install https://github.com/nicolasmg-pr/codingagent-project-kickstarter
```

Or install locally (global `~/.copilot/` or project `.github/`):

```bash
./install.sh copilot
./install.sh copilot --project /path/to/your-project
```

#### Skills-only install (all 6 agents via Skills CLI)

```bash
npx skills add nicolasmg-pr/codingagent-project-kickstarter -g
```

## Use

- Start a new project: say `"start a new project"` or invoke `project-kickoff` (`/project-kickstart:project-kickoff my-app` in Claude Code).
- Toggle terse output per session: say `"caveman mode"` / `/caveman`, and `"normal mode"` to turn it off.
- Enable Caveman by default across sessions: `./install.sh all --caveman-default` (disable later with `--no-caveman-default`).
- Check RTK savings anytime: `rtk gain`.
- Other skills (`feature-start`, `fresh-docs`, `context-hygiene`, `caching-strategy`, `retrieval-quality`, `solution-critique`, `stack-audit`, etc.) auto-trigger from their descriptions or can be invoked directly.

## Structure

```text
project-kickstart/
├── plugin.json                         # Agent Plugins 1.0 universal manifest (Codex, Cursor, Antigravity, Copilot)
├── AGENTS.md                           # Repo instructions (CLAUDE.md includes via @AGENTS.md)
├── CLAUDE.md                           # Pointer to @AGENTS.md
├── install.sh                          # Cross-agent installer (auto-discovers skills/ and .claude/agents/, wires RTK)
├── hooks.json                          # Antigravity native PreToolUse RTK hook
├── hooks/
│   ├── hooks.json                      # Claude Code PreToolUse RTK hook
│   ├── rtk-claude.sh
│   └── rtk-antigravity.sh
├── .claude-plugin/
│   ├── plugin.json                     # Claude Code plugin manifest
│   └── marketplace.json                # Claude Code marketplace catalog (niko-plugins)
├── .claude/
│   └── agents/                         # Claude Code subagents (model: haiku)
├── .antigravity-plugin/
│   └── plugin.json                     # Antigravity native plugin manifest
├── .antigravity/
│   └── agents/                         # Antigravity native subagents (subagent: true, model: flash)
├── .opencode/
│   ├── agents/                         # OpenCode native subagents (mode: subagent)
│   └── plugins/rtk.ts                  # OpenCode native RTK tool.execute.before plugin
├── .cursor-plugin/
│   ├── plugin.json                     # Cursor native plugin manifest
│   └── marketplace.json                # Cursor marketplace catalog (niko-plugins)
├── .cursor/
│   ├── agents/                         # Cursor native subagents (model: fast)
│   ├── hooks.json                      # Cursor PreToolUse RTK hook
│   └── hooks/rtk-cursor.sh
├── .codex-plugin/
│   └── plugin.json                     # Codex compatibility manifest
├── .agents/
│   └── plugins/
│       └── marketplace.json            # Codex marketplace catalog (niko-plugins)
├── .codex/
│   └── agents/                         # Codex native TOML subagents
├── com.github.copilot/
│   ├── agents/                         # GitHub Copilot native *.agent.md subagents
│   └── hooks/                          # GitHub Copilot PreToolUse RTK hook
├── skills/                             # Shared Agent Skills (18 skills, all 6 agents)
│   ├── project-kickoff/                # + references/ (folder layout, AGENTS.md & docs/ templates)
│   ├── feature-start/
│   ├── fresh-docs/
│   ├── context-hygiene/                # + references/ (RTK + Caveman setup)
│   ├── caveman/                        # + LICENSE.txt (MIT, JuliusBrussee/caveman)
│   ├── caching-strategy/               # + references/ (prompt caching, DB pooling)
│   ├── retrieval-quality/              # + references/ (BGE cross-encoder reranker)
│   ├── solution-critique/              # + references/ (usability, security, operability, prompt-engineering)
│   ├── stack-audit/
│   ├── frontend-design/                # + LICENSE.txt (Apache-2.0)
│   ├── emil-design-eng/                # ┐
│   ├── apple-design/                   # │
│   ├── animation-vocabulary/           # │ vendored from emilkowalski/skills
│   ├── find-animation-opportunities/   # │ each + LICENSE.txt (MIT)
│   ├── improve-animations/             # │ + AUDIT.md, PLAN-TEMPLATE.md
│   ├── review-animations/              # │ + STANDARDS.md
│   ├── pick-ui-library/                # │
└── prototype/                      # ┘ + PICKER.md
```

## Validate

- Claude Code: `claude plugin validate . --strict`
- Antigravity: `agy plugin validate .`
- Installer & hooks: `bash -n install.sh hooks/rtk-claude.sh hooks/rtk-antigravity.sh .cursor/hooks/rtk-cursor.sh com.github.copilot/hooks/rtk-copilot.sh && ./install.sh all --dry-run`

## Sources

Built from vault notes: Claude Code Token Saving Tips · Context Learnings · Clear good practice · Project Review – Lessons learnt · Solving the training cut off problem · Pulling in fresh docs with web search · Main info about Skills · Plugins.

## License

MIT
