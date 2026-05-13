# skills

A collection of [Claude Code](https://docs.claude.com/en/docs/claude-code) skills.

## Available skills

| Skill | Description |
|---|---|
| [creating-pull-request](./creating-pull-request) | Automated PR creation following a structured template, with interactive prompts for checklist, Jira link, impact analysis, and reviewer notes. Supports an autonomous mode that infers all answers from git context. |

## Installation

Each skill lives in its own directory. To install one, copy or symlink its folder into `~/.claude/skills/`:

```bash
git clone https://github.com/matheuscoimbra/skills.git
ln -s "$(pwd)/skills/creating-pull-request" ~/.claude/skills/creating-pull-request
```

Claude Code auto-discovers skills under `~/.claude/skills/`. Restart your session and the skill becomes available.

## License

MIT
