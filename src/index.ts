import { readFile } from "node:fs/promises"
import { fileURLToPath } from "node:url"
import { Plugin } from "@opencode/plugin"

const STYLE_FILE = fileURLToPath(new URL("../output-styles/substance.md", import.meta.url))
const STYLE_MARKER = "# Substance Style Active"

function stripFrontmatter(raw: string): string {
  const match = raw.match(/^---\r?\n[\s\S]*?\r?\n---\r?\n?/)
  return (match ? raw.slice(match[0].length) : raw).trim()
}

export default Plugin.define({
  id: "substance",
  async setup(ctx) {
    if (ctx.options.enabled === false) return

    let style: string
    try {
      style = stripFrontmatter(await readFile(STYLE_FILE, "utf8"))
    } catch (error) {
      console.warn("substance: could not read the output style", error)
      return
    }

    if (!style) {
      console.warn(`substance: ${STYLE_FILE} has no instructions`)
      return
    }

    await ctx.session.hook("context", (event) => {
      const hasStyle = event.system.some(
        (part) => part.type === "text" && part.text.includes(STYLE_MARKER),
      )
      if (!hasStyle) event.system.push({ type: "text", text: style })
    })
  },
})
