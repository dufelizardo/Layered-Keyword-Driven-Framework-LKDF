# LKDF Architecture — Operational Contract for AI Agents

> **Portability note:** this file is written to be copied into any project, alongside `IMPLEMENTATION.md`, and still be usable on its own. It does not assume any specific repository's file layout exists. Where it needs a concrete example, it shows one inline rather than pointing at a path that might not exist wherever this file has been copied to.

This file does not define new architecture. It restates the LKDF rules — the foundational principles in this framework's `README.md` and the accepted Architecture Decision Records (ADRs) of the LKDF reference repository (`doc/adr/`) — in terms concrete enough for an AI agent to apply without inventing an implementation. This file does not override any accepted ADR: neither those of the LKDF reference repository nor the accepted ADRs of the project you are working in. If anything here appears to conflict with an applicable accepted ADR, the ADR prevails; identify the specific decision involved and flag the conflict to the user instead of silently picking an interpretation. If two accepted ADRs appear to conflict with each other, do not assume that the most recent one prevails; flag the conflict and ask for an analysis.

## 1. The four layers

LKDF organizes any automated check into four layers, with a **downward dependency direction between layers**: `TEST → SCENARIO → FLOW → POM` is the functional execution order, and you implement bottom-up (`POM → FLOW → SCENARIO → TEST`). No layer may import, call, or know about a layer above it. Bypassing an intermediate layer (e.g. TEST calling FLOW directly, or SCENARIO calling POM directly) is not a style violation — it is an architectural failure. Composition mechanisms such as runner fixtures or a Robot `Suite Setup` may provision technical resources (a browser or HTTP session) when they are documented and do not bypass the functional responsibilities of the layers (ADR-001).

| Layer | Single responsibility | You add code here when... | Never put this here |
| --- | --- | --- | --- |
| **TEST** | Declare cases and select/provide their data. | ...appending a data variation, a new profile, or an environment key. | Functional decision logic, acceptance/business assertions, technical selectors. |
| **SCENARIO** | Compose the macro-level functional journey and forward the data it receives. | ...the macro user/business workflow itself changes. | Hardcoded business data, business decisions, assertions of its own, exception handling that changes the functional outcome or bypasses FLOW, direct POM calls. (Normal error propagation and runner-level technical handling such as setup/teardown are fine.) |
| **FLOW** | Orchestrate the operation with the data it receives, make functional decisions, own functional assertions. | ...business logic, calculations, or functional criteria evolve. | UI selectors, raw URLs, operations on a driver/HTTP client/DB connection, test data chosen on its own. |
| **POM** | Abstract and isolate technical infrastructure. For UI, it owns and alone consumes LOCATORS (ADR-008). | ...a UI layout, element id or locator, endpoint, protocol, or the technical side of an API contract (request construction, transport) changes. A response/data schema change also reaches the schema resources and the FLOW keywords that validate them. | Cross-cutting business rules, functional assertions, domain validation, logical routing/branching on business meaning. |

Mental model: **TEST = Variance. SCENARIO = Structure. FLOW = Logic. POM = Technical Execution.**

**Who owns the data (ADR-004):** TEST selects and provides the data → SCENARIO receives and forwards it while composing the journey → FLOW prepares and orchestrates the execution using the data it received → POM performs the technical interaction. FLOW never picks business values or test data on its own: no default argument values that stand in for test data, no literal ids/payloads/inputs inside a FLOW keyword. FLOW keeps the functional *criteria* (the expected status code, the schema, the expected outcome rule). When the expected outcome varies per data variant (e.g. "button X leads to path Y"), it travels with the dataset from TEST.

### 1.1 What each layer looks like, concretely (API testing, Robot Framework)

Robot Framework is the reference realization used throughout this document because it is this methodology's primary implementation today. The mapping to any other tool is mechanical — see §6.

**Physical layout.** Each operation gets its own directory, replicated in parallel across all four layers, named after the operation (snake_case), nested under a resource-group directory named after the API tag/resource it belongs to:

```
src/pom/<resource-group>/<operation>/<operation>_pom.resource
src/flow/<resource-group>/<operation>/<operation>_flow.resource
src/scenario/<resource-group>/<operation>/<operation>_scenario.resource
test/<resource-group>/<operation>/<suite-id>.robot
```

