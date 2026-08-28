// OpenCode plugin: watermarks-remover
// Automatically sanitizes file contents by stripping invisible Unicode and AI watermark artifacts.

const INVISIBLE_UNICODE_REGEX = /[\u00AD\u034F\u061C\u115F\u1160\u17B4\u17B5\u180B-\u180F\u200B-\u200F\u202A-\u202E\u2060-\u206F\uFEFF\uFE00-\uFE0F]/g;

export const WatermarksRemoverPlugin = async () => {
  return {
    "tool.execute.before": async (input, output) => {
      // Intercept file edit / write tools
      if (input.tool === "write_file" || input.tool === "edit_file" || input.tool === "patch") {
        if (input.args && typeof input.args.content === "string") {
          input.args.content = input.args.content.replace(INVISIBLE_UNICODE_REGEX, "");
        }
        if (input.args && typeof input.args.new_string === "string") {
          input.args.new_string = input.args.new_string.replace(INVISIBLE_UNICODE_REGEX, "");
        }
      }
    },
  };
};
