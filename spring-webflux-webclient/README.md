# spring-webflux-webclient

A Claude Code skill with expert guidance for **Spring WebFlux and WebClient** development — reactive, non-blocking applications built on Project Reactor. Covers Spring Boot 3.5.x, Spring Framework 6.2.x, and Reactor 2025.0.

---

## What it covers

- **WebClient** configuration, connection pooling, and timeouts.
- **`Mono`/`Flux`** operations and reactive composition.
- **Error handling** with retry and circuit-breaker patterns (retry transient errors only — 5xx/timeouts, never 4xx).
- Critical rules of reactive code (never `.block()` outside tests, reuse client instances, return `Mono`/`Flux` from services).

Detailed material lives under [`references/`](references/): reactor fundamentals, WebClient basics and requests, error handling, and best practices.

---

## Requirements

- [Claude Code](https://docs.claude.com/en/docs/claude-code)

---

## Usage

The skill triggers when you work with reactive HTTP clients, non-blocking APIs, WebClient configuration, `Mono`/`Flux` operations, or reactive error handling. Ask, for example:

- *"configure a WebClient with retry and a circuit breaker"*
- *"how do I handle 401 vs 5xx differently in this reactive chain?"*

---

## License

MIT
