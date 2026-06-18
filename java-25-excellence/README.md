# java-25-excellence

A Claude Code skill holding the **non-obvious deltas** of Java 25 (LTS) — the facts commonly stated wrong because of stale, 2023-era advice. Baseline Java fluency is assumed; this skill exists to correct the edges.

---

## What it covers

- **Feature status** on Java 25: what is final vs. preview vs. removed (string templates, structured concurrency, scoped values, stable values, …).
- **Virtual-thread fan-out** against finite downstreams (connection pools, rate-limited APIs) and the "Pending acquire queue" failure mode.
- **Context propagation** migration from `ThreadLocal`/`InheritableThreadLocal` to scoped values.
- **Pinning facts** — what actually pins a carrier thread on Java 25, and why the old `synchronized` warning no longer applies.

---

## Requirements

- [Claude Code](https://docs.claude.com/en/docs/claude-code)

---

## Usage

The skill triggers automatically when you're reasoning about Java 25 feature status, virtual-thread design, or `synchronized`/pinning claims. You can also invoke it explicitly when in doubt about whether a feature is final or preview.

---

## License

MIT
