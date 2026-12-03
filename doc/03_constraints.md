# 03 — Constraints (as applied in this repository)

This page elaborates [`README.md`](../README.md) §4.1's "Four Absolute Structural Prohibitions" with how they actually show up while building the examples in this repo, plus two constraints discovered in practice that the README doesn't cover. Nothing here overrides the README — it's the same rules, with the receipts. The portable, tool-agnostic version of this content lives in [`agent/ARCHITECTURE.md`](../agent/ARCHITECTURE.md) §2–3; this page is the "here's where we actually hit it" companion.

## The Four Absolute Structural Prohibitions, as observed in this repository

The rules themselves are stated in README §4.1; the items below record how this repository's examples realize them.

1. **Keep source-code dependencies within the approved layer boundaries.** In the Robot examples, resource imports point to the resources needed by the implementation; the observed import graph must be distinguished from the functional execution sequence (`TEST → SCENARIO → FLOW → POM`). The bottom-up implementation order is `POM → FLOW → SCENARIO → TEST`. Do not infer import rules solely from runtime call order; verify the actual imports and document any permitted composition or fixture mechanism. Within FLOW and POM, modules may depend on common modules of the same layer (`flow/common/`, `pom/common/`). Per ADR-009 (Accepted), one operation's FLOW does not depend on the FLOW of another, distinct operation: composing distinct operations belongs to SCENARIO. No FLOW resource in `petstore_api_v_2` imports the FLOW of another operation any longer: the pet, store and user operations have been migrated. The user migration has been checked offline but not yet against the live server; until it has, `README.md` §1.0.1 keeps the record of the dependency it removed (`doc/05_patterns.md`, "Seed-data pattern").

2. **SCENARIO does not bypass FLOW to invoke POM directly.** SCENARIO composes the journey and forwards required data to FLOW. The example's one-line forwarding keywords are a concise implementation pattern, not a universal requirement that SCENARIO contain exactly one statement. E.g. `exemples/exemple_robot_framework/viacep/src/scenario/cep/get_cep_by_code/get_cep_by_code_scenario.resource`'s `CEP - GET BY CODE - GET` keyword does nothing but call `Cep - Get By Code - By Scenario` from the FLOW layer.

3. **FLOW delegates technical interaction to POM.** In the current Robot examples, HTTP calls are encapsulated in POM resources. This is an implementation observation, not a restriction to RequestsLibrary: POM is responsible for technical interaction with the SUT, whether the implementation uses UI, API, database, or another supported mechanism. README §4.1 draws the line between *passing* a technical context and *using* it: the Playwright example's FLOW receives an `APIRequestContext` and passes it unchanged to POM (documented in that example's README), but never calls an operation on it.

4. **TEST does not contain functional decision logic or acceptance assertions.** TEST declares the case, selects/provides data, and invokes SCENARIO. Parameterization and data selection are allowed; the prohibition is against implementing business decisions, control-flow orchestration, or functional validations in TEST. Runner-level technical checks may exist when clearly distinguished from functional assertions.

## Enforcement reality check

`README.md` §4.2 shows a Python `import-linter` (`.importlinter`) config as an illustration of one way to enforce this statically. **No example in this repository runs Python, and there is no `.importlinter` file anywhere in this repo.** In every Robot Framework and Playwright/TypeScript example here, the four prohibitions are verified by review against this page and `agent/ARCHITECTURE.md`. The folder layout and the `Resource`/`import` graph make the wrong dependency awkward to write, but they do not block it automatically, and there is no CI static-analysis gate. If this repo ever adds one (an ESLint boundary rule for the Playwright examples, for instance), record it here — until then, don't assume it exists.

## Constraint 5 (implementation constraint): avoid keyword-name collisions

Discovered the hard way while extending this methodology to a new, non-public example, and generalized here because it will recur in any Robot Framework example: **Robot Framework resolves keyword names ignoring case and whitespace.** A POM keyword `GET Proxy Votings` and a SCENARIO keyword `Get Proxy Votings` normalize to the same name — the moment both resources are in scope (which they always are, since SCENARIO transitively imports POM through FLOW), Robot fails every test that calls it with *"Multiple keywords with name '...' found."*

Every public example in this repo already follows the fix — SCENARIO keyword names use a deliberately different phrasing from the POM keyword they front, never a re-cased copy:

| Example | POM keyword | SCENARIO keyword |
| --- | --- | --- |
| `petstore_api_v_2` | `GET Get Pet By Id` | `PET - GET BY ID - GET` |
| `viacep` | `GET Get Cep By Code` | `CEP - GET BY CODE - GET` |

See `agent/ARCHITECTURE.md` §3 for the tool-agnostic version of this rule (it generalizes to "never let two layers' public names collide under your tool's own name-resolution rules," which matters even for tools that *are* case-sensitive, since whitespace/underscore normalization can still bite).

## Constraint 6 (test-design constraint): scope negative cases to what's verifiable

These are complementary implementation constraints, not additional members of the four core structural prohibitions. Constraint 6 is a test-design guideline, reviewed against this page: a status code or outcome only becomes a test case in this repo when there's a real, data-triggerable, meaningfully differentiable input for it. An agent adding a new operation should record *why* a given status code was or wasn't implemented (in the example's README or `KNOWN_ISSUES.md`) rather than guessing a case just to round out a set of status codes; the current examples do not yet record that rationale consistently.

## Constraint 7 (implementation constraint): keep variables of composed resources distinct

Constraint 5 covers keyword names; this one covers variables, which Robot Framework resolves differently. A variable declared in the `*** Variables ***` section of a resource enters the scope of every suite that imports that resource, directly or through other resources. When two imported resources declare the same name, only one value is in effect for the whole suite: Robot Framework keeps the value imported first and does not report the conflict.

Observed on 2026-12-02 in `petstore_api_v_2`: every POM declared `${ENDPOINT}`. The `find_by_tags` SCENARIO imports the `add_pet` FLOW (whose POM declares `${ENDPOINT}` as `/pet`) before the `find_by_tags` FLOW (`/pet/findByTags`), so the find request was sent to `/pet` and the server answered `405`. Composing distinct operations in SCENARIO (ADR-009) is what places two POMs in the same suite.

- Resources that can be imported together by the same SCENARIO must not declare, in their `*** Variables ***` sections, variables with the same name when those variables represent distinct configuration or can take different values.
- POM-specific variables use names identifiable by operation, following the convention `${<OPERATION>_ENDPOINT}` (the operation folder name in upper case, e.g. `${GET_PET_BY_ID_ENDPOINT}`).
- Configuration shared by design has a single declaration in `pom/common/` (e.g. `${BASE_URL}`).
- Existing duplicated names with identical values may remain temporarily for compatibility (in `petstore_api_v_2`, `${CONTENT_TYPE}`, declared as `application/json` in seven POMs). New POMs must use operation-specific names for operation-specific configuration. Duplicated values must not diverge silently; if they need to represent different configuration, they get specific names.

This constraint is verified by review, like the others on this page; no tool in this repository checks it.
