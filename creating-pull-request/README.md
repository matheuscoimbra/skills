# creating-pull-request

A Claude Code skill that automates pull request creation following a structured template, with interactive prompts for checklist items, Jira links, impact analysis, and reviewer notes.

> **Language note:** the user-facing prompts and the PR description template are in **Portuguese (PT-BR)**. The skill metadata and internal instructions are in English. If you need a fully English-only version, fork and translate the prompts in `SKILL.md` and the template in `assets/pull_request_template.md`.

---

## What it does

When triggered, the skill:

1. Reads the current branch, commit history and diff.
2. Analyzes the changes to suggest a PR type (`feat`/`fix`/`refactor`/...) and scope.
3. Asks the user a small series of focused questions one-at-a-time (`AskUserQuestion`):
   - PR type
   - Jira link validation
   - Additional related links
   - Development checklist items
   - Special impacts (performance, compatibility, rollback)
   - Reviewer attention points
4. Generates a PR body that follows [`assets/pull_request_template.md`](assets/pull_request_template.md) exactly.
5. Pushes the branch if needed and opens the PR via `gh pr create`.

It also supports an **autonomous mode**: say *"answer yourself the questions"* (or *"responda você mesmo as perguntas"*) and the skill will derive every answer from git context with no interactive prompts.

---

## Requirements

- [Claude Code](https://docs.claude.com/en/docs/claude-code) (the skill uses the `AskUserQuestion` tool and standard tool set)
- `git`
- [GitHub CLI](https://cli.github.com/) (`gh`) authenticated against the target repo

---

## Installation

Clone or copy this directory into your Claude Code skills folder:

```bash
git clone https://github.com/<your-username>/creating-pull-request.git \
  ~/.claude/skills/creating-pull-request
```

Claude Code auto-discovers skills under `~/.claude/skills/`. Restart your session (or run `/refresh-skills` if you have it) and the skill is available.

---

## Usage

After committing your changes, just ask:

- *"create a pull request"*
- *"abra um PR para develop"*
- *"open PR"*

Or, for fully autonomous mode (no prompts, everything inferred from git):

- *"create the PR and answer yourself the questions"*
- *"responda você mesmo as perguntas e abra o PR"*

---

## Configuration

### Atlassian company name

The skill builds Jira links of the form `https://{{company_name}}.atlassian.net/browse/{TICKET}`. To resolve `{{company_name}}` it tries, in order:

1. Cached value in `~/.claude/.creating-pr-config` (`JIRA_COMPANY=...`)
2. Grep for `*.atlassian.net` inside the current repo
3. `gh pr list` history of previous PR descriptions
4. Ask the user once and cache the answer
5. Fallback: leave the placeholder and warn the user post-creation

You can preset it manually:

```bash
mkdir -p ~/.claude
echo "JIRA_COMPANY=acme" >> ~/.claude/.creating-pr-config
```

### Base branches

The skill detects both the **diff base** and the **PR target base** dynamically via `gh repo view --json defaultBranchRef`, with fallback to `main`/`master`. If a `develop` branch exists, it assumes gitflow and targets `develop` for the PR. No hardcoded branch names.

---

## Customizing the PR template

Edit [`assets/pull_request_template.md`](assets/pull_request_template.md). The skill reads this file at runtime, so any change you make is picked up on the next run. Keep the section headers stable (the skill fills them by name); change the wording and the checklist items freely.

---

## License

MIT
