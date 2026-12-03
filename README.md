# Layered Keyword-Driven Framework (LKDF)

[![Architecture Style: Layered](https://img.shields.io/badge/Architecture-Layered-blue.svg)](doc/adr/ADR-002-dependency-direction-and-abstractions.md)
[![Domain](https://img.shields.io/badge/Domain-Test%20Automation%20Architecture-purple.svg)]()
[![Framework](https://img.shields.io/badge/Framework-LKDF-black.svg)]()
[![Tests](https://img.shields.io/badge/Test%20Model-Data%20Driven%20%2F%20Keyword%20Driven-blueviolet.svg)]()
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

---

## Repository Activity

[![Visitors](https://visitor-badge.laobi.icu/badge?page_id=LKDF.framework)]()
[![GitHub stars](https://img.shields.io/github/stars/dufelizardo/Layered-Keyword-Driven-Framework-LKDF?style=social)](https://github.com/dufelizardo/Layered-Keyword-Driven-Framework-LKDF)
[![GitHub forks](https://img.shields.io/github/forks/dufelizardo/Layered-Keyword-Driven-Framework-LKDF?style=social)](https://github.com/dufelizardo/Layered-Keyword-Driven-Framework-LKDF)
[![GitHub watchers](https://img.shields.io/github/watchers/dufelizardo/Layered-Keyword-Driven-Framework-LKDF?style=social)](https://github.com/dufelizardo/Layered-Keyword-Driven-Framework-LKDF)

The **Layered Keyword-Driven Framework (LKDF)** is a reference architecture for test automation, designed to address the maintenance problems and uncontrolled code growth common in large test suites.

LKDF combines established testing patterns (**Page Object Model**, **Keyword-Driven**, and **Data-Driven Testing**) with layered-architecture principles of separation of concerns. It organizes every automated check into four layers with distinct responsibilities and a downward dependency direction between layers. The architecture is designed to reduce coupling, limit the impact of changes, and make maintenance more predictable. It does not by itself guarantee the absence of flaky tests or a specific maintenance-cost curve; see [ADR-007](doc/adr/ADR-007-claims-and-measurement.md).

LKDF is a layered architecture with a downward dependency direction. It is inspired by Clean Architecture's separation of concerns, but it does not claim full conformance with the Clean Architecture Dependency Rule or Dependency Inversion; see [ADR-002](doc/adr/ADR-002-dependency-direction-and-abstractions.md).

---

## 1.0 Architectural Overview

Unlike tightly coupled approaches where test data, business logic, and UI selectors share the same file, LKDF organizes the automation system into four layers: `TEST`, `SCENARIO`, `FLOW`, and `POM`.

Three related but distinct concepts govern how the layers relate ([ADR-001](doc/adr/ADR-001-layer-boundaries.md)):

* **Functional execution order:** `TEST → SCENARIO → FLOW → POM`. This is the runtime control flow of a test.
* **Implementation order:** `POM → FLOW → SCENARIO → TEST`. Each layer is built on top of the one below it.
* **Source-code dependencies (imports):** a layer may depend on the immediately lower layer and, where defined by the architecture, on common modules of its own layer or on supporting resources within its assigned responsibilities (§2.0). It must not skip layers or depend on a higher layer. One operation's `FLOW` must not depend on the `FLOW` of another, distinct operation ([ADR-009](doc/adr/ADR-009-cross-operation-composition-in-scenario.md)). Runtime call order alone does not define the import rules; the actual imports must be checked in the code.

No layer may bypass an intermediate layer. Composition and infrastructure mechanisms such as runner fixtures or dependency injection may provision technical resources (for example, a browser or HTTP session), provided they are documented and do not bypass the functional responsibilities of the layers.

The diagram below shows the **functional execution order**:

```mermaid
graph TD
    Runner_Engine[Test Runner Engine]

    subgraph Test_Runner_Container [LKDF Layers]

        subgraph L1 [TEST LAYER]
            D_Ingestion["Test Declaration & Data Selection<br>(Datasets, Parameters & Configuration)"]
        end

        subgraph L2 [SCENARIO LAYER]
            S_Grammar["Journey Composition<br>(Declarative Sequence of Keywords)"]
        end

        subgraph L3 [FLOW LAYER]
            B_Logic["Functional Orchestration<br>(Business Decisions & Functional Assertions)"]
        end

        subgraph L4 [POM LAYER]
            UI_Adapter["Page Objects<br>(UI Elements & Locators)"]
            API_Adapter["API Clients<br>(HTTP Payloads & Protocols)"]
        end
    end

    SUT[(System Under Test<br>not an LKDF layer)]

    %% Functional execution order (top-down)
    Runner_Engine -->|Start Test| D_Ingestion
    D_Ingestion -->|Pass Selected Data| S_Grammar
    S_Grammar -->|Invoke Keywords| B_Logic
    B_Logic -->|Delegate Technical Actions| UI_Adapter
    B_Logic -->|Delegate Technical Actions| API_Adapter
    UI_Adapter --> SUT
    API_Adapter --> SUT

    style D_Ingestion fill:#228b22,stroke:#006400,color:#fff
    style S_Grammar fill:#b8860b,stroke:#8b6508,color:#fff
    style B_Logic fill:#cd5c5c,stroke:#8b2500,color:#fff
    style UI_Adapter fill:#4682b4,stroke:#27408b,color:#fff
    style API_Adapter fill:#4682b4,stroke:#27408b,color:#fff

```

The **source-code dependencies** form a separate graph. In it, every arrow means *depends on (imports)*. It is not an execution order: for example, `FLOW → schema resources` means FLOW imports schema definitions, not that a schema runs after FLOW. The diagram shows the dependency relationships permitted by the LKDF architecture. It includes the direct dependency from FLOW to concrete POM resources and modules, as documented in ADR-002, item 4. A dependency that did not conform to these rules, which the implementation had until the user migration, is recorded separately in §1.0.1:

```mermaid
graph TD
    TEST[TEST] -->|imports| SCENARIO[SCENARIO]
    TEST -.->|imports test data| DATA[Data-driven resources]
    SCENARIO -->|imports| FLOW[FLOW]
    FLOW -->|imports| POM[POM]
    FLOW -->|imports| FLOW_COMMON["FLOW common<br>(e.g. schema validation; ADR-009 exception)"]
    FLOW -.->|imports schemas| SCHEMAS[Schema resources]
    POM -->|imports| POM_COMMON["POM common<br>(sessions)"]
    POM -->|imports| LOCATORS["LOCATORS<br>(UI only, subordinate to POM — ADR-008)"]
    FIXTURE["Runner fixture<br>(documented composition mechanism:<br>provisions the session for the test)"] -.->|imports| POM_COMMON
```

### 1.0.1 Historical non-conforming dependency (removed; pending live verification)

The diagram below is **not** a permitted dependency. It records what existed in the code of one example until the user migration, so that it is not mistaken for the architecture:

```mermaid
graph LR
    FLOW_A["FLOW of an operation<br>(e.g. get_user_by_name)"] -.->|imports, not permitted by ADR-009| FLOW_B["FLOW of another operation<br>(e.g. create_user)"]
    linkStyle 0 stroke:#b22222,stroke-width:2px,stroke-dasharray: 5 5
```

Until the user migration, three `FLOW`s in `petstore_api_v_2` (the user operations that need an existing user) imported the `FLOW` of the operation that creates their precondition. ADR-009 (Accepted) does not permit this: when a journey needs distinct operations, `SCENARIO` composes them. The pet, store and user operations have been migrated; the user migration has been checked offline but not yet against the live server (see [`doc/05_patterns.md`](doc/05_patterns.md), "Seed-data pattern"). This subsection should be removed once the implementation has been migrated and verified as compliant with ADR-009.

### 1.1 The Layered Mental Model

* **`TEST` = Variance:** Declares the test case, selects or provides its data (*Data-Driven*), and starts execution through `SCENARIO`. Adding a data variation may require no code change, but it still has a cost: creating, reviewing, validating, and maintaining the data ([ADR-004](doc/adr/ADR-004-test-data-and-parameterization.md)).
* **`SCENARIO` = Structure:** Composes the functional journey as a declarative sequence of keywords. It receives the selected data and forwards it to `FLOW`. When a journey needs distinct operations (for example, creating a resource and then reading it by the id the creation returned), `SCENARIO` composes them and forwards the data each step needs ([ADR-009](doc/adr/ADR-009-cross-operation-composition-in-scenario.md)). It does not hardcode business values, make business decisions, or implement assertions itself.
* **`FLOW` = Logic:** The functional core. It prepares and orchestrates operations with the data it receives, makes the business decisions the case requires, and owns and executes the functional assertions.
* **`POM` = Technical Execution:** Encapsulates the technical interaction with the System Under Test (SUT) over UI, API, database, or other protocols. It may expose observed technical state, but it does not decide whether a behavior meets a requirement. The name *POM* is kept for this layer even though Page Object Model is a UI term. Specializations vary: Page/Component Objects for UI, API clients for APIs, technical access for databases ([ADR-005](doc/adr/ADR-005-technical-adapters-and-pom-scope.md)). In UI implementations, **LOCATORS** is a structure subordinate to POM, not a fifth layer: only POM consumes locator definitions ([ADR-008](doc/adr/ADR-008-locators-as-pom-substructure.md)).

---

## 2.0 Responsibility Assignment Matrix

To maintain design integrity during peer Code Reviews, every code change must match the following matrix constraints exactly:

| Layer | Single Responsibility | Admissible Change Trigger | Architectural Restrictions (Strictly Forbidden) |
| --- | --- | --- | --- |
| **TEST** | Declare and parameterize test cases and their data variants. | Appending data variations, new profiles, or environment keys. | Functional decision logic, acceptance/business assertions, or technical selectors. Runner-level technical checks (e.g. a failed setup) are allowed when clearly identified as such ([ADR-003](doc/adr/ADR-003-assertion-ownership.md)). |
| **SCENARIO** | Compose the macro-level functional journey. | Modifications to the system's macro user experience workflows. | Hardcoded business data, business decisions, assertions implemented in SCENARIO itself, exception handling that changes the functional outcome or bypasses FLOW, or direct calls to POM. SCENARIO may invoke FLOW validation keywords at the appropriate point of the journey. Normal error propagation and runner-level technical handling (e.g. setup/teardown) are not restricted. |
| **FLOW** | Process domain logic and own functional assertions. | Evolving business logic, calculations, or functional criteria. | UI selectors (XPath/CSS), raw URLs, or direct interaction with driver engines or network/database clients. |
| **POM** | Abstract and isolate technical infrastructure. | UI layout refactoring, altered IDs or locators, endpoint or protocol changes, or the technical side of API contract changes (request construction, transport). Schema changes also reach the schema resources and the `FLOW` modules that validate them (see §6.0). | Cross-cutting business rules, functional/acceptance assertions, domain validations, or logical routing based on business meaning. |

Composition of distinct operations belongs to `SCENARIO`: one operation's `FLOW` does not import or call the `FLOW` of another, distinct operation. Common FLOWs that do not belong to a specific operation, such as schema validation, may be reused by any `FLOW` ([ADR-009](doc/adr/ADR-009-cross-operation-composition-in-scenario.md)).

---

## 3.0 Illustrative Implementation Example (Python pseudocode)

> **Illustrative only.** This repository contains no Python implementation. The snippet below shows the shape of the four layers, but it is not an executable example from this repository. For runnable examples (Robot Framework and Playwright/TypeScript), see [`doc/06_exemples.md`](doc/06_exemples.md).

Below is an authentication flow showing how data passes through the four layers:

### 1. POM Layer (`src/pom/login_page.py`)

```python
class LoginPagePOM:
    """
    Responsibility: Encapsulate technical interaction and low-level selectors.
    Constraints: No business logic, no functional assertions. May expose observed technical state.
    """
    def __init__(self, driver):
        self.driver = driver
        self.username_field = "css=input[name='username']"
        self.password_field = "css=input[name='password']"
        self.submit_button  = "id=btn-login"

    def fill_username_field(self, username: str):
        self.driver.clear_and_type(self.username_field, username)

    def fill_password_field(self, password: str):
        self.driver.clear_and_type(self.password_field, password)

    def trigger_authentication_click(self):
        self.driver.click(self.submit_button)

    def get_current_url(self) -> str:
        return self.driver.get_current_url()

```

### 2. Flow Layer (`src/flows/login_flow.py`)

```python
class LoginFlow:
    """
    Responsibility: Orchestrate POM actions and own the functional assertions.
    Constraints: No selectors, no direct driver access.
    """
    def __init__(self, login_pom: LoginPagePOM):
        self.login_pom = login_pom

    def execute_authentication_flow(self, username: str, password: str, expected_url: str):
        self.login_pom.fill_username_field(username)
        self.login_pom.fill_password_field(password)
        self.login_pom.trigger_authentication_click()
        assert self.login_pom.get_current_url() == expected_url

```

### 3. Scenario Layer (`src/scenarios/authentication_scenario.py`)

```python
class AuthenticationScenario:
    """
    Responsibility: Compose the functional journey and forward the selected data.
    Constraints: No business decisions, no hardcoded business values, no assertions of its own.
    """
    def __init__(self, login_flow: LoginFlow):
        self.login_flow = login_flow

    def login_standard_flow(self, dataset: dict):
        self.login_flow.execute_authentication_flow(
            username=dataset["username_input"],
            password=dataset["password_input"],
            expected_url=dataset["expected_landing_url"],
        )

```

### 4. Test Layer (`tests/test_login.py`)

```python
def test_successful_corporate_authentication(driver_instance):
    """
    Responsibility: Declare the case, select its data, and start execution through SCENARIO.
    """
    # Dataset contract: username_input (str), password_input (str), expected_landing_url (str).
    # Synthetic values only; never version real credentials (ADR-004).
    dataset_success = {
        "username_input": "user.enterprise@example.com",
        "password_input": "<synthetic-password>",
        "expected_landing_url": "https://example.com/dashboard",
    }

    # Composition point: in a real suite this usually lives in a runner fixture (ADR-001, ADR-002).
    pom_layer      = LoginPagePOM(driver_instance)
    flow_layer     = LoginFlow(pom_layer)
    scenario_layer = AuthenticationScenario(flow_layer)

    # Execution: the functional assertion runs inside FLOW, not here.
    scenario_layer.login_standard_flow(dataset_success)

```

---

## 4.0 Architectural Constraints & Verification

LKDF's structural constraints are defined independently of any tool used to verify them ([ADR-006](doc/adr/ADR-006-architecture-enforcement.md)). The following constraints are absolute:

```text
       [ TEST ] ──────────────┐
          │ (Permitted)       │
          ▼                   │
      [ SCENARIO ]            │
          │ (Permitted)       │ FORBIDDEN (Architectural Layer Bypass)
          ▼                   │
       [ FLOW ]               │
          │ (Permitted)       │
          ▼                   │
       [ POM ] ◄──────────────┘

```

### 4.1 The Four Absolute Structural Prohibitions:

1. **No Layer May Depend on a Higher Layer or Bypass an Intermediate One:** Dependencies between layers point downward, one layer at a time (`TEST` $\rightarrow$ `SCENARIO` $\rightarrow$ `FLOW` $\rightarrow$ `POM`). Within `FLOW` and `POM`, modules may depend on common modules of the same layer. However, one operation's `FLOW` must not depend on the `FLOW` of another, distinct operation ([ADR-009](doc/adr/ADR-009-cross-operation-composition-in-scenario.md)). Documented composition mechanisms such as runner fixtures may provision technical resources, but they must not bypass the functional responsibilities of the layers ([ADR-001](doc/adr/ADR-001-layer-boundaries.md)).
2. **The `SCENARIO` Layer Is Strictly Forbidden from Invoking the `POM` Layer:** Scenarios compose the functional journey. Skipping the orchestration in `FLOW` to trigger technical actions directly breaks the encapsulation boundaries and can leave a response without functional validation.
3. **The `FLOW` Layer May Not Operate Driver Engines or Low-Level Clients Directly:** Flows compute business logic and functional assertions, and they delegate technical interaction to `POM`. The boundary is between *passing* a technical context and *using* it:
   * **Permitted — passing a context through:** when the adapter's implementation requires it, `FLOW` may receive a technical context (for example, a Playwright `APIRequestContext` or a browser/page handle) and pass it unchanged to `POM`. This must be documented in the example or project where it happens. Passing a context does **not** make `FLOW` independent of the tool: in a typed language, `FLOW` still references the tool's types (for example, Playwright's `APIRequestContext`), which is a compile-time dependency. This permission is a boundary on *operations*, not a claim of technological independence.
   * **Forbidden — operating the context:** `FLOW` must not call operations on a driver, `Browser` library, `APIRequestContext`, HTTP client, or database connection itself (navigating, clicking, reading the URL, sending a request, running a query). Those operations belong exclusively to the `POM` layer, which exposes them to `FLOW` as POM keywords/functions.
4. **The `TEST` Layer May Not Contain Functional Decision Logic or Acceptance Assertions:** Test files declare cases, select and provide data, and start execution through `SCENARIO`.
   * **Permitted — parameterization and iteration over data:** a test may run once per data variant, for example through a data-driven template, a parameterized test, or a loop over a dataset, as long as each iteration only selects data and delegates to `SCENARIO`.
   * **Forbidden — functional decisions and acceptance assertions:** deciding what the system should do or whether a result is correct (business decisions, journey-orchestration branching, functional/acceptance validations) belongs to `FLOW`, invoked through `SCENARIO` ([ADR-003](doc/adr/ADR-003-assertion-ownership.md), [ADR-004](doc/adr/ADR-004-test-data-and-parameterization.md)).

### 4.2 Verification of the Rules

Rules can be verified manually, automatically, or both, depending on the project's language, structure, and maturity. Automation is recommended when it gives a proportional benefit, but LKDF does not require it in order to be applied ([ADR-006](doc/adr/ADR-006-architecture-enforcement.md)).

**Current state of this repository:** the rules are verified **by code review** against §2.0 and §4.1. No static dependency check or CI workflow is configured. The folder layout and the `Resource`/`import` graph make wrong dependencies awkward to write, but they do not block them automatically.

When a project adopts automated verification, it should document the tool, version, configuration file, rules covered, command, and its actual CI integration.

**Illustration of a possible enforcement strategy (optional / future, not configured in LKDF's CI):** for a Python implementation, a static dependency contract with `import-linter` could look like the snippet below. This repository has no Python code, no `.importlinter` file, and no CI workflow running it. The snippet shows one way a project *could* automate §4.1's first prohibition; it does not describe a check that runs today.

```ini
[importlinter]
root_package = src

[contracts]
name = LKDF Layered Architecture
type = layers
layers =
    src.tests
    src.scenarios
    src.flows
    src.pom
containers =
    src

```

---

## 5.0 Runtime Execution Model

At runtime, a test moves through five stages. They describe responsibilities and do not prescribe runner-specific memory behavior.

```text
+---------------------------------------------------------------------------------------+
|  [1. Declaration & Data]  ==>  [2. Journey Composition]  ==>  [3. Orchestration &    |
|       TEST LAYER                    SCENARIO LAYER                 Validation] FLOW   |
+---------------------------------------------------------------------------------------+
                                                                         │
                                                                         ▼
+---------------------------------------------------------------------------------------+
|  [5. SUT Response]  <==    [4. UI / API / DB Command]  <==    [Technical Interaction] |
|   SYSTEM UNDER TEST               PROTOCOLS                          POM LAYER        |
+---------------------------------------------------------------------------------------+

```

### 5.1 The 5-Stage Automation Lifecycle

1. **Test declaration and data selection (`TEST`):** TEST declares the case, selects or provides the required dataset/configuration, and starts execution. The runtime and memory behavior depend on the test runner and are not prescribed by LKDF.
2. **Journey composition (`SCENARIO`):** SCENARIO composes the functional journey, receives the selected data, and forwards the required values to FLOW. It does not make business decisions or own functional assertions.
3. **Functional orchestration and validation (`FLOW`):** FLOW prepares and orchestrates the operation with the data it receives, makes the functional decisions required by the case, invokes POM operations, and evaluates functional/business criteria. FLOW does not merely prepare assertions; it owns and executes the applicable functional validations.
4. **Technical interaction (`POM`):** POM encapsulates the technical interaction with the SUT, such as UI, API, database, or protocol-specific operations. For UI implementations, LOCATORS is an organizational structure subordinate to POM, not a fifth architectural layer. POM alone consumes LOCATORS; TEST, SCENARIO, and FLOW must not access locator definitions directly. LOCATORS is not required for non-UI implementations ([ADR-008](doc/adr/ADR-008-locators-as-pom-substructure.md)).
5. **SUT response and result propagation:** The SUT is the external system affected by the interaction, not an additional LKDF layer. Technical results return through POM to FLOW for interpretation and functional validation; SCENARIO maintains journey composition, and TEST receives the runner's final outcome.

---

## 6.0 Intended Benefits (Design Goals)

The benefits below are **architectural objectives and hypotheses**, not measured guarantees. Their effect depends on the implementation, the SUT, the environment, the data, and how often things change. See [ADR-007](doc/adr/ADR-007-claims-and-measurement.md) for the evidence and metrics that would support them.

* **Bounded impact of changes:** the layers are designed so that each kind of change has a known primary location, not a guarantee that it stays there:
  * changes in technical interaction, protocol, or infrastructure (locators, endpoints, sessions, drivers) normally concentrate in `POM`;
  * changes in functional rules or acceptance criteria normally concentrate in `FLOW`;
  * changes in a response or data schema affect the schema resources **and** the `FLOW` modules that consume them (in this repository's examples, the `FLOW` modules that validate responses import schema definitions directly).
* **More predictable growth:** separating data, structure, logic, and technical execution is intended to limit duplication as the suite grows. Any statement about asymptotic maintenance cost is a conceptual model, not a proven property.
* **Reuse:** `FLOW` keywords are designed to be reused by many scenarios, so the same logic is not duplicated across test files.
* **Portability of responsibilities across tools:** the four responsibilities stay recognizable when the automation tool changes. Implementations, interfaces, and imports may differ, and the change is not guaranteed to be limited to `POM`. The `viacep` example exists in both Robot Framework and Playwright to demonstrate this.

---

## 7.0 Technical Deep Dive

For the architectural rationale, references to standards (ISO/IEC/IEEE 29148, ISO/IEC 25010), and the conceptual cost model, see **[WHITEPAPER.md](WHITEPAPER.md)** ([Portuguese version](WHITEPAPER-pt.md)). The whitepaper presents architectural benefits as design objectives and hypotheses, not as measured results or guarantees. Claims and supporting evidence should be interpreted in accordance with [ADR-007](doc/adr/ADR-007-claims-and-measurement.md).

---

## 8.0 Documentation Map

| Need | Source |
| --- | --- |
| Foundational principles and the four-layer model | This README ([Portuguese version](README-pt.md)) |
| Accepted architectural decisions and their rationale | [`doc/adr/`](doc/adr/) (index: [`doc/README.md`](doc/README.md)) |
| Operating rules for AI coding agents | [`AGENTS.md`](AGENTS.md) and [`agent/`](agent/) |
| How the principles appear in this repository | [`doc/01_overview.md`](doc/01_overview.md) … [`doc/08_references.md`](doc/08_references.md) |
| Runnable examples | [`doc/06_exemples.md`](doc/06_exemples.md) |

When a conflict exists between the README and an accepted ADR, the accepted ADR prevails. The specific architectural decision must be identified; document age alone does not determine precedence. The README remains the consolidated presentation of the architectural principles ([`doc/01_overview.md`](doc/01_overview.md)).

---

## Author

**Eduardo Felizardo Cândido**  
Senior QA Automation Engineer | Software Architecture in Test Systems   
São Paulo, Brazil

---
