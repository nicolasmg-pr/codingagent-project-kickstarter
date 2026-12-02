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

# Auto-discover subagents from root agents/*.md
AGENTS=()
for agent_file in "${SCRIPT_DIR}/agents"/*.md; do
  if [[ -f "$agent_file" ]]; then
    AGENTS+=("$(basename "$agent_file" .md)")
  fi
done

MODE="copy"
SCOPE="global"
PROJECT_DIR=""
ACTION="install"
DRY_RUN=0
TARGETS=()

usage() {
  cat <<'EOF'
Usage: ./install.sh [AGENTS...] [OPTIONS]

Install or uninstall all project-kickstart skills and native subagents for one or more coding agents.

AGENTS (one or more, default: none — prints help):
  claude        Claude Code (~/.claude or <project>/.claude)
  antigravity   Google Antigravity (~/.gemini/config/plugins/project-kickstart or <project>/.agents/plugins/project-kickstart)
  cursor        Cursor (~/.cursor or <project>/.cursor)
  codex         OpenAI Codex (~/.agents/skills + ~/.codex/agents or <project>/.agents/skills + <project>/.codex/agents)
  opencode      OpenCode (~/.config/opencode or <project>/.opencode)
  all           All five coding agents above

OPTIONS:
  --project [DIR]   Install into a project directory instead of global user config (default DIR: current directory)
  --link            Symlink files from this repo instead of copying (useful for local development)
  --uninstall       Remove project-kickstart skills and subagents from the selected agent(s)
  --dry-run         Print planned operations without modifying files
  -h, --help        Show this help message

Examples:
  ./install.sh all
  ./install.sh antigravity opencode
  ./install.sh codex --project /path/to/my-repo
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
    install_agents_dir "${SCRIPT_DIR}/agents" "${base}/agents" "md"
  else
    log "-> Uninstalling Claude Code (${base})"
    remove_skills_dir "${base}/skills"
    remove_agents_dir "${base}/agents" "md"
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
    log "-> Antigravity (${plugin_dir}): ${#SKILLS[@]} skills, ${#AGENTS[@]} agents"
    install_item "${SCRIPT_DIR}/.antigravity-plugin/plugin.json" "${plugin_dir}/plugin.json"
    install_item "${SCRIPT_DIR}/README.md" "${plugin_dir}/README.md"
    install_skills_dir "${plugin_dir}/skills"
    install_agents_dir "${SCRIPT_DIR}/.antigravity-plugin/agents" "${plugin_dir}/agents" "md"
  else
    log "-> Uninstalling Antigravity (${plugin_dir})"
    remove_item "${plugin_dir}"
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
    log "-> Cursor (${base}): ${#SKILLS[@]} skills, ${#AGENTS[@]} agents"
    install_skills_dir "${base}/skills"
    install_agents_dir "${SCRIPT_DIR}/.cursor/agents" "${base}/agents" "md"
  else
    log "-> Uninstalling Cursor (${base})"
    remove_skills_dir "${base}/skills"
    remove_agents_dir "${base}/agents" "md"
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
  else
    log "-> Uninstalling Codex (skills: ${skills_base}, agents: ${agents_base})"
    remove_skills_dir "${skills_base}"
    remove_agents_dir "${agents_base}" "toml"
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
    log "-> OpenCode (${base}): ${#SKILLS[@]} skills, ${#AGENTS[@]} agents"
    install_skills_dir "${base}/skills"
    install_agents_dir "${SCRIPT_DIR}/.opencode/agents" "${base}/agents" "md"
  else
    log "-> Uninstalling OpenCode (${base})"
    remove_skills_dir "${base}/skills"
    remove_agents_dir "${base}/agents" "md"
  fi
}

if [[ "$#" -eq 0 ]]; then
  usage
  exit 0
fi

while [[ "$#" -gt 0 ]]; do
  case "$1" in
    claude|antigravity|cursor|codex|opencode)
      TARGETS+=("$1")
      shift
      ;;
    all)
      TARGETS=("claude" "antigravity" "cursor" "codex" "opencode")
      shift
      ;;
    --project)
      SCOPE="project"
      if [[ "$#" -ge 2 && "${2}" != -* && "${2}" != "claude" && "${2}" != "antigravity" && "${2}" != "cursor" && "${2}" != "codex" && "${2}" != "opencode" && "${2}" != "all" ]]; then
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
  printf 'Error: specify at least one agent (claude, antigravity, cursor, codex, opencode, or all).\n\n' >&2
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
    cursor)      handle_cursor ;;
    codex)       handle_codex ;;
    opencode)    handle_opencode ;;
  esac
done

log "Done."
