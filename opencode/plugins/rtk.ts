import type { Plugin } from "@opencode-ai/plugin"

// RTK OpenCode plugin — rewrites commands to use rtk for token savings.
// Requires: rtk >= 0.23.0 in PATH.
//
// This is a thin delegating plugin: all rewrite logic lives in `rtk rewrite`,
// which is the single source of truth (src/discover/registry.rs).
// To add or change rewrite rules, edit the Rust registry — not this file.

export const RtkOpenCodePlugin: Plugin = async ({ $ }) => {
  try {
    const versionCheck = await $`rtk --version`.quiet().nothrow()
    if (versionCheck.exitCode !== 0) {
      console.warn("[rtk] rtk binary not found in PATH — plugin disabled")
      return {}
    }
  } catch {
    console.warn("[rtk] rtk binary not found in PATH — plugin disabled")
    return {}
  }

  return {
    "tool.execute.before": async (input, output) => {
      const tool = String(input?.tool ?? "").toLowerCase()
      if (tool !== "bash" && tool !== "shell" && tool !== "ctx_shell") return
      // SAFETY: OpenCode tool execute hook passes arbitrary input/output records
      const rawInput = input as { args?: Record<string, unknown> } | undefined
      // SAFETY: output.args is mutable payload for tool parameters
      const rawOutput = output?.args as Record<string, unknown> | undefined
      const args = rawOutput ?? rawInput?.args
      if (!args || typeof args !== "object") return

      const command = args.command
      if (typeof command !== "string" || !command) return
      if (command.startsWith("rtk ") || command === "rtk") return

      try {
        const result = await $`rtk rewrite ${command}`.quiet().nothrow()
        const rawStdout = typeof result.text === "function" ? result.text() : String(result.stdout)
        const rewritten = rawStdout.trim()
        if (rewritten && rewritten !== command) {
          args.command = rewritten
        }
      } catch {
        // rtk rewrite failed — pass through unchanged
      }
    },
  }
}

export default RtkOpenCodePlugin
