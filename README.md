# skills

A collection of [Claude Code](https://docs.claude.com/en/docs/claude-code) skills.

## Available skills

| Skill | Description |
|---|---|
| [creating-pull-request](./creating-pull-request) | Automated PR creation following a structured template, with interactive prompts for checklist, Jira link, impact analysis, and reviewer notes. Supports an autonomous mode that infers all answers from git context. |

## Installation

### Via plugin marketplace (recommended)

This repository is a Claude Code plugin marketplace. Add it once, then install any skill from it:

```bash
/plugin marketplace add matheuscoimbra/skills
/plugin install creating-pull-request@matheus-skills
```

Run `/plugin marketplace update` to pull new versions later.

### Manual install

Alternatively, symlink a skill directly into `~/.claude/skills/`:

```bash
git clone https://github.com/matheuscoimbra/skills.git
ln -s "$(pwd)/skills/creating-pull-request" ~/.claude/skills/creating-pull-request
```

Claude Code auto-discovers skills under `~/.claude/skills/`. Restart your session and the skill becomes available.

## License

MIT
