# skills

A collection of [Claude Code](https://docs.claude.com/en/docs/claude-code) skills.

## Available skills

| Skill | Description |
|---|---|
| [creating-pull-request](./creating-pull-request) | Automated PR creation following a structured template, with interactive prompts for checklist, Jira link, impact analysis, and reviewer notes. Supports an autonomous mode that infers all answers from git context. |
| [didactic-infographic](./didactic-infographic) | Build dense, didactic, multi-panel technical infographics in a dark engineering-blueprint style, rendered to a high-resolution landscape PNG via headless Chrome. |
| [java-25-excellence](./java-25-excellence) | Non-obvious Java 25 deltas — feature status (final/preview/removed), virtual-thread fan-out against finite downstreams, ThreadLocal-to-ScopedValue migration, and `synchronized` pinning facts. |
| [method-decomposition](./method-decomposition) | Decide whether and how to decompose a method in Java, Kotlin, or TypeScript — thresholds, when *not* to extract, and stack-specific boundaries (Transactional/WebFlux/SQS), with sources to cite. |
| [spring-webflux-webclient](./spring-webflux-webclient) | Expert guidance for Spring WebFlux and WebClient — reactive HTTP clients, Mono/Flux, timeouts, and retry/circuit-breaker error handling (Spring Boot 3.5.x / Reactor 2025.0). |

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
