# RTK + Caveman install

## RTK — compresses tool output by up to 80% ([rtk-ai/rtk](https://github.com/rtk-ai/rtk))

Requires Rust's cargo:

```bash
cargo --version                     # skip next lines if already installed
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh   # choose option 1 (default)
source "$HOME/.cargo/env"
```

Install and wire into your coding agent:

```bash
cargo install --git https://github.com/rtk-ai/rtk
rtk gain      # verify: must show stats, not "command not found"

# Wire globally for your agent (run `rtk init --help` for the latest flags):
rtk init -g                    # Claude Code (default; installs PreToolUse hook)
rtk init -g --agent cursor     # Cursor
rtk init -g --agent opencode   # OpenCode
rtk init -g --agent codex      # Codex
```

Restart your agent, run any git/pnpm/test command, and check `rtk gain`.
Uninstall: `rtk init -g --uninstall`.

## Caveman — trims response verbosity ([JuliusBrussee/caveman](https://github.com/JuliusBrussee/caveman))

Requires Node >= 18. Note: the skill/plugin `caveman`, not `caveman-code` (a separate standalone agent).

Cross-agent install via Skills CLI (supports Claude Code, Cursor, Codex, OpenCode, and Antigravity):

```bash
npx skills add JuliusBrussee/caveman -g
```

Or via the upstream install script:

```bash
curl -fsSL https://raw.githubusercontent.com/JuliusBrussee/caveman/main/install.sh | bash
```

Active from message one — toggle with "normal mode" / "talk like caveman".
