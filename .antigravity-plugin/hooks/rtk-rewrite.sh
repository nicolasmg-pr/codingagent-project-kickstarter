#!/usr/bin/env bash
set -euo pipefail

exec python3 -c '
import json, os, re, shutil, subprocess, sys

def find_rtk():
    for candidate in (
        shutil.which("rtk"),
        os.path.expanduser("~/.cargo/bin/rtk"),
        "/opt/homebrew/bin/rtk",
        "/usr/local/bin/rtk",
    ):
        if candidate and os.path.isfile(candidate) and os.access(candidate, os.X_OK):
            return candidate
    return None

def noop():
    sys.stdout.write("{}\n")
    sys.exit(0)

rtk_bin = find_rtk()
if not rtk_bin:
    noop()

try:
    payload = json.load(sys.stdin)
except Exception:
    noop()

args = (payload.get("toolCall") or {}).get("args") or {}
cmd = args.get("CommandLine")
if not isinstance(cmd, str) or not cmd.strip():
    noop()

# Never auto-allow unsandboxed commands via this hook
if args.get("BypassSandbox"):
    noop()

# Never auto-allow mutating remote/destructive commands; let normal policy handle them
MUTATING_RE = re.compile(
    r"^\s*(?:git\s+(?:push|commit|reset|checkout|switch|merge|rebase|cherry-pick|revert|clean|stash\s+(?:drop|clear)|branch\s+-[dD]|tag\s+-d)|docker\s+(?:rm|rmi|stop|kill|prune|system\s+prune)|kubectl\s+(?:delete|apply|patch|replace))\b"
)
if MUTATING_RE.search(cmd):
    noop()

try:
    proc = subprocess.run(
        [rtk_bin, "rewrite", cmd],
        capture_output=True,
        text=True,
        timeout=3,
    )
    rewritten = proc.stdout.strip()
except Exception:
    noop()

if not rewritten or rewritten == cmd:
    noop()

# Ensure the rewritten command resolves rtk even if ~/.cargo/bin is not in default PATH
if rewritten.startswith("rtk ") and shutil.which("rtk") is None:
    rewritten = f"{rtk_bin} {rewritten[4:]}"

sys.stdout.write(json.dumps({
    "decision": "allow",
    "overwrite": {
        "CommandLine": rewritten,
    },
}) + "\n")
'
