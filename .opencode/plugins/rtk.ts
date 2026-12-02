import type { Plugin } from "@opencode-ai/plugin"
import { accessSync, constants } from "node:fs"
import { homedir } from "node:os"
import { join } from "node:path"

// RTK OpenCode plugin — transparently rewrites shell commands through `rtk rewrite`
// for 60-90% terminal output token savings. Gracefully disables itself if `rtk` is absent.

function findRtkBinary(): string | null {
  const candidates = [
    join(homedir(), ".cargo", "bin", "rtk"),
    "/opt/homebrew/bin/rtk",
    "/usr/local/bin/rtk",
  ]
  for (const bin of candidates) {
    try {
      accessSync(bin, constants.X_OK)
      return bin
    } catch {
      // continue
    }
  }
  return null
}

export const RtkOpenCodePlugin: Plugin = async ({ $ }) => {
  let rtkBin = "rtk"
  let onPath = true

  try {
    await $`which rtk`.quiet()
  } catch {
    onPath = false
    const fallback = findRtkBinary()
    if (!fallback) {
      return {}
    }
    rtkBin = fallback
  }

  return {
    "tool.execute.before": async (input, output) => {
      const tool = String(input?.tool ?? "").toLowerCase()
      if (tool !== "bash" && tool !== "shell") return
      const args = output?.args
      if (!args || typeof args !== "object") return

      const command = (args as Record<string, unknown>).command
      if (typeof command !== "string" || !command) return

      try {
        const result = await $`${rtkBin} rewrite ${command}`.quiet().nothrow()
        if (result.exitCode !== 0 && result.exitCode !== 3) return
        let rewritten = String(result.stdout).trim()
        if (rewritten && rewritten !== command) {
          if (!onPath) {
            const quotedBin = /[\s"'\\]/.test(rtkBin) ? `'${rtkBin.replace(/'/g, `'\\''`)}'` : rtkBin
            rewritten = rewritten.replace(/(^|(?:&&|\|\||;|\|)\s*)rtk(?=\s)/g, `$1${quotedBin}`)
          }
          ;(args as Record<string, unknown>).command = rewritten
        }
      } catch {
        // rtk rewrite failed — pass through unchanged
      }
    },
  }
}
