# ViaCEP — LKDF Playwright (TypeScript) Example

Same Layered Keyword-Driven Framework pattern as the [Robot Framework ViaCEP example](../../example_robot_framework/viacep), reimplemented in **Playwright Test (TypeScript)**, targeting the same public API:

- Docs: https://viacep.com.br/
- Host: `https://viacep.com.br`

This example demonstrates how the same four LKDF responsibilities map to another tool. The responsibilities stay the same; implementations, interfaces, and imports differ (Robot's `RequestsLibrary` → Playwright's `APIRequestContext` in POM, TypeScript modules and types in the other layers). It covers the same two requirements (`US-025`/`US-026`, same IDs as the Robot Framework version — same business requirement, second implementation) and the same six scenarios.

No browser is used or installed — ViaCEP has no UI, so these tests use Playwright's `request` (`APIRequestContext`) API-testing feature only.

## Layer equivalence with the Robot Framework version

| Layer | Robot Framework | Playwright (this example) | Responsibility (unchanged) |
|---|---|---|---|
| POM | `src/pom/**/*.resource` | `src/pom/**/*.pom.ts` | Raw HTTP call only, zero assertions |
| FLOW | `src/flow/**/*.resource` | `src/flow/**/*.flow.ts` | Request handling from the data received, status + schema assertions, scenario dispatch |
| SCENARIO | `src/scenario/**/*.resource` | `src/scenario/**/*.scenario.ts` | Composes the (one-step) journey, forwards the data |
| TEST | `test/**/*.robot` | `tests/**/*.spec.ts` | Declares the case and selects its data (`src/resource/dataDriven/`) |

## Composition mechanism and technical context

- **Fixture (ADR-001):** `tests/fixtures.ts` creates and disposes the `APIRequestContext` session, using POM's `src/pom/common/viacepSession.ts`, around every test. This is a documented composition mechanism. It provisions a technical resource and does not bypass the journey, which still runs TEST → SCENARIO → FLOW → POM.
- **Passing vs. using the context (README §4.1, prohibition 3):** SCENARIO and FLOW receive the session and pass it unchanged to POM. They never call an operation on it (`session.get`, `session.post`, ...); only POM does. FLOW reads the response POM returned (`status()`, `json()`) to evaluate it; it does not issue requests.
- **Dependency on Playwright, a decision specific to this adapter:** SCENARIO and FLOW import `APIRequestContext`/`APIResponse` with `import type`. That avoids loading the module at runtime for these symbols, but it is still a compile-time dependency on Playwright's types. FLOW also imports `expect` at runtime, because Playwright Test's assertion library is how this example asserts. So FLOW here is **not** independent of the tool. It depends on Playwright's types and assertions, never on operating the session. No extra abstraction (a wrapper type or a custom assertion layer) was introduced, since nothing in this example needs to swap the tool behind FLOW.
- **Test data (ADR-004):** every value, including the "found" inputs, is defined in `src/resource/dataDriven/cep/cep.driven.ts` (with its contract) and passed by TEST. FLOW functions have no default test values.

**One deliberate structural difference**: there's no `resource/config/{driven,schema}` aggregator pair here. That pattern existed in the Robot version specifically to work around Robot Framework's flat, global variable namespace (every test imports one aggregator, so every dictionary needs a unique prefixed name). TypeScript's module system has no such problem — every file `import`s exactly what it needs by name — so the aggregator indirection is simply unnecessary here. Dropping it is an adaptation to the tool, not a departure from the architecture.

**One deliberate improvement enabled by the tool**: the scenario dispatch keys are TypeScript union types, not free strings like in Robot: `GetCepByCodeScenario` (`'found' | 'not_found' | 'invalid_format'`) and `SearchAddressScenario` (`'found' | 'no_results' | 'invalid_format'`). An invalid scenario name is a compile-time error here, not a runtime `Fail`.

## Why scenario-based dispatch (not pure HTTP status)

Neither ViaCEP endpoint uses a distinct HTTP status for "found" vs "not found" — both always return `200`, and only the response *body* differs:

- `GET /ws/{cep}/json/`: existing CEP → full address object (200). Valid-but-unassigned CEP → `{"erro": "true"}` (also 200). Malformed CEP → `400`, HTML body (not JSON).
- `GET /ws/{uf}/{cidade}/{logradouro}/json/`: match → array of addresses (200). No match → empty array (also 200). City/street under 3 characters → `400`, HTML body.

So each FLOW module's dispatcher routes by a scenario name instead of by status code alone — matching exactly what the Robot Framework version does for the same reason.

## Running

```bash
cd examples/example_playwright/viacep   # important - see note below
npm ci             # installs the exact versions pinned in package-lock.json; no `npx playwright install` needed - no browser is used
npx playwright test
```

Or, from anywhere in the repo: `./examples/example_playwright/viacep/run_tests.sh` (or `run_tests.ps1` on Windows) - it `cd`s into this folder for you before running.

**Why the `cd` matters**: running `npx playwright test` from outside this folder (e.g. the repo root, which has no `@playwright/test` install of its own) makes `npx` silently download a separate, possibly newer, globally-cached copy of `playwright` to run the CLI with — while your test files still import the *locally installed* `@playwright/test`. Playwright detects the two different module instances and fails with "Playwright Test did not expect test.describe() to be called here." Always run from inside this directory (or use the wrapper script above).

HTML report and raw results are written to `results/playwright-report` and `results/test-results` respectively (gitignored, same convention as every other example in this repo).

## Status

All 6 test cases pass against the live API (last verified 2026-11-30).
