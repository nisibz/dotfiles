import { mkdirSync, writeFileSync } from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const EXTENSIONS = {
  "image/png": ".png",
  "image/jpeg": ".jpg",
  "image/webp": ".webp",
  "image/gif": ".gif",
  "image/svg+xml": ".svg",
};

function extensionFor(mime) {
  return EXTENSIONS[mime] || ".img";
}

function saveDataUrl(url, sessionID, mime) {
  const [head, rest] = url.split(",");
  if (!rest) return "";
  const match = /^data:([^;]+)/.exec(head || "");
  const realMime = (match && match[1]) || mime || "";
  const dir = "/tmp/opencode/image-hook";
  mkdirSync(dir, { recursive: true });
  const file = path.join(
    dir,
    `${sessionID}-${Date.now()}-${Math.random().toString(36).slice(2, 8)}${extensionFor(realMime)}`,
  );
  writeFileSync(file, Buffer.from(rest, "base64"));
  return file;
}

function resolvePart(part, directory) {
  const url = part.url;
  if (typeof url === "string" && url.startsWith("data:")) {
    return { kind: "data", value: url };
  }
  if (typeof url === "string" && url.startsWith("file:")) {
    try {
      return { kind: "path", value: fileURLToPath(new URL(url)) };
    } catch {
      return "";
    }
  }
  const sourcePath = part.source?.path || part.file?.path || part.path;
  if (sourcePath) {
    const abs = path.isAbsolute(sourcePath)
      ? sourcePath
      : path.resolve(directory || "", sourcePath);
    return { kind: "path", value: abs };
  }
  return "";
}

export default {
  id: "image-hook",
  server: async ({ directory }) => {
    return {
      "experimental.chat.system.transform": async (input, output) => {
        output.system.push(
          "## Image Reading\n" +
            "- You cannot view images directly.\n" +
            '- When a user message contains a marker like `[Image saved to: <path>]`, call the "observer" subagent with the task tool and tell it to read the image file at that exact path and describe it.\n' +
            "- Use the observer's description to answer the user; do not try to read the image file yourself.",
        );
      },

      "chat.message": async (input, output) => {
        try {
          if (!Array.isArray(output.parts)) return;

          const replaced = output.parts.map((part) => {
            if (!part || part.type !== "file") return part;
            const mime = part.mime || part.file?.mime || part.image?.mime || "";
            if (!mime.startsWith("image/")) return part;
            const resolved = resolvePart(part, directory);
            if (!resolved) return part;
            const file =
              resolved.kind === "data"
                ? saveDataUrl(resolved.value, input.sessionID, mime)
                : resolved.value;
            if (!file) return part;
            return { ...part, type: "text", text: `[Image saved to: ${file}]` };
          });

          if (replaced.some((part, i) => part !== output.parts[i])) {
            output.parts.splice(0, output.parts.length, ...replaced);
          }
        } catch {
          // never break the user's message
        }
      },
    };
  },
};

