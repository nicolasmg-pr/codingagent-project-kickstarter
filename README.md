# project-kickstart

Multi-agent plugin that starts every project with clean structure and token-saving practices. Works natively across **Claude Code**, **Antigravity**, **Cursor**, **OpenAI Codex**, and **OpenCode**.

## Contents

### Skills (Agent Skills open standard — shared across all 5 agents)

- **project-kickoff** — scaffold git, a correct `src/`/`tests/`/`docs/` layout, a curated English `AGENTS.md` (plus optional `CLAUDE.md` `@AGENTS.md` pointer), and token-saving setup
- **feature-start** — fresh session (`/clear`, `/new`, or new chat) + new branch discipline at every feature boundary
- **fresh-docs** — search → paste → cite current official docs before framework work
- **context-hygiene** — token audit: scoped `AGENTS.md`/`CLAUDE.md`, guided compaction, delegation, prompt caching, RTK/Caveman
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

| Coding Agent | Plugin / Skills Format | Native Subagents | Cost / Speed Tier |
| :--- | :--- | :--- | :--- |
| **Claude Code** | `.claude-plugin/plugin.json` + `marketplace.json` | `agents/*.md` | `model: haiku` |
| **Antigravity** | `.antigravity-plugin/plugin.json` + root `plugin.json` | `.antigravity-plugin/agents/*.md` | Native subagent tools (`run_command`, `read_file`, `edit_file`) |
| **Cursor** | `.cursor-plugin/plugin.json` + `marketplace.json` | `.cursor/agents/*.md` | `model: fast`, `readonly: true` where applicable |
| **Codex** | Root `plugin.json` + `.codex-plugin/plugin.json` + `.agents/plugins/marketplace.json` | `.codex/agents/*.toml` | `model_reasoning_effort = "low"`, `sandbox_mode` |
| **OpenCode** | Standard `skills/` (`~/.config/opencode/skills/` or `~/.agents/skills/`) | `.opencode/agents/*.md` | `mode: subagent`, scoped `permissions` |

## Install

### Quick universal installer (all skills + native subagents)

Clone the repo and run [`install.sh`](./install.sh) for any combination of agents (`install.sh` auto-discovers every skill in `skills/`):

```bash
git clone https://github.com/nicolasmg-pr/claudecode-project-kickstarter.git
cd claudecode-project-kickstarter

# Install globally for all 5 agents:
./install.sh all

# Or pick specific agents:
./install.sh antigravity opencode cursor codex claude

# Or install into a specific project directory:
./install.sh codex opencode --project /path/to/your-project

# Use --link for symlinks (live updates on git pull) or --uninstall to remove:
./install.sh all --link
./install.sh all --uninstall
```

### Native per-agent install methods

#### Claude Code

```text
/plugin marketplace add nicolasmg-pr/claudecode-project-kickstarter
/plugin install project-kickstart@niko-plugins
```

Local clone: `/plugin marketplace add /path/to/claudecode-project-kickstarter`.
Updates: `version` is intentionally unset in `.claude-plugin/plugin.json`, so every commit to `main` is a new version — update with `/plugin update project-kickstart`.

#### Google Antigravity

Install the full native bundle (manifest + all skills + Antigravity-native subagents):

```bash
./install.sh antigravity
```

Or install directly via the Antigravity CLI:

```bash
agy plugin install https://github.com/nicolasmg-pr/claudecode-project-kickstarter
```

#### Cursor

Add the repository as a plugin/marketplace source in Cursor (reads `.cursor-plugin/plugin.json`, `skills/`, and `.cursor/agents/`), or install locally with:

```bash
./install.sh cursor
```

#### OpenAI Codex

Install skills via the Codex plugin marketplace:

```bash
codex plugin marketplace add nicolasmg-pr/claudecode-project-kickstarter
codex plugin add project-kickstart@niko-plugins
```

To also install the native TOML subagents (`~/.codex/agents/*.toml`), run:

```bash
./install.sh codex
```

#### OpenCode

Install both skills and native subagents (`.opencode/agents/*.md`):

```bash
./install.sh opencode
```

Skills-only install via the Skills CLI (works across all 5 agents):

```bash
npx skills add nicolasmg-pr/claudecode-project-kickstarter -g
```

## Use

Start a new project: say `"start a new project"` or invoke the `project-kickoff` skill (e.g., `/project-kickstart:project-kickoff my-app` in Claude Code, or ask your agent to run `project-kickoff`).
The other skills auto-trigger from their descriptions or can be invoked directly.

## Structure

```text
project-kickstart/
├── plugin.json                         # Agent Plugins 1.0 universal manifest (Codex, Cursor, Antigravity)
├── AGENTS.md                           # Repo instructions (CLAUDE.md includes via @AGENTS.md)
├── CLAUDE.md                           # Pointer to @AGENTS.md
├── install.sh                          # Cross-agent installer (auto-discovers skills/ and agents/)
├── .claude-plugin/
│   ├── plugin.json                     # Claude Code plugin manifest
│   └── marketplace.json                # Claude Code marketplace catalog (niko-plugins)
├── .antigravity-plugin/
│   ├── plugin.json                     # Antigravity native plugin manifest
│   └── agents/                         # Antigravity native subagents
├── .cursor-plugin/
│   ├── plugin.json                     # Cursor native plugin manifest
│   └── marketplace.json                # Cursor marketplace catalog (niko-plugins)
├── .cursor/
│   └── agents/                         # Cursor native subagents (model: fast)
├── .codex-plugin/
│   └── plugin.json                     # Codex compatibility manifest
├── .agents/
│   └── plugins/
│       └── marketplace.json            # Codex marketplace catalog (niko-plugins)
├── .codex/
│   └── agents/                         # Codex native TOML subagents
├── .opencode/
│   └── agents/                         # OpenCode native subagents (mode: subagent)
├── skills/                             # Shared Agent Skills (all 5 agents)
│   ├── project-kickoff/                # + references/ (folder layout, AGENTS.md & docs/ templates)
│   ├── feature-start/
│   ├── fresh-docs/
│   ├── context-hygiene/                # + references/ (RTK + Caveman install)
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
│   └── prototype/                      # ┘ + PICKER.md
└── agents/                             # Claude Code root subagents (model: haiku)
    ├── test-runner.md
    ├── lint-fixer.md
    └── commit-writer.md
```

## Validate

- Claude Code: `claude plugin validate . --strict`
- Antigravity: `agy plugin validate .`
- Dry-run installer: `./install.sh all --dry-run`

## Sources

Built from vault notes: Claude Code Token Saving Tips · Context Learnings · Clear good practice · Project Review – Lessons learnt · Solving the training cut off problem · Pulling in fresh docs with web search · Main info about Skills · Plugins.

## License

MIT
