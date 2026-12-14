# Substance

<p align="center">
  <strong>Short. Precise. Complete.</strong><br>
  One output style for Claude Code and OpenCode, installed as a plugin.
</p>

Substance is an output style. It keeps the answer
short by removing filler, narration, and stacked clauses, while keeping every
condition, number, warning, and step that carries meaning.

It grew out of my daily used product manager workspace, rewritten to follow
the same structure and authoring rules as the
[awesome-claude-output-styles](https://github.com/smixs/awesome-claude-output-styles)
collection: an identity line, a `Style Active` marker, checkable rules, one
positive example per pattern, guardrails, failure modes, and a verify clause.

## What it does

- Bullets for conditions, options, steps, and lists.
- One clause per bullet, with nested sub-bullets when a bullet still stacks
  conditions or exceptions.
- Mermaid diagrams for flows, state machines, and multi-step sequences.
- Result first, no filler, no restating, no narration.
- Full detail on request: "explain it properly" suspends the brevity budget.
- Exact code, commands, paths, identifiers, numbers, warnings, and
  order-critical steps, always.

## Before / after

Default voice:

> The repo's DDIA rules say to map each anomaly to the invariant it can break
> and not accept weaker isolation without a deliberate design that preserves
> the invariant another way. Write skew is the canonical case where "we chose
> snapshot isolation" is not a design — the design is naming the predicate,
> then either materializing it, making it a single-row constraint, or paying
> for serializable isolation and retries.

Substance:

> isolation choice is a design, not a label:
> - Map each anomaly to the invariant it can break
> - Weaker isolation needs a deliberate design that preserves the invariant another way
> - Write skew: "we chose snapshot isolation" is not a design
>   - Name the predicate
>   - Then materialize it, make it a single-row constraint, or pay for serializable isolation and retries

## Claude Code

Choose the plugin or the installer. Both install the same style; the plugin is
the cleaner path when you already use marketplaces.

### Plugin

```bash
claude plugin marketplace add craft4joy/output-style-substance
claude plugin install substance@output-style-substance
```

The style sets `force-for-plugin: true`, so it applies automatically while the
plugin is enabled. Start a new session, or run `/clear`, after installing.

From a local checkout, add the folder instead of the GitHub repository:

```bash
claude plugin marketplace add /path/to/output-style-substance
```

### Installer

```bash
curl -fsSL https://raw.githubusercontent.com/craft4joy/output-style-substance/main/install.sh | bash
```

This installs `~/.claude/output-styles/substance.md` and writes
`"outputStyle": "Substance"` to `~/.claude/settings.json`.

Add per-turn reinforcement for long sessions:

```bash
curl -fsSL https://raw.githubusercontent.com/craft4joy/output-style-substance/main/install.sh | bash -s -- --enforce
```

The hook stays silent unless `Substance` is the active style. Remove it by
deleting the `hooks.UserPromptSubmit` entry from `~/.claude/settings.json`.

From a local checkout:

```bash
./install.sh
./install.sh --enforce
```

Switch styles later with `/config` -> **Output style**, or turn Substance off
by selecting `Default`. A style takes effect in a new session or after
`/clear`.

## OpenCode

OpenCode has no native output-style slot, so this is a plugin: it appends the
same style to the system instructions on every model request.

Add the plugin to `~/.config/opencode/opencode.jsonc`:

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "plugins": ["github:craft4joy/output-style-substance"]
}
```

Or install it with the CLI:

```bash
opencode plugin add github:craft4joy/output-style-substance
```

The plugin injects the style into the system instructions immediately before
each model request, so it stays applied through long sessions and tool-driven
continuations. It needs no agent or command configuration.

Disable it without uninstalling:

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "plugins": [
    {
      "package": "github:craft4joy/output-style-substance",
      "options": { "enabled": false }
    }
  ]
}
```

From a local checkout, install its dependencies once, then point OpenCode at
the folder:

```bash
cd /path/to/output-style-substance && npm install
```

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "plugins": ["/absolute/path/to/output-style-substance"]
}
```

## Other agents

The style body is plain markdown. Only the YAML frontmatter is Claude Code's.
`--body` prints the body without it:

```bash
curl -fsSL https://raw.githubusercontent.com/craft4joy/output-style-substance/main/install.sh | bash -s -- --body
```

The body is system-prompt text. Keep it clean; fence it where the host file needs markers.

### Codex

Global instructions: `~/.codex/AGENTS.md`. Fence the block so it can be replaced cleanly:

```bash
mkdir -p ~/.codex
{ printf '\n<!-- substance:start -->\n'
  curl -fsSL https://raw.githubusercontent.com/craft4joy/output-style-substance/main/install.sh | bash -s -- --body
  printf '<!-- substance:end -->\n'; } >> ~/.codex/AGENTS.md
```

Before re-installing, remove the old block:

```bash
sed -i.bak '/<!-- substance:start -->/,/<!-- substance:end -->/d' ~/.codex/AGENTS.md
```

### Cursor

Project rules: `.cursor/rules/*.mdc`. `alwaysApply: true` makes it permanent:

```bash
mkdir -p .cursor/rules
{ printf -- '---\ndescription: Substance output style\nalwaysApply: true\n---\n\n'
  curl -fsSL https://raw.githubusercontent.com/craft4joy/output-style-substance/main/install.sh | bash -s -- --body
} > .cursor/rules/substance.mdc
```

### Windsurf

Project rules: `.windsurf/rules/`:

```bash
mkdir -p .windsurf/rules
curl -fsSL https://raw.githubusercontent.com/craft4joy/output-style-substance/main/install.sh \
  | bash -s -- --body > .windsurf/rules/substance.md
```

### AGENTS.md / GEMINI.md

For agents that read `AGENTS.md` or `GEMINI.md` (project root or `~`), use the same fenced-append pattern as Codex.

### Notes

- These are instruction files, not native output styles. No per-turn enforcement (Claude Code has `--enforce`; the OpenCode plugin re-injects on every request).
- Style body is ~700 input tokens; output savings start at the first reply.
- `--body` stripping uses `awk` and needs a POSIX shell (WSL/Git Bash on Windows).

## Layout

```text
output-styles/substance.md       the style, one copy for every integration
install.sh                       Claude Code installer and body printer
hooks/substance-reminder.sh      optional Claude Code per-turn reminder
.claude-plugin/plugin.json       Claude Code plugin manifest
.claude-plugin/marketplace.json  Claude Code marketplace for this one plugin
src/index.ts                     OpenCode plugin: injects the style per request
package.json                     OpenCode plugin package
```

`output-styles/substance.md` is the only copy of the style instructions. The
Claude Code installer, the Claude Code plugin, and the OpenCode plugin all read
that same file.

## Development

```bash
npm install
npm run typecheck
```

## License

[MIT](LICENSE).
