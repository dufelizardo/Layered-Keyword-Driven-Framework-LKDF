# 08 — References

An index of internal and external references. The foundational principles are described in the README; accepted ADRs record specific architectural decisions; AGENTS.md is the operational entry point; the `doc/` pages explain repository application; and examples demonstrate particular implementations. See [`doc/01_overview.md`](01_overview.md).

## Internal — architecture & governance

- [`README.md`](../README.md) — foundational principles: the four layers and their core responsibilities.
- [`README-pt.md`](../README-pt.md) — Portuguese translation of the above.
- [`WHITEPAPER.md`](../WHITEPAPER.md) — the deep rationale behind the architecture.
- [`WHITEPAPER-pt.md`](../WHITEPAPER-pt.md) — Portuguese translation of the above.
- [`doc/adr/`](adr/) — accepted architectural decisions and their rationale; decision status does not by itself prove implementation.
- [`AGENTS.md`](../AGENTS.md) — operational entry point and operating rules for AI coding agents in this repository.
- [`agent/ARCHITECTURE.md`](../agent/ARCHITECTURE.md) — guidance for applying the architecture in implementations.
- [`agent/IMPLEMENTATION.md`](../agent/IMPLEMENTATION.md) — an implementation workflow that must be adapted to the target project.
- [`doc/07_governance.md`](07_governance.md) — contribution and behavioral rules for this repository.

## Internal — this repository's own documentation

- [`doc/01_overview.md`](01_overview.md) — repo-specific orientation: how this repository is organized and the authority chain between its documents.
- [`doc/02_layers.md`](02_layers.md) — how the four layers realize in this repo's actual code.
- [`doc/03_constraints.md`](03_constraints.md) — the Four Absolute Structural Prohibitions as applied and reviewed in this repo's examples, plus two additional constraints discovered in practice (keyword-name collisions, scoping negative cases).
- [`doc/04_runtime_model.md`](04_runtime_model.md) — how a request/response moves through the four layers at runtime.
- [`doc/05_patterns.md`](05_patterns.md) — consolidated implementation patterns used across examples.
- [`doc/06_exemples.md`](06_exemples.md) — the catalog of the public examples: what each one covers, its suite IDs, and how to run it.
- [`doc/07_governance.md`](07_governance.md) — contribution and AI-agent behavioral rules for this repo.

## External — target APIs used by the public examples

- **Swagger Petstore v2** — [`https://petstore.swagger.io/#/`](https://petstore.swagger.io/#/), spec at [`https://petstore.swagger.io/v2/swagger.json`](https://petstore.swagger.io/v2/swagger.json). External demonstration target of `petstore_api_v_2`, not a runtime dependency of LKDF itself.
- **Swagger Petstore OpenAPI 3.1 reference** — [`https://petstore31.swagger.io/#/`](https://petstore31.swagger.io/#/), spec at [`https://petstore31.swagger.io/api/v31/openapi.json`](https://petstore31.swagger.io/api/v31/openapi.json). External demonstration target of `petstore_api_v_3_1`, not a runtime dependency of LKDF itself.
- **ViaCEP** — [`https://viacep.com.br/`](https://viacep.com.br/). No published OpenAPI spec; the example's own README notes its schemas were derived from ViaCEP's documentation and confirmed live via `curl`. External demonstration target of both `viacep` examples (Robot Framework and Playwright), not a runtime dependency of LKDF itself.

## External — tooling

- [Robot Framework](https://robotframework.org/) — the keyword-driven test automation framework used by the Robot Framework examples.
- RequestsLibrary — the Robot Framework HTTP library used in the `POM` layer of the Robot Framework API examples.
- Browser library — the Robot Framework UI library, based on Playwright, used in the `POM` layer of `adopet_ui`.
- [Playwright](https://playwright.dev/) — the browser/API automation framework used by the Playwright/TypeScript example.