e.g. `src/pom/pet/get_pet_by_id/get_pet_by_id_pom.resource`, mirrored as `src/flow/pet/get_pet_by_id/get_pet_by_id_flow.resource`, `src/scenario/pet/get_pet_by_id/get_pet_by_id_scenario.resource`, `test/pet/get_pet_by_id/<suite-id>.robot`. Each example also has one `src/pom/common/` and one `src/flow/common/` (§5), imported by the operations that need them.

A module-based tool (TypeScript, Python, ...) doesn't need the directory nesting — one flatly-named file per operation per layer is enough, since the module system already prevents naming collisions across operations (e.g. `src/pom/cep/getCepByCode.pom.ts`, `src/flow/cep/getCepByCode.flow.ts`). Use whichever your tool actually needs to stay collision-free; the point is one-operation-in-one-place, replicated identically across all four layers, not the directory depth itself.

**Formatting.** Every Robot Framework file in this methodology uses a long horizontal rule of the box-drawing character `═` (U+2550) — a `#`, a space, then 118 repetitions of `═` — as a visual separator: once after each `*** Settings ***`/`*** Variables ***`/`*** Comments ***`/`*** Keywords ***` section header, and once after every individual keyword's body, before the next keyword starts. This is a style convention, not an architectural rule — a file that skips it is still architecturally correct — but every example in this methodology applies it consistently, so replicate it, as shown in the four layer examples below.

**POM** — one `.resource` file per operation. Every keyword is a raw technical call and returns the raw response. No assertion keyword (`Should Be Equal`, `Should Contain`, ...) ever appears here.

```robotframework
*** Keywords ***
GET Get Widget By Id
    [Arguments]    ${widget_id}
    Get My Api Session
    ${response}=    GET On Session    my_api_session    ${BASE_URL}/widgets/${widget_id}    expected_status=ANY
    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
```

**FLOW** — one keyword *per scenario* (not per operation), each building the request from the data it received and asserting the result. Plus exactly one dispatcher keyword per operation that routes to the right scenario keyword.

```robotframework
*** Keywords ***
GET Get Widget By Id - Success
    [Arguments]    ${widget_id}
    ${response}=    GET Get Widget By Id    ${widget_id}
    Should Be Equal As Integers    ${response.status_code}    200
    Validate Object Schema    ${response.json()}    ${WIDGET_SCHEMA}
    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

GET Get Widget By Id - Not Found
    [Arguments]    ${widget_id}
    ${response}=    GET Get Widget By Id    ${widget_id}
    Should Be Equal As Integers    ${response.status_code}    404
    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

GET Get Widget By Id By Scenario
    [Arguments]    ${scenario}    ${widget_id}
    IF    '${scenario}' == 'success'
        ${response}=    GET Get Widget By Id - Success    ${widget_id}
    ELSE IF    '${scenario}' == 'not_found'
        ${response}=    GET Get Widget By Id - Not Found    ${widget_id}
    ELSE
        Fail    Unknown scenario: ${scenario}
    END
    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
```

**SCENARIO** — composes the functional journey and forwards the data it receives to FLOW. For a single API operation, the journey is one step, so the API examples keep it as one forwarding call to the FLOW dispatcher. That is a concise implementation pattern, not a requirement: a multi-step journey (see the UI shape in §1.2) is a declarative sequence of FLOW keywords, and SCENARIO may invoke FLOW validation keywords at the appropriate point of the journey (ADR-003). Per ADR-009 (Accepted): when a journey composes distinct operations — e.g. create a resource, then read it by the id the creation returned — SCENARIO composes them, calling each operation's FLOW and forwarding the data the next step needs; one operation's FLOW does not depend directly on the FLOW of another, distinct operation, while common FLOWs stay reusable. This defines the target architecture; existing code may not follow it yet. Either way: no business decision, no POM call, no assertion implemented in SCENARIO, no hardcoded business data.

```robotframework
*** Keywords ***
WIDGETS - GET BY ID
    [Arguments]    ${scenario}    ${widget_id}
    ${response}=    GET Get Widget By Id By Scenario    scenario=${scenario}    widget_id=${widget_id}
    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

WIDGETS - GET BY ID - REMOVED WIDGET
    [Arguments]    ${scenario}    ${seed_payload}
    ${widget_id}=    POST Create Widget - Create For Precondition    ${seed_payload}
    GET Get Widget By Id - Confirm Ownership    ${widget_id}    ${seed_payload}
    DELETE Delete Widget - Success    ${widget_id}
    ${response}=    GET Get Widget By Id By Scenario    scenario=${scenario}    widget_id=${widget_id}
    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
```

