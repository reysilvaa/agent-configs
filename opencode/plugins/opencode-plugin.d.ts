declare var process: {
  env: Record<string, string | undefined>
  [key: string]: unknown
}

declare module "@opencode-ai/plugin" {
  export interface ShellResult {
    exitCode: number
    stdout: Uint8Array | Buffer | string
    stderr: Uint8Array | Buffer | string
    text(): string
    quiet(): ShellResult
    nothrow(): ShellResult
  }

  export interface PluginContext {
    $: {
      (strings: TemplateStringsArray, ...values: unknown[]): ShellResult & Promise<ShellResult>
      [key: string]: unknown
    }
    directory?: string
    [key: string]: unknown
  }

  export interface ToolExecuteBeforeInput {
    tool: string
    sessionID?: string
    callID?: string
    args?: Record<string, unknown>
  }

  export interface ToolExecuteBeforeOutput {
    args?: Record<string, unknown>
  }

  export interface PluginHooks {
    "tool.execute.before"?: (
      input: ToolExecuteBeforeInput,
      output: ToolExecuteBeforeOutput
    ) => Promise<void> | void
    [key: string]: unknown
  }

  export type Plugin = (ctx: PluginContext) => Promise<PluginHooks> | PluginHooks

  export function tool<T = any>(def: T): any
  export namespace tool {
    export const schema: any
  }
}

declare module "@modelcontextprotocol/sdk/client/index.js" {
  export class Client {
    constructor(clientInfo: unknown, options: unknown)
    connect(transport: unknown): Promise<void>
    close(): Promise<void>
    callTool(request: { name: string; arguments?: Record<string, unknown> }): Promise<{
      content: Array<{ type: string; text?: string; [key: string]: unknown }>
    }>
    listTools(): Promise<{ tools: Array<{ name: string; description?: string; inputSchema: any }> }>
  }
}

declare module "@modelcontextprotocol/sdk/client/stdio.js" {
  export class StdioClientTransport {
    constructor(options: { command: string; args: string[]; stderr?: string })
  }
}

