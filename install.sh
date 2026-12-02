#!/usr/bin/env bash
set -euo pipefail

PLUGIN_NAME="project-kickstart"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Auto-discover every skill directory under skills/ that contains SKILL.md
SKILLS=()
for skill_dir in "${SCRIPT_DIR}/skills"/*; do
  if [[ -d "$skill_dir" && -f "${skill_dir}/SKILL.md" ]]; then
    SKILLS+=("$(basename "$skill_dir")")
  fi
done

# Auto-discover subagents from .claude/agents/*.md
AGENTS=()
for agent_file in "${SCRIPT_DIR}/.claude/agents"/*.md; do
  if [[ -f "$agent_file" ]]; then
    AGENTS+=("$(basename "$agent_file" .md)")
  fi
done

find_rtk() {
  local bin
  bin="$(command -v rtk 2>/dev/null || true)"
  for candidate in "${HOME}/.cargo/bin/rtk" "/opt/homebrew/bin/rtk" "/usr/local/bin/rtk"; do
    if [[ -z "$bin" && -x "$candidate" ]]; then
      bin="$candidate"
    fi
  done
  printf '%s' "$bin"
}

RTK_BIN="$(find_rtk)"

MODE="copy"
SCOPE="global"
PROJECT_DIR=""
ACTION="install"
DRY_RUN=0
SKIP_RTK=0
TARGETS=()

usage() {
  cat <<'EOF'
Usage: ./install.sh [AGENTS...] [OPTIONS]

Install or uninstall all project-kickstart skills (including Caveman), native subagents,
and native RTK token-compression hooks/plugins for one or more coding agents.

AGENTS (one or more, default: none — prints help):
  claude        Claude Code (~/.claude or <project>/.claude)
  antigravity   Google Antigravity (~/.gemini/config/plugins/project-kickstart or <project>/.agents/plugins/project-kickstart)
  opencode      OpenCode (~/.config/opencode or <project>/.opencode)
  cursor        Cursor (~/.cursor or <project>/.cursor)
  codex         OpenAI Codex (~/.agents/skills + ~/.codex/agents or <project>/.agents/skills + <project>/.codex/agents)
  copilot       GitHub Copilot (~/.copilot or <project>/.github)
  all           All six coding agents above

OPTIONS:
  --project [DIR]   Install into a project directory instead of global user config (default DIR: current directory)
  --link            Symlink files from this repo instead of copying (useful for local development)
  --skip-rtk        Skip installing RTK hooks/plugins/rules
  --uninstall       Remove project-kickstart skills, subagents, and RTK hooks from the selected agent(s)
  --dry-run         Print planned operations without modifying files
  -h, --help        Show this help message

Examples:
  ./install.sh all
  ./install.sh antigravity opencode
  ./install.sh copilot --project /path/to/my-repo
  ./install.sh cursor --link
  ./install.sh all --uninstall
EOF
}

log() {
  printf '%s\n' "$*"
}

run_cmd() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    printf '[dry-run]'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

install_item() {
  local src="$1"
  local dst="$2"
  run_cmd mkdir -p "$(dirname "$dst")"
  if [[ -e "$dst" || -L "$dst" ]]; then
    run_cmd rm -rf "$dst"
  fi
  if [[ "$MODE" == "link" ]]; then
    run_cmd ln -s "$src" "$dst"
  else
    run_cmd cp -R "$src" "$dst"
  fi
}

remove_item() {
  local dst="$1"
  if [[ -e "$dst" || -L "$dst" ]]; then
    run_cmd rm -rf "$dst"
  fi
}

json_escape() {
  local s="$1"
  s="${s//\\/\\\\}"
  s="${s//\"/\\\"}"
  printf '%s' "$s"
}

write_file_content() {
  local dst="$1"
  local content="$2"
  run_cmd mkdir -p "$(dirname "$dst")"
  if [[ -e "$dst" || -L "$dst" ]]; then
    run_cmd rm -rf "$dst"
  fi
  if [[ "$DRY_RUN" -eq 1 ]]; then
    printf '[dry-run] write %q\n' "$dst"
  else
    printf '%s\n' "$content" > "$dst"
  fi
}

install_skills_dir() {
  local skills_root="$1"
  for skill in "${SKILLS[@]}"; do
    install_item "${SCRIPT_DIR}/skills/${skill}" "${skills_root}/${skill}"
  done
}

remove_skills_dir() {
  local skills_root="$1"
  for skill in "${SKILLS[@]}"; do
    remove_item "${skills_root}/${skill}"
  done
}

install_agents_dir() {
  local src_dir="$1"
  local dst_dir="$2"
  local ext="$3"
  for agent in "${AGENTS[@]}"; do
    install_item "${src_dir}/${agent}.${ext}" "${dst_dir}/${agent}.${ext}"
  done
}

remove_agents_dir() {
  local dst_dir="$1"
  local ext="$2"
  for agent in "${AGENTS[@]}"; do
    remove_item "${dst_dir}/${agent}.${ext}"
  done
}

handle_claude() {
  local base
  if [[ "$SCOPE" == "global" ]]; then
    base="${HOME}/.claude"
  else
    base="${PROJECT_DIR}/.claude"
  fi
  if [[ "$ACTION" == "install" ]]; then
    log "-> Claude Code (${base}): ${#SKILLS[@]} skills, ${#AGENTS[@]} agents"
    install_skills_dir "${base}/skills"
    install_agents_dir "${SCRIPT_DIR}/.claude/agents" "${base}/agents" "md"
    if [[ "$SKIP_RTK" -eq 0 ]]; then
      if [[ "$SCOPE" == "global" && -n "$RTK_BIN" ]]; then
        run_cmd "$RTK_BIN" init -g --auto-patch --no-trust-filters </dev/null
      else
        install_item "${SCRIPT_DIR}/hooks/rtk-claude.sh" "${base}/hooks/rtk-claude.sh"
        log "   Note: installed ${base}/hooks/rtk-claude.sh; wire it under PreToolUse (matcher: Bash) in ${base}/settings.json (or run 'rtk init -g --auto-patch' once rtk is installed)."
      fi
    fi
  else
    log "-> Uninstalling Claude Code (${base})"
    remove_skills_dir "${base}/skills"
    remove_agents_dir "${base}/agents" "md"
    remove_item "${base}/hooks/rtk-claude.sh"
  fi
}

handle_antigravity() {
  local plugin_dir
  if [[ "$SCOPE" == "global" ]]; then
    plugin_dir="${HOME}/.gemini/config/plugins/${PLUGIN_NAME}"
  else
    plugin_dir="${PROJECT_DIR}/.agents/plugins/${PLUGIN_NAME}"
  fi
  if [[ "$ACTION" == "install" ]]; then
    log "-> Antigravity (${plugin_dir}): ${#SKILLS[@]} skills, ${#AGENTS[@]} agents, RTK hook"
    install_item "${SCRIPT_DIR}/.antigravity-plugin/plugin.json" "${plugin_dir}/plugin.json"
    install_item "${SCRIPT_DIR}/README.md" "${plugin_dir}/README.md"
    install_skills_dir "${plugin_dir}/skills"
    install_agents_dir "${SCRIPT_DIR}/.antigravity/agents" "${plugin_dir}/agents" "md"
    if [[ "$SKIP_RTK" -eq 0 ]]; then
      install_item "${SCRIPT_DIR}/hooks.json" "${plugin_dir}/hooks.json"
      install_item "${SCRIPT_DIR}/hooks/rtk-antigravity.sh" "${plugin_dir}/hooks/rtk-antigravity.sh"
    fi
  else
    log "-> Uninstalling Antigravity (${plugin_dir})"
    remove_item "${plugin_dir}"
  fi
}

handle_opencode() {
  local base
  if [[ "$SCOPE" == "global" ]]; then
    base="${HOME}/.config/opencode"
  else
    base="${PROJECT_DIR}/.opencode"
  fi
  if [[ "$ACTION" == "install" ]]; then
    log "-> OpenCode (${base}): ${#SKILLS[@]} skills, ${#AGENTS[@]} agents, RTK plugin"
    install_skills_dir "${base}/skills"
    install_agents_dir "${SCRIPT_DIR}/.opencode/agents" "${base}/agents" "md"
    if [[ "$SKIP_RTK" -eq 0 ]]; then
      install_item "${SCRIPT_DIR}/.opencode/plugins/rtk.ts" "${base}/plugins/rtk.ts"
    fi
  else
    log "-> Uninstalling OpenCode (${base})"
    remove_skills_dir "${base}/skills"
    remove_agents_dir "${base}/agents" "md"
    remove_item "${base}/plugins/rtk.ts"
  fi
}

handle_cursor() {
  local base
  if [[ "$SCOPE" == "global" ]]; then
    base="${HOME}/.cursor"
  else
    base="${PROJECT_DIR}/.cursor"
  fi
  if [[ "$ACTION" == "install" ]]; then
    log "-> Cursor (${base}): ${#SKILLS[@]} skills, ${#AGENTS[@]} agents, RTK hook"
    install_skills_dir "${base}/skills"
    install_agents_dir "${SCRIPT_DIR}/.cursor/agents" "${base}/agents" "md"
    if [[ "$SKIP_RTK" -eq 0 ]]; then
      install_item "${SCRIPT_DIR}/.cursor/hooks/rtk-cursor.sh" "${base}/hooks/rtk-cursor.sh"
      local cursor_cmd
      if [[ "$SCOPE" == "global" ]]; then
        cursor_cmd="./hooks/rtk-cursor.sh"
      else
        cursor_cmd=".cursor/hooks/rtk-cursor.sh"
      fi
      if [[ ! -e "${base}/hooks.json" ]]; then
        if [[ "$SCOPE" == "global" ]]; then
          install_item "${SCRIPT_DIR}/.cursor/hooks.json" "${base}/hooks.json"
        else
          write_file_content "${base}/hooks.json" "$(cat <<EOF
{
  "version": 1,
  "hooks": {
    "preToolUse": [
      {
        "command": "${cursor_cmd}",
        "matcher": "Shell"
      }
    ]
  }
}
EOF
)"
        fi
      elif [[ "$SCOPE" == "global" && -n "$RTK_BIN" ]]; then
        run_cmd "$RTK_BIN" init -g --agent cursor --auto-patch --no-trust-filters </dev/null
      else
        log "   Note: ${base}/hooks.json already exists; add ${cursor_cmd} under preToolUse (matcher: Shell) to enable RTK."
      fi
    fi
  else
    log "-> Uninstalling Cursor (${base})"
    remove_skills_dir "${base}/skills"
    remove_agents_dir "${base}/agents" "md"
    remove_item "${base}/hooks/rtk-cursor.sh"
    if [[ -f "${base}/hooks.json" ]] && grep -q "rtk-cursor\.sh" "${base}/hooks.json" 2>/dev/null; then
      log "   Note: ${base}/hooks.json still references rtk-cursor.sh; remove that entry if no longer needed."
    fi
  fi
}

handle_codex() {
  local skills_base agents_base
  if [[ "$SCOPE" == "global" ]]; then
    skills_base="${HOME}/.agents/skills"
    agents_base="${CODEX_HOME:-${HOME}/.codex}/agents"
  else
    skills_base="${PROJECT_DIR}/.agents/skills"
    agents_base="${PROJECT_DIR}/.codex/agents"
  fi
  if [[ "$ACTION" == "install" ]]; then
    log "-> Codex (skills: ${skills_base}, agents: ${agents_base}): ${#SKILLS[@]} skills, ${#AGENTS[@]} agents"
    install_skills_dir "${skills_base}"
    install_agents_dir "${SCRIPT_DIR}/.codex/agents" "${agents_base}" "toml"
    if [[ "$SKIP_RTK" -eq 0 && -n "$RTK_BIN" ]]; then
      if [[ "$SCOPE" == "global" ]]; then
        run_cmd "$RTK_BIN" init -g --codex </dev/null
      else
        if [[ "$DRY_RUN" -eq 1 ]]; then
          printf '[dry-run] (cd %q && %q init --codex </dev/null)\n' "$PROJECT_DIR" "$RTK_BIN"
        else
          (cd "$PROJECT_DIR" && "$RTK_BIN" init --codex </dev/null)
        fi
      fi
    fi
  else
    log "-> Uninstalling Codex (skills: ${skills_base}, agents: ${agents_base})"
    remove_skills_dir "${skills_base}"
    remove_agents_dir "${agents_base}" "toml"
  fi
}

handle_copilot() {
  local base
  if [[ "$SCOPE" == "global" ]]; then
    base="${HOME}/.copilot"
  else
    base="${PROJECT_DIR}/.github"
  fi
  if [[ "$ACTION" == "install" ]]; then
    log "-> GitHub Copilot (${base}): ${#SKILLS[@]} skills, ${#AGENTS[@]} agents, RTK hook"
    install_skills_dir "${base}/skills"
    install_agents_dir "${SCRIPT_DIR}/com.github.copilot/agents" "${base}/agents" "agent.md"
    if [[ "$SKIP_RTK" -eq 0 ]]; then
      install_item "${SCRIPT_DIR}/com.github.copilot/hooks/rtk-copilot.sh" "${base}/hooks/rtk-copilot.sh"
      local copilot_cmd copilot_cmd_json
      if [[ "$SCOPE" == "global" ]]; then
        copilot_cmd="${base}/hooks/rtk-copilot.sh"
        if [[ "$copilot_cmd" == *" "* ]]; then
          copilot_cmd="\"${copilot_cmd}\""
        fi
      else
        copilot_cmd=".github/hooks/rtk-copilot.sh"
      fi
      copilot_cmd_json="$(json_escape "$copilot_cmd")"
      write_file_content "${base}/hooks/rtk-rewrite.json" "$(cat <<EOF
{
  "version": 1,
  "hooks": {
    "PreToolUse": [
      {
        "type": "command",
        "command": "${copilot_cmd_json}",
        "cwd": ".",
        "timeout": 5
      }
    ],
    "preToolUse": [
      {
        "type": "command",
        "bash": "${copilot_cmd_json}",
        "cwd": ".",
        "timeoutSec": 5
      }
    ]
  }
}
EOF
)"
    fi
  else
    log "-> Uninstalling GitHub Copilot (${base})"
    remove_skills_dir "${base}/skills"
    remove_agents_dir "${base}/agents" "agent.md"
    remove_item "${base}/hooks/rtk-copilot.sh"
    remove_item "${base}/hooks/rtk-rewrite.json"
  fi
}

if [[ "$#" -eq 0 ]]; then
  usage
  exit 0
fi

while [[ "$#" -gt 0 ]]; do
  case "$1" in
    claude|antigravity|opencode|cursor|codex|copilot)
      TARGETS+=("$1")
      shift
      ;;
    all)
      TARGETS=("claude" "antigravity" "opencode" "cursor" "codex" "copilot")
      shift
      ;;
    --project)
      SCOPE="project"
      if [[ "$#" -ge 2 && "${2}" != -* && "${2}" != "claude" && "${2}" != "antigravity" && "${2}" != "opencode" && "${2}" != "cursor" && "${2}" != "codex" && "${2}" != "copilot" && "${2}" != "all" ]]; then
        PROJECT_DIR="$2"
        shift 2
      else
        PROJECT_DIR="$(pwd)"
        shift
      fi
      ;;
    --link)
      MODE="link"
      shift
      ;;
    --skip-rtk)
      SKIP_RTK=1
      shift
      ;;
    --uninstall)
      ACTION="uninstall"
      shift
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'Unknown argument: %s\n\n' "$1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ "${#TARGETS[@]}" -eq 0 ]]; then
  printf 'Error: specify at least one agent (claude, antigravity, opencode, cursor, codex, copilot, or all).\n\n' >&2
  usage >&2
  exit 1
fi

if [[ "$SCOPE" == "project" ]]; then
  if [[ ! -d "$PROJECT_DIR" ]]; then
    printf 'Error: project directory does not exist: %s\n' "$PROJECT_DIR" >&2
    exit 1
  fi
  PROJECT_DIR="$(cd "$PROJECT_DIR" && pwd)"
fi

# Deduplicate targets while preserving order
UNIQUE_TARGETS=()
for t in "${TARGETS[@]}"; do
  found=0
  for u in "${UNIQUE_TARGETS[@]+"${UNIQUE_TARGETS[@]}"}"; do
    if [[ "$u" == "$t" ]]; then
      found=1
      break
    fi
  done
  if [[ "$found" -eq 0 ]]; then
    UNIQUE_TARGETS+=("$t")
  fi
done

for target in "${UNIQUE_TARGETS[@]}"; do
  case "$target" in
    claude)      handle_claude ;;
    antigravity) handle_antigravity ;;
    opencode)    handle_opencode ;;
    cursor)      handle_cursor ;;
    codex)       handle_codex ;;
    copilot)     handle_copilot ;;
  esac
done

if [[ "$ACTION" == "install" && "$SKIP_RTK" -eq 0 && -z "$RTK_BIN" ]]; then
  log ""
  log "Tip: RTK binary not found. Hooks were installed safely (silent no-op) and will activate once you install RTK:"
  log "  brew install rtk   # or: cargo install --git https://github.com/rtk-ai/rtk"
fi

log "Done."