The second keyword is the not-found journey: it creates a widget, confirms through a FLOW validation keyword that the record still carries the marker the case sent, deletes it, and reads the id it removed itself, so the case never depends on an id presumed to be free (`agent/IMPLEMENTATION.md` Step 5; the FLOW keyword is VARIANT R's `- Confirm Ownership` in `agent/templates/api/flow.resource.template`).

**TEST** — one suite per operation, one test case per scenario; it declares the case and selects/provides its data (literal values or named variables from the project's data-driven resource), with no functional decision logic and no acceptance assertions. The suite carries a `Metadata` block identifying it, and each test case is named `CT-00N - <suite-id>: Validate <Operation> - <scenario>` with a `[Tags]` line (operation, resource, scenario). **This naming is functional, not cosmetic: it is what makes a test case traceable back to the specific user story/requirement it verifies.** `US-0NN` is the requirement id, `CT-00N` is which case within it — anyone reading a failing test name, a report, or a requirements tracker should be able to walk from one to the other without opening the file. Never invent an ad hoc test name that drops this pairing:

```robotframework
*** Settings ***
Resource    ../../../src/scenario/widgets/get_widget_by_id/get_widget_by_id_scenario.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
Metadata    Test Suite - US-0NN
Metadata    Test Suite Description        This test suite validates the GET widget by id endpoint.
Metadata    Test Suite Owner              <owner name>
Metadata    Test Suite Version            1.0
Metadata    Test Suite Tags               GET    GetWidgetById    US-0NN
Metadata    Test Suite Created On         <YYYY-MM-DD>
Metadata    Test Suite Last Modified      XXXX-XX-XX
Metadata    Project                       <project name>
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Test Cases ***
CT-001 - US-0NN: Validate GET Get Widget By Id - Success
    [Documentation]    Test case to validate the GET widget by id endpoint with a valid id.
    [Tags]    GET    GetWidgetById    Success
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    WIDGETS - GET BY ID    scenario=success    widget_id=42
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

CT-002 - US-0NN: Validate GET Get Widget By Id - Not Found
    [Documentation]    Test case to validate the GET widget by id endpoint with the id of a widget the journey
    ...    created and then deleted.
    [Tags]    GET    GetWidgetById    NotFound
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    WIDGETS - GET BY ID - REMOVED WIDGET    scenario=not_found    seed_payload=${get_widget_by_id_removed_payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
```

`Test Suite Last Modified` is conventionally left as the literal placeholder `XXXX-XX-XX` — every example in this methodology does this; it is not a mistake to fix.

### 1.2 The same pattern for a UI story (not just API)

**A story dictates content, never structure.** A "Login" story gets exactly the same physical layout, formatting, `Metadata`/`CT`/`US` naming, and four-layer split as an API operation does — the only thing that changes is what POM actually touches (browser elements instead of an HTTP session) and what FLOW actually asserts (page state instead of a response body). Do not let the target type (UI, API, DB, CLI, ...) change the shape of the solution — only its content. Here is the UI shape made explicit rather than left to inference from the README's abstract table. The snippets use SeleniumLibrary keywords and locator syntax; with the Browser library only the keyword names and locator prefix change, not the layer responsibilities (see the mapping in `agent/templates/ui/pom.resource.template`):

```robotframework
# src/pom/login/perform_login/perform_login_pom.resource — element interaction and observed state only, zero assertions
*** Keywords ***
Fill Username Field
    [Arguments]    ${username}
    Input Text    css:input[name="username"]    ${username}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Fill Password Field
    [Arguments]    ${password}
    Input Text    css:input[name="password"]    ${password}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Click Login Button
    Click Element    id:btn-login
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Get Current Page Url
    [Documentation]    Technical state only: returns the URL; FLOW decides what it means.
    ${url}=    Get Location
    RETURN    ${url}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Get Login Error Message
    [Documentation]    Waits for the error element (technical synchronization) and returns its text.
    Wait Until Element Is Visible    css:.error-message    timeout=10s
    ${text}=    Get Text    css:.error-message
    RETURN    ${text}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
```

```robotframework
# src/flow/login/perform_login/perform_login_flow.resource — the business rule + assertion, same responsibility as an API FLOW.
# Every input and expected value arrives in ${login_case} from TEST; FLOW only orchestrates POM keywords and asserts.
*** Keywords ***
Perform Login - Success
    [Arguments]    ${login_case}
    Fill Username Field    ${login_case}[username]
    Fill Password Field    ${login_case}[password]
    Click Login Button
    ${url}=    Get Current Page Url
    Should Be Equal    ${url}    ${login_case}[expected_url]
    RETURN    ${url}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Perform Login - Invalid Credentials
    [Arguments]    ${login_case}
    Fill Username Field    ${login_case}[username]
    Fill Password Field    ${login_case}[password]
    Click Login Button
    ${message}=    Get Login Error Message
    Should Contain    ${message}    ${login_case}[expected_error]
    RETURN    ${message}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Perform Login By Scenario
    [Arguments]    ${scenario}    ${login_case}
    IF    '${scenario}' == 'success'
        Perform Login - Success    ${login_case}
    ELSE IF    '${scenario}' == 'invalid_credentials'
        Perform Login - Invalid Credentials    ${login_case}
    ELSE
        Fail    Unknown scenario: ${scenario}
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
```

```robotframework
# src/scenario/login/perform_login/perform_login_scenario.resource — composes the journey (here one step) and forwards the data
*** Keywords ***
LOGIN - PERFORM LOGIN
    [Arguments]    ${scenario}    ${login_case}
    Perform Login By Scenario    scenario=${scenario}    login_case=${login_case}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
```

```robotframework
# src/resource/data_driven/login/login_driven.resource — the datasets TEST selects. Synthetic values only (ADR-004).
*** Comments ***
    Dataset contract — login cases: username (str, required), password (str, required), and either
    expected_url (str, success cases) or expected_error (str, a fragment of the on-page error message).
    The expected values vary per scenario, so TEST provides them in the dataset; FLOW still performs the
    validations (Should Be Equal / Should Contain) against them and owns how the outcome is checked.
*** Variables ***
&{login_valid_user}             username=user.enterprise@example.com    password=<synthetic-password>    expected_url=https://app.example.com/dashboard
&{login_invalid_credentials}    username=user.enterprise@example.com    password=wrong-password    expected_error=Invalid credentials
```

The TEST layer is identical in shape to §1.1's: a `Metadata` block, `CT-00N - US-0NN: Validate ...` test case names, `[Tags]`, data only — `CT-001 - US-0NN: Validate Perform Login - Success` calling `LOGIN - PERFORM LOGIN    scenario=success    login_case=${login_valid_user}`, and so on. If a browser session is opened and closed around the suite with `Suite Setup`/`Suite Teardown` calling the `pom/common` session keywords, that is a composition mechanism (the Robot equivalent of a runner fixture): allowed when documented, because it provisions a technical resource without bypassing the functional journey (ADR-001). Nothing about the TEST or SCENARIO layer's *shape* changed from the API example — only POM's technical vocabulary (element locators instead of HTTP calls) and FLOW's assertion target (page state instead of a response object) did. That is the entire point: replicate the pattern for whatever the story asks for, not just for API stories.

## 2. The Four Absolute Structural Prohibitions

These are not guidelines — `README.md` §4.1 calls them absolute. Treat a violation of any of them as a blocking review finding: the change is not done until it is fixed. This is a review rule, not an automated build gate, unless the project you are in has configured one:

1. **No layer may import or reference a layer above it, or bypass an intermediate one.** Dependencies between layers point downward, one layer at a time (`TEST → SCENARIO → FLOW → POM`). Within FLOW and POM, modules may depend on common modules of the same layer. One operation's FLOW must not depend on the FLOW of another, distinct operation; composing distinct operations is SCENARIO's job (ADR-009). A documented composition mechanism (fixture, `Suite Setup`) may provision a technical resource; it must not bypass the functional journey.
2. **SCENARIO may never invoke POM directly.** Every technical call goes through FLOW.
3. **FLOW may never operate a driver, `Browser` library, HTTP client/`APIRequestContext`, or raw network/DB connection directly.** That is POM's exclusive territory; FLOW only calls POM keywords/functions. The line is between *passing* and *using* a technical context:
   - **Allowed:** FLOW receives a technical context (e.g. a Playwright `APIRequestContext`, a page handle) and passes it unchanged to POM, when the adapter's implementation needs it — documented in the example/project where it happens. This does not make FLOW tool-independent: in a typed language FLOW still references the tool's types, which is a compile-time dependency. The rule limits *operations*, not type references.
   - **Forbidden:** FLOW calls an operation on it — navigating, clicking, reading the URL, sending a request, running a query — or calls a driver library keyword (e.g. SeleniumLibrary `Get Location` / `Click Element`, Browser library `Get Url` / `Click`, RequestsLibrary `GET On Session`). If FLOW needs technical state, POM exposes it as a keyword/function that returns it.
4. **TEST may never contain functional decision logic or acceptance assertions.** A TEST file declares cases and selects/provides their data.
   - **Allowed:** parameterization and iteration over data — a data-driven template, a parameterized test, or a loop over a dataset — as long as each iteration only selects data and delegates to SCENARIO. Runner-level technical checks are allowed when clearly identified as such (ADR-003).
   - **Forbidden:** a business decision, a branch that orchestrates the journey, or a functional/acceptance assertion in a test file. That logic belongs in FLOW, invoked through SCENARIO.

`README.md` illustrates enforcement with a Python `import-linter` config as one possible mechanism. Do not assume that tool exists in the project you're working in — check first. In the LKDF reference repository's examples (Robot Framework and Playwright), the rules are **reviewed against this table rather than statically linted**. The folder structure helps organize the implementation but does not technically prevent prohibited dependencies. If the project you're in does have a static enforcement tool (an import linter, an ESLint boundary rule, etc.), respect it — but don't assume you need to install one to comply with LKDF.

## 3. Naming rule: layers must never collide by name

Every tool resolves function/keyword names by *some* normalization rule, and it's rarely exactly "case-sensitive, whitespace-sensitive exact match." If a POM keyword and the SCENARIO keyword that (indirectly) fronts it end up normalizing to the same name, the tool will refuse to resolve one of them — this is not hypothetical.

**Concrete case:** Robot Framework resolves keyword names ignoring case and whitespace. A POM keyword `GET Get Widget By Id` and a SCENARIO keyword `Get Get Widget By Id` collide — Robot reports *"Multiple keywords with name '...' found"* the moment both resources are in scope, and every test using it fails.

**Rule:** give the SCENARIO-layer keyword/function a *distinctly different phrasing* from the POM-layer keyword it eventually reaches — never just a re-cased or re-spaced copy. The worked example above (`WIDGETS - GET BY ID` for SCENARIO vs. `GET Get Widget By Id` for POM) follows this. Before naming a new SCENARIO keyword, check it against every POM keyword name it will share a resource-import graph with.

**The same applies to variables, with a quieter failure.** In Robot Framework, a variable declared in a resource's `*** Variables ***` section enters the scope of every suite that imports the resource. When two imported resources declare the same name, the value imported first stays in effect for the whole suite and nothing is reported. A SCENARIO that composes two operations imports both of their POMs, so a generic `${ENDPOINT}` declared by each POM sends one operation's request to the other operation's path. **Rule:** name POM-specific variables after the operation (`${<OPERATION>_ENDPOINT}`, e.g. `${GET_WIDGET_BY_ID_ENDPOINT}`), and declare configuration shared by design once, in the common session resource (e.g. `${BASE_URL}`). Existing duplicated names with identical values may remain temporarily for compatibility; new POMs use operation-specific names for operation-specific configuration, and duplicated values must never diverge silently.

## 4. Robot Framework syntax gotchas (learned from real bugs, not theoretical)

These are language-level footguns, not architectural rules — but they've caused real, repo-wide bugs in this methodology's own examples, so treat them as required knowledge before writing Robot Framework code.

**`$var` vs. `${var}` inside `IF`/`Evaluate`.** `${var}` inside a quoted string forces Robot to stringify the value before comparing/evaluating — which breaks the moment the value is a dict, list, or other non-string object, because Python then sees malformed syntax. `$var` (no braces, no quotes) passes the actual object through instead.

```robotframework
# Wrong — crashes the moment ${custom_fields} is a dict or list, not a string:
IF    '${custom_fields}' == '${EMPTY}'
    ...

# Correct — compares the real object, works for any type:
IF    $custom_fields == ''
    ...
```

The same distinction applies inside `Evaluate` expressions and inside a schema dict passed to a validator keyword — use `$var`, not `${var}`, whenever the value being compared or evaluated might not be a plain string.

**`${{ <python expression> }}` for literal data structures in `*** Variables ***`.** To define a schema (or any dict/list constant) as a Variables-section value, wrap a real Python literal in double curly braces:

```robotframework
*** Variables ***
${WIDGET_SCHEMA}    ${{ {'required': ['id', 'name'], 'types': {'id': int, 'name': str}, 'enums': {}} }}
```

This evaluates the Python expression once at load time and binds it to the variable as a real object (a `dict`, here) — not as a string that needs parsing later.

## 5. Supporting patterns (apply when the shape of the problem calls for them — not everywhere)

- **Common session/auth resource.** A `pom/common/<api>_common.resource` (or equivalent module) per API/system under test, holding session bootstrap and, if needed, an auth-header builder — an observed pattern, not a requirement to have exactly one such file. Never hardcode a credential or token in versioned code; read it from the target project's approved secrets/configuration mechanism. An environment variable is one option (the templates show it), not a universal requirement.
- **Schema validation.** A generic "validate object/array against schema" FLOW helper that checks required fields, types, and enum membership. The examples validate at the top level only; that depth is a choice made for those examples, not an LKDF rule — validate nested structures when the functional criteria and data contracts require it.
- **Choose a dispatch key that distinguishes the outcomes.** The FLOW dispatcher routes on a key that uniquely identifies the expected outcome: the HTTP status code (or UI/DB equivalent) when it does, a business-meaningful scenario *name* when two distinct outcomes share one status/return code (e.g. a "not found" response that still returns HTTP 200 with an empty payload). The real status is still asserted inside each per-scenario FLOW keyword either way; only the routing key changes.
- **Seed data instead of hardcoded ids.** When a read/delete-by-id case needs a guaranteed-valid id and there's no safe way to hardcode one (a shared server whose data can change), create the resource first from a seed payload TEST provides — the seed payload is test data like any other input (ADR-004). Where that creation is orchestrated is decided by ADR-009 (Accepted): SCENARIO composes the journey — it calls the create-operation's FLOW, which validates the creation and returns the id, and forwards that id to the read/delete FLOW; one operation's FLOW does not depend directly on the FLOW of another, distinct operation. The API templates in `agent/templates/api/` follow this decision.
- **Scope negative cases to what's actually verifiable.** Only implement a status/outcome as a test case when there's a genuine, data-triggerable, meaningfully differentiable input for it. Don't add a case just to hit a round number — if a spec documents two codes (say 400 and 422) with no way to tell them apart without observing real behavior, implement the one you can actually justify and say why the other was skipped.
- **Suite-ID convention.** If the project numbers suites with a global, monotonically increasing sequence (as the LKDF reference repository does with `US-0NN`), continue it rather than restarting per example/module, and reuse an ID only when porting the identical requirement to a second tool (see `agent/IMPLEMENTATION.md` Step 1). The ID scheme itself is a project convention, not an LKDF rule.

## 6. Adapting to a tool other than Robot Framework

The four layers and every rule above are tool-agnostic by design — this methodology has already been ported once, from Robot Framework to Playwright/TypeScript, with zero change to the responsibilities in §1's table. What changes per tool:

- **POM syntax** — the only layer whose *content* is inherently tool-specific (HTTP client calls, Selenium/Playwright locators, SQL driver calls, ...).
- **"Import" mechanism** — Robot Framework's `Resource` statement, an ES `import`, a Python `import`, whatever the language uses; the dependency rule (§2, rule 1) applies regardless of syntax.
- **Namespace workarounds are not portable rules.** Some tools need extra scaffolding purely because of a language limitation — for example, Robot Framework has a single flat global variable namespace, so a real Robot implementation may introduce one aggregator resource per concern (schemas, data-driven values), imported by the files that need it (FLOW for schemas, TEST for data-driven values), just to avoid naming collisions across unrelated resources. A module-based language (TypeScript, Python, ...) doesn't have that problem — each file imports exactly the symbols it needs by name — so don't carry that aggregator pattern into a tool that doesn't need it. When you inherit a pattern from an existing example, ask whether it's solving a *general* LKDF problem or a *specific tool's* limitation before reusing it.
- **Type systems, when available, are a genuine upgrade, not a deviation.** A statically-typed language can make a FLOW dispatcher's `scenario` parameter a union type instead of a free-form string, catching an invalid scenario name at compile time instead of at runtime. That's consistent with LKDF, not a violation of it — the responsibility (dispatch) hasn't moved layers.
