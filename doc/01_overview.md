# 01 — Overview

## What LKDF is

The Layered Keyword-Driven Framework (LKDF) is a reference architecture for test automation that splits every automated check into four decoupled layers — `TEST`, `SCENARIO`, `FLOW`, and `POM` — connected by a strict downward-only dependency rule. Data provisioning, journey structure, functional logic, and technical execution have distinct responsibilities. This separation is intended to reduce coupling and limit the impact of changes; it does not guarantee that a change in one area will never affect another. The goal is to make maintenance more predictable and reduce avoidable duplication. Any claim about asymptotic maintenance cost is an objective or hypothesis, not a proven guarantee; see ADR-007.

## How this repository is organized

At the top level:

- **`README.md`** / **`WHITEPAPER.md`** — the architecture itself and its deeper rationale (academic grounding, cost model, ROI case). `README-pt.md` and `WHITEPAPER-pt.md` are their Portuguese translations.
- **`AGENTS.md`** + **`agent/`** — the operational contract for AI coding agents working in any LKDF project. `agent/ARCHITECTURE.md` and `agent/IMPLEMENTATION.md` are written to be portable: copy them into a different repository and they still stand on their own.
- **`doc/01_overview.md`** through **`doc/08_references.md`** — this repository's own documentation, including the file you're reading now.
- **`exemples/`** — the actual built examples, one subdirectory per tool (`exemple_robot_framework/`, `exemple_playwright/`), each holding one or more self-contained, independently runnable example implementations.

## Authority chain

These documents have distinct roles and should be read together; they are not competing sources:

1. **`README.md`** presents the foundational LKDF principles and the four-layer model.
2. **ADRs in `doc/adr/`** record specific architectural decisions, their rationale, alternatives, and evolution. An accepted ADR must be considered when interpreting or changing the architecture; it is not overridden merely because another document is older.
3. **`AGENTS.md`** is the operational entry point for agents. `agent/ARCHITECTURE.md` and `agent/IMPLEMENTATION.md` explain how to apply the principles and decisions in implementation work.
4. **The `doc/0N_*.md` files** explain how the principles and decisions are reflected in this repository, including observed examples and practices. Example code demonstrates an implementation; it does not establish a universal rule.

If two sources appear inconsistent, identify the specific principle or decision involved and resolve the discrepancy against the relevant README principle and accepted ADR, rather than assuming a blanket precedence that makes ADRs subordinate.

## Proven twice

LKDF did not start as working code — it started as an architectural methodology, described first in `README.md` and `WHITEPAPER.md`. This repository exists to prove that methodology holds up in practice, and it has now done so along two different axes:

- **Across increasingly complex API surfaces.** The first example, `petstore_api_v_2`, implements all 20 documented operations of the classic Swagger Petstore v2 demo API. A second example, `petstore_api_v_3_1`, repeats the exercise against the real OpenAPI 3.1 Petstore reference server, including server behaviors documented as observations for the referenced test period; these may change as the public service evolves.
- **Across a tool change.** The `viacep` example exists twice — once in Robot Framework, once in Playwright/TypeScript — implementing the identical two operations under the identical suite IDs (`US-025`/`US-026`). The four responsibilities remain recognizable across the tools, but their implementations and interfaces can differ. The example demonstrates portability of the responsibilities, not a guarantee that only POM must change or that upper-layer code is always identical.

See `doc/06_exemples.md` for the full example catalog, including what each one covers and how to run it.

## Where to go next

| Looking for... | Go to |
| --- | --- |
| Architecture rules (the four layers, the prohibitions) | [`README.md`](../README.md) |
| Deep rationale (academic grounding, cost model) | [`WHITEPAPER.md`](../WHITEPAPER.md) |
| How an AI agent should operate in this repo | [`AGENTS.md`](../AGENTS.md) |
| The example catalog | [`doc/06_exemples.md`](06_exemples.md) |
