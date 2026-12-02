# RTK + Caveman setup (all 6 coding agents)

`project-kickstart` bundles **Caveman** (`skills/caveman/`) and ships **native RTK hooks/plugins** for Claude Code, Antigravity, OpenCode, Cursor, Codex, and GitHub Copilot. All RTK hooks no-op silently when the `rtk` binary is not installed, so installing the plugin never breaks an environment without Rust/RTK.

## RTK — compresses tool output by 60–90% ([rtk-ai/rtk](https://github.com/rtk-ai/rtk))

Install the `rtk` binary once (macOS/Linux):

```bash
# Homebrew (fastest on macOS/Linux):
brew install rtk

# Or install script:
curl -fsSL https://raw.githubusercontent.com/rtk-ai/rtk/refs/heads/master/install.sh | sh

# Or Cargo (requires Rust):
cargo install --git https://github.com/rtk-ai/rtk
```

Verify the right binary is installed (must show stats, not "command not found" or Rust Type Kit):

```bash
rtk --version
rtk gain
```

### Wire RTK per coding agent

When you run `./install.sh <agent>`, `project-kickstart` installs the native RTK hook/plugin automatically:

- **Antigravity**: bundled `hooks.json` + `hooks/rtk-antigravity.sh` (`PreToolUse` on `run_command`)
- **OpenCode**: bundled `.opencode/plugins/rtk.ts` (`tool.execute.before` plugin)
- **Claude Code**: bundled `hooks/hooks.json` + `hooks/rtk-claude.sh` (`PreToolUse` on `Bash`)
- **Cursor**: bundled `.cursor/hooks.json` + `.cursor/hooks/rtk-cursor.sh` (`preToolUse` on `Shell`)
- **GitHub Copilot**: bundled `com.github.copilot/hooks/hooks.json` + `rtk-copilot.sh` (`PreToolUse` / `preToolUse`)
- **Codex**: wired via `rtk init -g --codex` (creates `~/.codex/RTK.md` + `@RTK.md` in `~/.codex/AGENTS.md`)

You can also wire RTK directly with `rtk init` at any time:

```bash
rtk init -g --auto-patch      # Claude Code
rtk init -g --opencode        # OpenCode
rtk init -g --agent cursor    # Cursor
rtk init -g --codex           # Codex
rtk init -g --copilot         # GitHub Copilot
rtk init --agent antigravity  # Antigravity (project rule fallback)
```

Check savings with `rtk gain` or `rtk gain --history`. Uninstall RTK hooks with `rtk init -g --uninstall`.

## Caveman — trims response verbosity ([JuliusBrussee/caveman](https://github.com/JuliusBrussee/caveman))

The MIT-licensed `caveman` skill is bundled directly in this plugin at `skills/caveman/SKILL.md` — no separate install needed.

- Activate on demand: `/caveman`, `"caveman mode"`, `"talk like caveman"`, or `"less tokens"`
- Deactivate: `"stop caveman"` or `"normal mode"`

### Enable Caveman by default (always-on rule across all 6 agents)

Pass `--caveman-default` to `install.sh` to install an always-on Caveman rule (and `--no-caveman-default` to remove it without uninstalling the rest of `project-kickstart`):

```bash
./install.sh all --caveman-default
./install.sh antigravity --caveman-default
./install.sh all --no-caveman-default
```

Always-on rule targets per agent (global / `--project <DIR>`):

- **Claude Code**: `~/.claude/rules/caveman.md` / `<DIR>/.claude/rules/caveman.md`
- **Antigravity**: `~/.gemini/config/plugins/project-kickstart/rules/caveman.md` / `<DIR>/.agents/plugins/project-kickstart/rules/caveman.md`
- **OpenCode**: managed marker block in `~/.config/opencode/AGENTS.md` / `<DIR>/AGENTS.md`
- **Cursor**: `~/.cursor/rules/caveman.mdc` / `<DIR>/.cursor/rules/caveman.mdc` (`alwaysApply: true`)
- **Codex**: managed marker block in `${CODEX_HOME:-~/.codex}/AGENTS.md` / `<DIR>/AGENTS.md`
- **GitHub Copilot**: managed marker block in `~/.copilot/copilot-instructions.md` / `<DIR>/.github/instructions/caveman.instructions.md` (`applyTo: "**"`)

To update from upstream standalone:

```bash
npx skills add JuliusBrussee/caveman -g
```
