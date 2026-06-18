# method-decomposition

A Claude Code skill for deciding **whether and how to decompose a method or function** in Java, Kotlin, or TypeScript. Methods exist to be *read*, not to be short — this skill is the full reference for sizing and shaping them, with sources to cite when justifying a decision.

---

## What it covers

- **Concrete limits** (defaults, not laws): method length, cognitive/cyclomatic complexity, nesting depth, parameter count — each tied to its source (SonarQube S138/S3776/S1541/S107, Checkstyle, McCabe, Linux kernel style).
- **When to extract** a method, and — just as important — **when NOT to** (the "tiny methods" antipattern, shallow modules).
- **Stack-specific boundaries** that change semantics: `@Transactional` self-invocation, WebFlux reactive chains, `@Service` methods, repository methods, SQS consumers.
- **Worked examples** of over-decomposed vs. right-sized code.
- A **research-first trigger** checklist for when to look up docs before writing.

---

## Requirements

- [Claude Code](https://docs.claude.com/en/docs/claude-code)
- *Optional* (Java only): [PMD](https://pmd.github.io/) 7.x on `PATH` for the measurement step (`scripts/measure-complexity.sh`). Without PMD the skill still works — it estimates by reading. The ruleset ships in [`assets/pmd-ruleset.xml`](assets/pmd-ruleset.xml).

---

## Usage

The skill triggers when a method's shape or size is the question. Ask, for example:

- *"should I extract this?"*
- *"is this method too long / over-engineered?"*
- *"how do I decompose this service / WebFlux pipeline / SQS consumer?"*

It does **not** trigger for merely implementing a known business rule, fixing a bug, renames, or trivial CRUD/DTO edits.

---

## License

MIT
