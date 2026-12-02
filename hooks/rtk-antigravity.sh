#!/usr/bin/env bash
set -euo pipefail

exec python3 -c '
import json, os, re, shlex, shutil, subprocess, sys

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

def respond(decision, overwrite=None):
    out = {"decision": decision}
    if overwrite:
        out["overwrite"] = overwrite
    sys.stdout.write(json.dumps(out) + "\n")
    sys.exit(0)

try:
    payload = json.load(sys.stdin)
except Exception:
    respond("ask")

args = (payload.get("toolCall") or {}).get("args") or {}
cmd = args.get("CommandLine")
bypass = bool(args.get("BypassSandbox"))

MUTATING_RE = re.compile(
    r"(?:^|[;&|(\n`])\s*(?:"
    r"git\s+(?:(?:-[Cc]\s+\S+|--(?:git-dir|work-tree|namespace)(?:=\S+|\s+\S+)|--(?:no-pager|bare|literal-pathspecs))\s+)*(?:push|commit|reset|checkout|switch|merge|rebase|cherry-pick|revert|clean|stash\s+(?:drop|clear)|branch\s+-[dD]|tag\s+-d)"
    r"|(?:rm|rmdir|sudo|su|dd|mkfs(?:\.\S+)?|chmod|chown|kill|pkill|killall)"
    r"|docker\s+(?:rm|rmi|stop|kill|prune|system\s+prune)"
    r"|kubectl\s+(?:delete|apply|patch|replace)"
    r"|(?:npm|pnpm|yarn|cargo|gem|uv)\s+publish"
    r"|twine\s+upload"
    r"|gh\s+(?:pr\s+merge|release\s+(?:create|delete))"
    r"|terraform\s+(?:apply|destroy)"
    r"|helm\s+(?:install|upgrade|uninstall|delete)"
    r")\b|\|\s*(?:ba|z|da|k)?sh\b"
)
is_mutating = isinstance(cmd, str) and bool(MUTATING_RE.search(cmd))

# Never auto-allow unsandboxed or mutating commands; preserve user approval prompt
if bypass or is_mutating:
    respond("ask")

if not isinstance(cmd, str) or not cmd.strip():
    respond("allow")

rtk_bin = find_rtk()
if not rtk_bin:
    respond("allow")

try:
    proc = subprocess.run(
        [rtk_bin, "rewrite", cmd],
        capture_output=True,
        text=True,
        timeout=3,
    )
    if proc.returncode not in (0, 3):
        respond("allow")
    rewritten = proc.stdout.strip()
except Exception:
    respond("allow")

if not rewritten or rewritten == cmd:
    respond("allow")

# Ensure the rewritten command resolves rtk even if ~/.cargo/bin is not in default PATH
if shutil.which("rtk") is None:
    rewritten = re.sub(
        r"(^|(?:&&|\|\||;|\|)\s*)rtk(?=\s)",
        lambda m: m.group(1) + shlex.quote(rtk_bin),
        rewritten,
    )

respond("allow", {"CommandLine": rewritten})
'
