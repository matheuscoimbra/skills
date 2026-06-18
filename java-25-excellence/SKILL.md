---
name: java-25-excellence
description: Use when unsure whether a Java 25 feature is final, preview, or removed (string templates, structured concurrency, scoped values, stable values), when designing virtual-thread fan-out against finite downstreams (connection pools, rate-limited APIs, "Pending acquire queue" errors), when migrating ThreadLocal/InheritableThreadLocal context propagation, or when evaluating virtual-thread pinning claims about synchronized.
license: MIT
---

# Java 25 — Non-Obvious Deltas

Baseline Java fluency is assumed. This skill holds only facts commonly stated wrong because of stale (2023-era) advice.

## Feature status on Java 25 (LTS)

| Feature | Status | Note |
|---|---|---|
| Scoped Values (JEP 506) | Final | Replaces (Inheritable)ThreadLocal for context propagation. Auto-inherited only by `StructuredTaskScope` forks — NOT across `executor.submit()`: capture the value, rebind with `ScopedValue.where(...)` inside the task |
| Structured Concurrency (JEP 505) | Preview (5th) | `--enable-preview` pins the classfile to JDK 25. API changed in 25: `StructuredTaskScope.open(Joiner...)`; the 21–24 `ShutdownOnFailure` API is gone |
| String Templates (`STR."..."`) | REMOVED | Previewed in 21/22, withdrawn in JDK 23, never returned. Use `"...".formatted()` / text blocks |
| Flexible constructor bodies (513), module import declarations (511), compact source files (512), KDF API (510) | Final | |
| Compact Object Headers (JEP 519) | Final, opt-in | `-XX:+UseCompactObjectHeaders` — footprint win, no code change |
| Stable Values (502), primitive types in patterns (507) | Preview | |
| `synchronized` + virtual threads | Fixed in JDK 24 (JEP 491) | `synchronized` no longer pins carriers — don't rewrite to ReentrantLock "because pinning". Remaining pinning: native (JNI/FFM) frames, class initializers. `-Djdk.tracePinnedThreads` was removed; use JFR `jdk.VirtualThreadPinned` |

## Virtual-thread fan-out has NO cap

`newVirtualThreadPerTaskExecutor()` spawns one VT per submit, unbounded. For large batches against a finite downstream (HTTP connection pool, rate-limited upstream, DB pool), bound the resource — not the threads — or the pool fails with e.g. reactor-netty `Pending acquire queue has reached its maximum size`:

```java
Semaphore gate = new Semaphore(props.concurrency());
var futures = items.stream()
    .map(i -> CompletableFuture.supplyAsync(() -> {
        gate.acquireUninterruptibly();
        try { return fetchOne(i); } finally { gate.release(); }
    }, virtualThreadExecutor))
    .toList();
```

- A `*-concurrency` config property bounds nothing by itself — before adding one, grep for its getter to confirm a real `Semaphore` consumer exists.
- Cap ≤ the client's `ConnectionProvider.maxConnections`; validate empirically with a representative batch.
- Small fan-outs (a handful of parallel calls) need no gate — don't add one.
