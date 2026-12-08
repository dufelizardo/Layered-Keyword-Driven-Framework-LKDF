# Layered Keyword-Driven Framework (LKDF)
## An Architectural Reference Model for Scalable Enterprise Test Automation
**Version 1.1**

**Date:** December 2026

> **Document authority:** This whitepaper explains the LKDF architecture but does not establish or override architectural decisions. The [accepted ADRs](doc/adr/) are the authoritative records of architectural decisions. The [README](README.md) presents the consolidated architectural principles. In case of conflict, the accepted ADRs prevail.

---
### Abstract
*As deployment cycles accelerate, test automation suites often accumulate technical debt, intermittent (flaky) executions, and growing maintenance costs. Test automation tools provide operational primitives but leave architectural design to each team, which frequently leads to tightly coupled test code. This whitepaper presents the Layered Keyword-Driven Framework (LKDF), a reference architecture for test automation that separates concerns across four layers — Test, Scenario, Flow, and POM — with a downward dependency direction between layers. POM is the name kept for the technical layer, whether it drives a user interface, an API, a database, or another protocol. The architecture is designed to localize the impact of changes, to support traceability between requirements and test cases, and to make maintenance more predictable. These are architectural objectives, not measured results; this document explains the conditions they depend on and the limitations of the approach.*

---

## 1. Introduction and Executive Summary

### 1.1 The Challenge of Modern Automation at Scale
In contemporary software engineering, Continuous Integration and Continuous Delivery (CI/CD) pipelines require frequent and reliable test executions. As the product grows, automation code built without a structured approach tends to degrade quickly. In large organizations, a growing number of test suites can lead to a maintainability problem, in which the time spent triaging false failures and fixing broken scripts can exceed the time spent validating new product increments.

### 1.2 Limitations of Traditional Frameworks
The automation tools and frameworks most used in quality assurance operate primarily as technical execution engines. By providing operational primitives (such as clicks, field inputs, and HTTP requests), they leave architectural design to the engineer. Without explicit guidelines, a frequent outcome is an informal framework marked by:
* **Tight Coupling:** business validation logic mixed with user interface (UI) selectors or API contracts.
* **Duplication:** scenarios that rewrite identical steps with minor variations, replicating code across many files.
* **Domain Dilution:** excessively technical code that obscures the functional intent of the use case, making it harder for stakeholders and business analysts to review.

### 1.3 The LKDF Proposal as a Layered Architecture
To address this, this document presents the **Layered Keyword-Driven Framework (LKDF)**, a reference architecture for test automation based on the separation of concerns. It organizes every automated check into four layers with distinct responsibilities and a downward dependency direction between layers.

Instead of letting a suite grow through duplicated logic and selectors, LKDF gives each kind of change a primary location, so that maintenance effort grows more predictably. This is an architectural objective, not a measured or proven property; Section 9 describes the conceptual cost model and the conditions it depends on.

The four layers are:

* **Variance (TEST layer):** declares the test case, selects or provides its data (*Data-Driven*), and starts execution through `SCENARIO`. Adding a data variation may require no code change, but it still has a cost: creating, reviewing, validating, and maintaining the data (ADR-004).
* **Structure (SCENARIO layer):** composes the functional journey as a declarative sequence of keywords and forwards the selected data to `FLOW`. When a journey needs distinct operations, `SCENARIO` composes them (ADR-009). It makes no business decisions and implements no assertions of its own, but it may invoke `FLOW` validation keywords at the appropriate point of the journey (ADR-003).
* **Logic (FLOW layer):** the functional core. It orchestrates the operation with the data it receives, makes the functional decisions the case requires, and owns and executes the functional assertions (ADR-003).
* **Technical Execution (POM layer):** encapsulates the technical interaction with the System Under Test (SUT) over UI, API, database, or other protocols. It may expose observed technical state, but it does not decide whether a behavior meets a requirement. POM is the name kept for this layer beyond UI (ADR-005); in UI implementations, LOCATORS is a structure subordinate to POM, not a fifth layer (ADR-008).

Within this downward dependency direction, the architecture also permits the reuse of designated common modules within the `FLOW` and `POM` layers. A `FLOW` belonging to one distinct operation must not depend on the `FLOW` of another distinct operation. `SCENARIO` composes distinct operations, while operation-independent common FLOWs may be reused (ADR-009; README §1.0).

The runtime order of the layers, the order in which they are implemented, and the source-code dependencies between them are distinct concepts (ADR-001); Section 4 explains each one.

### Central Objective
The primary goal of LKDF is to **bring test automation to the level of structured, governable software engineering**. By isolating the vectors of change of the system under test, the architecture aims to replace uncontrolled growth of maintenance cost with a more predictable expansion model. Whether this happens in a given project depends on the implementation, the SUT, the environment, the data, and the discipline with which the layer boundaries are kept (Section 12).

---

## 2. Context, Industry Challenges, and Motivation

### 2.1 The Problem in the Quality Engineering Industry
The acceleration of the Software Development Life Cycle (SDLC), driven by agile methodologies and DevOps practices, has made test automation a necessity for most products. However, many organizations face a less visible problem: the efficiency of their automated test suites. A common root mistake is treating test development as a secondary activity of writing procedural "scripts," rather than as the development of a software system.

This often leads to:
* **Uncontrolled Growth of Test Scripts:** as new features are delivered, test files grow without a clear design pattern. Each new test case tends to be written from scratch, producing large codebases that are hard to audit.
* **Low Code Reusability:** without business abstractions, identical blocks of code (such as authentication flows, form inputs, and menu navigation) are duplicated across many files.
* **High Maintenance Cost:** a small change in the software under test can ripple across the automation suite, forcing engineers to find and fix many scattered code snippets by hand.
* **Premature Coupling with the User Interface (UI):** scripts bind the intent of the test directly to the screen elements and selectors of the application, which leaves the test exposed to front-end volatility.
* **Absence of Formal Architecture in QA Automation:** while development teams apply established patterns (such as Clean Architecture, Hexagonal Architecture, and DDD) to production software, test automation projects are often built empirically and without structural governance.

### 2.2 Common Degradation Symptoms (Technical Debt)
The lack of an architectural foundation shows up as technical debt symptoms that affect delivery speed and cost:
* **Flaky Tests:** tests whose outcomes vary across repeated executions without a corresponding change in the test or the System Under Test (SUT). Flakiness has many causes, including synchronization, environment, test data, concurrency, and the stability of the SUT and its integrations. Mixing business assertions with the timing of technical UI interactions is one contributing cause, which a layered design can help make visible.
* **Chronic Logic Duplication:** because general-purpose tools do not impose a separation of concerns, journey orchestration and functional validation rules end up rewritten in different forms, increasing the Total Cost of Ownership (TCO) of the code.
* **Unstable CI/CD Pipelines:** the test suite becomes a bottleneck for deployments. When pipelines fail because of automation instability, the development team loses trust in the reported results.
* **Difficulty Scaling QA Teams:** in disorganized structures, onboarding new engineers becomes hard, and teams can spend most of their time on corrective maintenance of existing scripts instead of creating new coverage.

### 2.3 The Architectural Gap in the Market
The core problem is not a shortage of tools. Execution engines and frameworks such as Playwright, Selenium, Cypress, and Robot Framework are widely available and, depending on the tool and its integrations, can drive browsers, send HTTP requests, and access databases.

The gap is that **these tools operate at the technical execution level; they do not provide an architectural design model**. They offer operational primitives but do not define where each concept should reside.

In many implementations, concepts overlap, and there is no formal separation between:
* **Structure (SCENARIO):** the declarative composition of the user journey.
* **Logic (FLOW):** the processing of business rules and functional assertions.
* **Data (TEST):** the variables, parameters, and payloads that vary the test.
* **Technical Execution (POM):** the isolation of selectors, element identifiers, and technical communication with the SUT.

LKDF was designed to address this gap by establishing an explicit, documented separation between these four dimensions, with accepted architectural decisions (ADRs) that define its boundaries.

---

## 3. Theoretical Foundations

LKDF draws on established principles of software engineering, international quality standards, and test automation patterns. This section explains which ideas it adopts, how it adapts them, and where it deliberately does not follow them.

### 3.1 Core Software Engineering

#### Separation of Concerns (SoC)
Discussed by Edsger W. Dijkstra (1974), the principle of *Separation of Concerns* is the cornerstone of LKDF. It states that a system should be divided into parts, each addressing a distinct concern. In test automation, this means that changes in user interface elements (a technical concern) are intended not to affect the definition of business flows (a business concern) or the datasets (a parameterization concern).

#### Clean Architecture and the Dependency Rule
In Clean Architecture, Robert C. Martin organizes software in concentric circles and states the **Dependency Rule**: source-code dependencies point only inward, toward higher-level policies. Combined with dependency inversion, this keeps the business core independent of infrastructure details.

LKDF is inspired by the separation of concerns that underlies Clean Architecture, but it does **not** claim conformance with the Dependency Rule (ADR-002). Its dependencies point downward between layers (`TEST` → `SCENARIO` → `FLOW` → `POM`), so `FLOW`, which holds the functional logic, depends directly on `POM`, which holds the technical details. This is a deliberate choice, documented in ADR-002 (item 4): a layered architecture with a downward dependency direction, simple and explicit, at the cost of coupling `FLOW` to concrete technical implementations. A project may introduce abstractions between `FLOW` and `POM`, but only by explicit decision, when there is a concrete need for decoupling, substitution, testability, or a change boundary (ADR-002, items 2 and 5).

#### SOLID Principles Applied to Automation
LKDF adapts SOLID principles selectively:
* **Single Responsibility Principle (SRP):** each layer, and each file within it, has one primary reason to change. A file in the `POM` layer normally changes when the technical interface of the application changes (layout, locators, endpoints, protocol); a file in the `FLOW` layer normally changes when business rules or acceptance criteria change. Some changes reach more than one layer: a change in a response schema, for example, affects the schema resources and the `FLOW` modules that validate them.
* **Dependency Inversion Principle (DIP):** LKDF does not establish dependency inversion as a requirement. In its default form, `FLOW` depends directly on concrete `POM` modules (ADR-002, item 4). Interfaces, protocols, or ports may be introduced when a concrete need justifies them; when they are, the composition point and the relationship between contracts and implementations must be documented (ADR-002, item 3).

### 3.2 Requirements Engineering

#### ISO/IEC/IEEE 29148:2018
This international standard specifies the processes and content of requirements engineering for systems and software throughout the life cycle. It describes how to structure functional and non-functional requirements so that the engineered system reflects stakeholder needs.

#### Requirements Traceability $\rightarrow$ Tests
In quality audits, a recurring difficulty is showing which acceptance criteria were actually validated. LKDF is designed to support traceability between requirements and tests: each layer has a defined place in the chain, so a requirement can be followed into the code.

$$\text{Functional Requirement (ISO 29148)} \longrightarrow \text{Test Case and Dataset (TEST)} \longrightarrow \text{Declarative Journey (SCENARIO)} \longrightarrow \text{Rule Validation (FLOW)}$$

This traceability is a capability the architecture supports, not an automatic guarantee. It depends on conventions the project adopts and maintains, such as naming each test case after the requirement it verifies (for example, a requirement identifier paired with a test case identifier) and documenting the contract of each dataset (ADR-004). With these conventions in place, a requirement change can be traced to the test cases and datasets it affects, as well as to the architectural layers that may need updating. LKDF by itself does not certify regulatory compliance.

### 3.3 Software Quality

#### ISO/IEC 25010:2023 (Product Quality Model)
ISO/IEC 25010 defines a product quality model: a set of characteristics and subcharacteristics used to specify and evaluate software quality. Its 2023 edition replaced the 2011 edition, which had replaced ISO/IEC 9126. LKDF aims to contribute to the following characteristics of the automation code itself. Each item lists the subcharacteristics the 2023 model defines and names the ones LKDF mainly addresses:

* **Maintainability** (modularity, reusability, analysability, modifiability, testability; mainly modularity, reusability, analysability, and modifiability): decomposing the code into four layers with distinct responsibilities aims to make the cause of a failure easier to locate and a change easier to confine. Its effect on repair time is a hypothesis to be measured (ADR-007), not a guaranteed result.
* **Reliability** (faultlessness, availability, fault tolerance, recoverability; mainly faultlessness): keeping business decisions out of `POM` and `SCENARIO`, and assertions in `FLOW`, is intended to make failures easier to classify and to reduce some causes of instability. It does not eliminate flakiness, which also depends on synchronization, environment, data, concurrency, and the SUT (ADR-007, item 2). `POM` may still contain technical synchronization; what it must not contain is business logic (ADR-003).
* **Flexibility** (adaptability, scalability, installability, replaceability; mainly replaceability): when the underlying automation tool changes (for example, from Selenium to Playwright), the four responsibilities are intended to remain recognizable. Implementations, interfaces, and imports may still differ in every layer, and the change is not guaranteed to be limited to `POM`.

### 3.4 Test Automation Patterns
LKDF combines four established test automation patterns, aiming to keep their strengths and to mitigate the weaknesses they show when used in isolation:
* **Page Object Model (POM):** the Page Object pattern, described by Martin Fowler, encapsulates page-specific interactions behind an application-oriented interface. LKDF keeps the name POM for its technical layer and extends its scope beyond pages: the layer may also encapsulate API clients, database access, or other protocols (ADR-005). In UI implementations, locator definitions are organized as LOCATORS, a structure subordinate to POM (ADR-008). In LKDF, POM contains no business rules or functional assertions; it performs technical actions and may expose observed technical state (ADR-003).
* **Keyword-Driven Testing (KDT):** an approach that separates test intent from its implementation by using readable keywords to represent system actions. LKDF uses keywords to compose journeys in the `SCENARIO` layer and to name the operations of each layer.
* **Data-Driven Testing (DDT):** a pattern in which test logic runs with data supplied from outside the script (for example, JSON, YAML, CSV, or the tool's variable files). LKDF places data selection in the `TEST` layer, so the same journey and logic can run with many data variations. Each variation still has a cost to create, review, validate, and maintain (ADR-004, item 6).
* **Behavior-Driven Development (BDD / Gherkin) — partial and adapted:** BDD promotes collaboration between business and technical roles through scenarios written in structured natural language (Given/When/Then). LKDF borrows this readability for the `SCENARIO` layer, but instead of a Gherkin interpreter it maps the declarative journey directly to keywords or functions of the chosen tool.

---

## 4. LKDF Architectural Overview

The LKDF architecture is designed on the premise that the maintainability of an automation suite depends on the predictability of its data and control flow. Instead of linear scripts in which a single file handles data, navigation, and assertions, LKDF divides the test system into four layers with distinct responsibilities, ordered from the declaration of a test case down to the technical interaction with the system under test.

### 4.1 Conceptual Pipeline and Flow Topology
At runtime, calls move downward through the layers, one layer at a time, and results return to the layer that made each call. No layer bypasses an intermediate one.

```mermaid
graph TD
    RUNNER[Test runner] -->|starts the test case| TEST["TEST<br>(declares the case, selects the data)"]
    TEST -->|1. invokes with the selected data| SCENARIO["SCENARIO<br>(composes the journey)"]
    SCENARIO -->|2. invokes each step| FLOW["FLOW<br>(orchestrates and validates)"]
    FLOW -->|3. delegates technical actions| POM["POM<br>(technical interaction)"]
    POM -->|4. sends the command| SUT[("System Under Test<br>not an LKDF layer")]
    SUT -.->|technical response| POM
    POM -.->|response or observed state| FLOW
    FLOW -.->|result of the step, e.g. a created id| SCENARIO
    SCENARIO -.->|journey completed| TEST
```

Solid arrows are calls; dashed arrows are results returning to the caller. `TEST` invokes `SCENARIO`; `SCENARIO` invokes the `FLOW` of each step of the journey, including the `FLOW`s of distinct operations when the journey needs them, and forwards the result of one step to the next (ADR-009); `FLOW` uses `POM` to interact with the SUT and evaluates the result against the functional criteria (ADR-003). The test runner reports the final outcome.

Three related but distinct concepts describe how the layers relate (ADR-001):

| Concept | Meaning |
| --- | --- |
| Execution order | `TEST → SCENARIO → FLOW → POM`: the order in which a test case calls the layers at runtime. |
| Implementation order | `POM → FLOW → SCENARIO → TEST`: the order in which a new operation is built, each layer on top of the one below it. |
| Source-code dependencies | The imports between modules. They follow the dependency rules between layers and modules, including the boundaries of ADR-001 and the restriction of ADR-009 on dependencies between `FLOW`s of distinct operations. The [README](README.md) (§1.0 and §1.0.1) presents the permitted dependency graph and documents the known non-conforming dependencies. |

Composition and infrastructure mechanisms, such as runner fixtures or a Robot Framework `Suite Setup`, may provision technical resources (for example, a browser or an HTTP session) and prepare the execution. They are not an additional layer and are not part of the architectural execution order; they must be documented and must not bypass the functional responsibilities of the layers (ADR-001). The architecture prohibits bypassing a layer; whether that rule is verified manually, automatically, or both depends on the project (ADR-006).

### 4.2 Mental Model and Functional Abstraction

To support design, review, and daily development, LKDF assigns each layer a clear semantic role:

* **TEST = Variance:** the data dimension. It declares the test case and selects or provides its inputs, payloads, and, when they vary per data variant, the expected outcomes.
* **SCENARIO = Structure:** the journey dimension. It composes the sequence of functional steps of the use case, including distinct operations, and forwards the data each step needs.
* **FLOW = Logic:** the functional dimension. It makes the functional decisions of the case, evaluates the state of the system, and owns and executes the functional assertions.
* **POM = Technical Execution:** the technical dimension. It translates the operations requested by `FLOW` into technical actions against the system under test, whether interacting with UI elements, sending REST or gRPC requests, or querying a database.

### 4.3 Design Goal: Change Localization

A central design goal of LKDF is **change localization**: each layer has one primary reason to change, so that the impact of most changes is concentrated in a known place. This is a design goal, not a guarantee. Some changes reach more than one layer; a change in a response or data schema, for example, affects the schema resources and the `FLOW` modules that validate them.

```text
  +----------------+-------------------------------+----------------------------------+
  |   LKDF LAYER   |    PRIMARY RESPONSIBILITY     |      PRIMARY CHANGE TRIGGER      |
  +----------------+-------------------------------+----------------------------------+
  |  TEST          |  Declare cases and select     |  New data variations, profiles,  |
  |                |  their data                   |  or environment keys.            |
  +----------------+-------------------------------+----------------------------------+
  |  SCENARIO      |  Compose the functional       |  Changes to the macro journey    |
  |                |  journey                      |  of the use case.                |
  +----------------+-------------------------------+----------------------------------+
  |  FLOW          |  Functional logic and         |  Changes to business rules,      |
  |                |  functional assertions        |  calculations, or criteria.      |
  +----------------+-------------------------------+----------------------------------+
  |  POM           |  Technical interaction        |  Changes to layout, locators,    |
  |                |  with the SUT                 |  endpoints, or protocol.         |
  +----------------+-------------------------------+----------------------------------+
```

---

## 5. Detailed Definition of Architectural Layers

LKDF defines the boundaries of each of its four layers through three aspects: Purpose, Responsibilities, and Operational Properties. These boundaries are architectural rules; they are verified by review, by automated checks, or by both, depending on the project (ADR-006).

### 5.1 TEST LAYER (Data Ingestion Layer)

#### A. Purpose
The `TEST` layer is the entry point for the test runner. It declares each test case and binds it to the data it runs with.

#### B. Responsibilities
* **Dataset selection:** select or provide the datasets, payloads, and environment configuration each case needs, from the project's data resources, whose contracts are documented (ADR-004).
* **Case declaration:** declare the test case, with a name that can be traced to the requirement it verifies, and start execution through `SCENARIO`.
* **Parameterization:** support running the same journey with different data variants, for example through a data-driven template, a parameterized test, or a loop over a dataset.

#### C. Operational Properties
* **Declarative:** a test case selects data and delegates to `SCENARIO`; it does not implement the journey.
* **No functional logic:** business decisions, journey-orchestration branching, and functional assertions are not allowed in `TEST`. Iterating over data is allowed as long as each iteration only selects data and delegates to `SCENARIO`. Runner-level technical checks, such as a failed setup, are allowed when clearly identified as such (ADR-003).
* **No sensitive data in plain text:** example data is synthetic; real credentials come from the project's approved secrets or configuration mechanism (ADR-004).

### 5.2 SCENARIO LAYER (Structural Layer)

#### A. Purpose
The `SCENARIO` layer provides a readable, declarative representation of the macro journey executed by the end user or the system.

#### B. Responsibilities
* **Journey composition:** determine the order in which the `FLOW` keywords of the journey are invoked, including the composition of distinct operations, such as creating a resource and then reading it (ADR-009).
* **Data forwarding:** forward the data selected by `TEST` to `FLOW`, mapping dataset fields to `FLOW` arguments where needed, and pass the result of one step, such as a created identifier, to the next.
* **Placement of validations:** invoke `FLOW` validation keywords at the appropriate point of the journey (ADR-003).

#### C. Operational Properties
* **No business decisions:** `SCENARIO` does not choose between paths based on business meaning; such decisions belong to `FLOW`.
* **No business data of its own:** `SCENARIO` does not select, generate, or hardcode business data. It may organize how the data it received is forwarded, but the data itself comes from `TEST` or from the results of previous steps (ADR-004).
* **No assertions of its own and no technical calls:** `SCENARIO` does not implement assertions itself and never calls `POM` directly. Normal error propagation and runner-level technical handling, such as setup and teardown, are not restricted.

### 5.3 FLOW LAYER (Application Flow / Business Logic Engine)

#### A. Purpose
The `FLOW` layer is the functional core of the architecture. It acts as a service layer or facade that turns functional intents into coordinated operational steps.

#### B. Responsibilities
* **Functional rules:** implement the functional decisions the case requires, such as eligibility rules or calculations.
* **Orchestration of POM operations:** call one or more `POM` operations, sequentially or as the case requires, to perform an operation.
* **Functional validations:** own and execute the functional assertions that check whether the behavior of the system meets the acceptance criteria (ADR-003).

#### C. Operational Properties
* **Home of functional logic:** functional decision structures, functional exception handling, and functional assertions belong here. Technical synchronization stays in `POM`, and runner-level technical handling stays outside the layers.
* **Does not choose data:** `FLOW` uses only the data it receives. It does not define default values or literal payloads that stand in for test data (ADR-004). It does own the functional criteria, such as the expected status or schema. Typed parameters or dataset-schema validation may be used when the risk justifies them, but they are not mandatory (ADR-004, item 3).
* **Independent of scenarios and of other operations:** a `FLOW` does not know which journey it is part of, which supports its reuse by different scenarios. A `FLOW` does not depend on the `FLOW` of another, distinct operation; common FLOWs that do not belong to a specific operation, such as schema validation, may be reused by any `FLOW` (ADR-009).

### 5.4 POM LAYER (Technical Abstraction / Infrastructure Layer)

#### A. Purpose
The `POM` layer encapsulates the technical interaction with the System Under Test (SUT). The name POM is kept for this layer beyond UI: it may contain page or component objects, API clients, database access, or adapters for other protocols (ADR-005).

#### B. Responsibilities
* **User interface:** perform UI commands (clicks, inputs, technical waits). Locator definitions are organized as LOCATORS, a structure subordinate to `POM`; only `POM` consumes them (ADR-008).
* **APIs:** build and send requests (headers, routes, serialization) and return the responses.
* **Databases and other protocols:** run queries or protocol-specific operations and return their results.

#### C. Operational Properties
* **No business logic:** `POM` does not decide whether a behavior meets a requirement and does not branch on business meaning. It may contain technical logic, such as synchronization.
* **Observed state, not judgment:** `POM` returns responses or observed technical state (for example, a URL, a text, or a status) for `FLOW` to evaluate (ADR-003).
* **Technical encapsulation:** technical commands and operations that interact with the SUT (for example, through Selenium, Playwright, HTTP clients, or database drivers) are encapsulated in `POM`. Runner fixtures may provision and manage the lifecycle of technical resources, but they must not implement functional operations or assertions. `FLOW` depends directly on the concrete `POM` modules (ADR-002, item 4); `POM` modules may reuse common `POM` modules, such as session setup.

---

## 6. Execution Model and Runtime Lifecycle

This section describes how a test case moves through the layers at runtime and how data crosses the layer boundaries. It describes responsibilities; runtime and memory behavior depend on the test runner and are not prescribed by LKDF.

### 6.1 Execution Pipeline

When the test runner starts a test case, calls move downward through the layers, and results return to the layer that made each call:

$$\text{[ TEST LAYER ]} \longrightarrow \text{[ SCENARIO LAYER ]} \longrightarrow \text{[ FLOW LAYER ]} \longrightarrow \text{[ POM LAYER ]} \longrightarrow \text{[ SYSTEM UNDER TEST (SUT) ]}$$

1. **Test declaration and data selection (`TEST`):** the runner starts the test case; `TEST` selects or provides the dataset and configuration and invokes `SCENARIO`.
2. **Journey composition (`SCENARIO`):** `SCENARIO` invokes the `FLOW` keywords of the journey in order, forwarding the data each step needs, including results from previous steps.
3. **Functional orchestration and validation (`FLOW`):** `FLOW` orchestrates the operation with the data it received, makes the functional decisions of the case, invokes `POM` operations, and executes the functional assertions.
4. **Technical interaction (`POM`):** `POM` performs the technical operations against the SUT (UI commands, requests, queries) and returns responses or observed state.
5. **SUT response and result propagation:** the SUT is the external system affected by the interaction, not an LKDF layer. Results return through `POM` to `FLOW` for validation; `SCENARIO` continues or completes the journey, and the runner reports the final outcome of the test case.

### 6.2 Data Binding and Dataset Contracts

A common problem in keyword-driven suites is scope leakage: keywords that choose, build, or reinterpret data outside the place responsible for it. LKDF assigns each layer a specific role in the flow of data (ADR-004):

| Layer | Role in the flow of data |
| --- | --- |
| `TEST` | Selects and provides the test data, from datasets whose contract is documented: required and optional fields, types, formats, constraints, and purpose. |
| `SCENARIO` | Forwards the data, mapping dataset fields to `FLOW` arguments where needed and passing results between steps. It does not select, generate, or decide business data. |
| `FLOW` | Consumes the data it receives and executes the operation, without choosing or building business data. It owns the functional criteria used to validate the result. |
| `POM` | Receives the parameters needed to perform the technical interaction. |

Stronger mechanisms, such as typed data structures, schema validation of datasets, or early validation at the start of execution, are optional. They are applied according to the complexity and risk of the project, not as a requirement for every dataset (ADR-004, item 3). Adding a data variation may require no code change, but it still has a cost: creating, reviewing, validating, and maintaining the data (ADR-004, item 6).

---

## 7. Responsibility Matrix and Code Governance

To limit the structural degradation that is common in large projects under deadline pressure, LKDF defines a responsibility matrix. It works as a design contract: for each layer, it states its responsibility, the kind of change that legitimately reaches it, and what it must not contain. The matrix below is consistent with the matrix in the [README](README.md) (§2.0), which is the consolidated reference.

### 7.1 Scope Matrix and Change Vectors

| Layer | Responsibility | Abstraction Mechanism | Admissible Change Trigger | What it Must Not Contain |
| :--- | :--- | :--- | :--- | :--- |
| **TEST** | Declare and parameterize test cases and their data variants. | Parameterization and runner binding (for example, data-driven templates or parameterized tests). | **Dataset changes:**<br><br>New data variations, profiles, or environment keys. | Functional decision logic, journey-orchestration branching, acceptance or business assertions, or technical selectors. Iteration over data and runner-level technical checks are allowed (ADR-003). |
| **SCENARIO** | Compose the macro-level functional journey, including distinct operations (ADR-009). | Declarative sequence of `FLOW` keywords. | **Workflow changes:**<br><br>Changes to the macro journey or to the order of its steps. | Hardcoded business data, business decisions, assertions implemented in `SCENARIO` itself, exception handling that changes the functional outcome or bypasses `FLOW`, or direct calls to `POM`. |
| **FLOW** | Process functional logic and own the functional assertions. | Functional orchestration of `POM` operations and functional validation. | **Business rule changes:**<br><br>Changes to business logic, calculations, or acceptance criteria. Schema changes also reach the `FLOW` modules that validate them. | UI selectors, raw URLs, direct operations on drivers or network/database clients, test data chosen by `FLOW` itself, or dependencies on the `FLOW` of another, distinct operation (ADR-009). |
| **POM** | Abstract and isolate the technical interaction with the SUT. | Technical encapsulation of UI, API, database, or other protocols; LOCATORS subordinate to `POM` in UI implementations (ADR-008). | **Technical changes:**<br><br>Layout, element ids or locators, endpoints, protocol, or the technical side of API contract changes (request construction, transport). | Cross-cutting business rules, functional or acceptance assertions, domain validations, or routing based on business meaning. |

### 7.2 Validation Guidelines for Code Review

Tech leads and architects should use the matrix actively during pull request reviews. A deviation from it is an architectural violation (scope leakage) and should be corrected before the change is accepted. The rules can be verified manually, automatically, or both, depending on the project (ADR-006).

Five questions help audit LKDF-based code:
1. **Is the POM making business decisions?** If a `POM` module contains conditional logic based on a business rule, the code is incorrect. `POM` exposes technical actions and observed state.
2. **Does the SCENARIO select, generate, or hardcode business test data?** If a scenario file defines or hardcodes specific test values, such as document numbers, emails, or fixed financial amounts, the data responsibility has been misplaced. `SCENARIO` may read and map values received from `TEST` or forward results from previous steps, but it must not select or create business test data.
3. **Is the FLOW coupled to the technology?** If a `FLOW` calls native automation commands (such as `driver.find_element`) or operates an HTTP client directly, the technical layer has failed to encapsulate the execution technology.
4. **Does TEST implement functional assertions or bypass SCENARIO by calling FLOW directly?** Functional assertions belong to `FLOW` and are reached through `SCENARIO`. Technical checks, such as a failed setup in the runner or technical synchronization in `POM`, are not functional assertions (ADR-001, ADR-003).
5. **Does a FLOW depend on another operation's FLOW, or select/build its own test data?** Distinct operations are composed by `SCENARIO`, and common FLOWs may be reused; test data is selected by `TEST` (ADR-009, ADR-004).

Reviewers should also check that `SCENARIO` never calls `POM` directly and that, in UI implementations, locator definitions are organized as LOCATORS within `POM` and consumed only by `POM` (ADR-001, ADR-008).

---

## 8. Architectural Principles and Design Rules

LKDF rests on four architectural principles. They are rules for writing and reviewing automation code; following them is intended to reduce ambiguity and to limit the accumulation of technical debt, but it does not by itself guarantee those results (ADR-007).

### 8.1 Layer Dependency Rule
In LKDF, source-code dependencies between layers point downward, one layer at a time. This is LKDF's own layer rule, not the Dependency Rule of Clean Architecture, with which LKDF does not claim conformance (ADR-002). No layer may depend on a layer above it or bypass an intermediate one, whether through inheritance, instantiation, or imports.

* **Permitted dependency direction:** `TEST` $\rightarrow$ `SCENARIO` $\rightarrow$ `FLOW` $\rightarrow$ `POM`. Within `FLOW` and `POM`, modules may depend on common modules of the same layer.
* **Restrictions:** cyclic dependencies and bypasses are prohibited; for example, `TEST` never instantiates or calls `POM` directly. One operation's `FLOW` must not depend on the `FLOW` of another, distinct operation; their composition belongs to `SCENARIO` (ADR-009). `POM` does not return data that requires business interpretation by `SCENARIO`.

`FLOW` depends directly on the concrete `POM` modules; there is no abstraction interface between them unless a project introduces one by explicit decision (ADR-002). Restricting dependencies to one direction is intended to limit the propagation of changes internal to `POM`, provided its exposed operations remain stable. Because `FLOW` depends directly on concrete `POM` modules, changes to their exposed operations or contracts may require updates in `FLOW`, especially when they affect the functional criteria it validates, as happens with schema changes.

### 8.2 Strict Separation of Concerns
Each engineering responsibility has one home layer, which reduces conceptual overlap:

* **Functional logic in FLOW:** business decisions, functional exception handling, and functional assertions belong to `FLOW`. Other layers may contain logic that is not functional: `TEST` may iterate over data, `POM` may contain technical synchronization, and the runner may perform technical checks (ADR-003).
* **Technical interaction in POM:** operations on the system under test belong to `POM`. `FLOW` and `SCENARIO` do not operate the technical elements of the communication protocol (HTTP, HTML DOM, or database connections).

If a behavior or validation expresses a business rule, it belongs to `FLOW`. If it is a technical mapping or interaction, it belongs to `POM`. This separation is intended to reduce design confusion and to standardize the organization of the repository.

### 8.3 Stability of Layer Roles
The responsibilities of each layer remain stable as the implementation and the structure of the code evolve; they are not relaxed for development convenience:

* **SCENARIO contains no business logic:** it determines the order of the journey and composes distinct operations, but it does not change the path based on business decisions.
* **TEST contains no journey structure:** it declares the case and feeds the existing journey with data; it does not define the steps of the journey.
* **FLOW does not choose test data:** it operates on the data it receives and does not hardcode test values, credentials, or payloads that stand in for test data. It does own the functional criteria used to validate results.

Stable roles support reuse: the same functional logic (`FLOW`) and the same journey (`SCENARIO`) can be reused with different data variations (`TEST`), each of which still has its own cost to create and maintain (ADR-004).

### 8.4 Single Responsibility per Layer
An adaptation of the SOLID principle to the level of the architecture: each LKDF layer has one primary responsibility and, as a consequence, one primary reason to change. The arrows in the diagram below represent the conceptual organization of layer responsibilities, not source-code dependencies or implementation order.

```text
               +-------------------------------------------+
               |                 TEST LAYER                |
               |      Responsibility: Data / Variance      |
               +---------------------+---------------------+
                                     |
                                     ▼
               +-------------------------------------------+
               |               SCENARIO LAYER              |
               |     Responsibility: Order / Structure     |
               +---------------------+---------------------+
                                     |
                                     ▼
               +-------------------------------------------+
               |                 FLOW LAYER                |
               |       Responsibility: Rule / Logic        |
               +---------------------+---------------------+
                                     |
                                     ▼
               +-------------------------------------------+
               |                 POM LAYER                 |
               |     Responsibility: Infra / Execution     |
               +-------------------------------------------+

```

This separation is intended to make the architecture easier to analyze. If a test breaks because the front-end layout changed, the first place to look is `POM`; if it breaks because a calculation rule changed, the first place to look is `FLOW`. Knowing where to start from the failure symptom is intended to shorten diagnosis; the effect on repair time is a hypothesis to be measured, not a guaranteed result (ADR-007).

---

## 9. Conceptual Cost Model

The cost of maintaining a test suite depends on how changes in the system under test and in the test requirements propagate through the test code. This section describes, qualitatively, where LKDF expects changes to be absorbed, the premises that expectation depends on, and what can only be claimed after measurement. It does not offer a mathematical model or asymptotic bounds.

### 9.1 Expected Growth Paths

In unstructured suites, growth often happens by copying existing scripts, which duplicates logic and selectors and multiplies the places a change must reach. LKDF gives each kind of change a primary location. These are the places where the impact of a change is expected to concentrate, not guarantees of isolation:

* **New data variants $\rightarrow$ TEST:** new boundary values, exception paths, user profiles, or value combinations are added as data selected by `TEST`, reusing the existing journey and logic. This may require no new code, but each variant still has to be created, reviewed, validated, and maintained (ADR-004, item 6). If a variant needs a behavior that `FLOW` does not support yet, `FLOW` changes too.
* **New or changed business rules $\rightarrow$ FLOW:** a new validation, policy, or calculation rule is expected to be implemented in `FLOW`. If the rule needs new data, the dataset contract changes as well; if it needs a new technical interaction, `POM` changes too.
* **New user journeys $\rightarrow$ SCENARIO:** a new macro journey is expected to be composed in `SCENARIO` from existing `FLOW` keywords, including the composition of distinct operations (ADR-009). When the journey needs an operation that does not exist yet, its `FLOW` and `POM` are added first, in implementation order.
* **Technical interaction changes $\rightarrow$ POM:** changes to layout, locators, endpoints, and SUT communication protocols are expected to concentrate in `POM`, as long as the operations it exposes to `FLOW` remain stable. Changes to the automation engine or execution infrastructure may also require updates to runner fixtures and other implementation components. Because `FLOW` depends directly on concrete `POM` modules (ADR-002), a change to those exposed operations reaches `FLOW`; a change in a response or data schema also reaches the `FLOW` modules that validate it.

### 9.2 Premises and Limits of the Model

**Expected architectural benefit.** Where the layer boundaries are kept, most changes have a known primary location, journeys and logic are reused instead of duplicated, and the effort of growing the suite is expected to be more predictable than in an unstructured suite.

**Conditions for that benefit.** The expectation depends on:
* discipline in keeping the layer boundaries, verified by review, by automation, or by both (ADR-006; Section 12);
* stability of the operations that `POM` exposes to `FLOW`;
* documented dataset contracts (ADR-004);
* the nature of the system under test and of its changes: frequent changes to business rules or to data structures reach more than one layer;
* the implementation, the tool, and the environment, data, and concurrency conditions that affect test stability (ADR-007).

**What can be claimed only after measurement.** Reductions in maintenance effort, repair time, duplication, or instability are hypotheses. They can be stated as results only with a reproducible method, sample, baseline, period, metrics, and documented limitations (ADR-007, item 4). Section 13.3 lists indicators that can be used for this purpose. Comparisons with other approaches also depend on the implementation being compared and on its context (ADR-007, item 6).

---

## 10. Conceptual Implementation Reference (Login System)

> **Illustrative pseudocode.** The snippets below are Python-like pseudocode that show the shape of the four layers. They are not executable as written: the driver is an abstract placeholder provided by a fixture that is not shown, and this repository contains no Python implementation. For runnable examples (Robot Framework and Playwright/TypeScript), see [`doc/06_examples.md`](doc/06_examples.md).

This section uses the same authentication example as the [README](README.md) (§3.0), extended with a second journey for a locked user. It shows how data and responsibilities move across the four layers. Code identifiers are kept in English in both language versions of this document.

### 10.1 Layer 4: POM LAYER (Technical Abstraction)

The class below encapsulates the technical interaction with the login page. It performs technical actions and exposes observed state, without business logic or functional assertions. The locators are kept as attributes for brevity; in a UI implementation they may be organized as LOCATORS within `POM` (ADR-008).

```python
class LoginPagePOM:
    """
    Responsibility: encapsulate technical interaction and low-level selectors.
    Constraints: no business logic, no functional assertions. May expose observed technical state.
    """
    def __init__(self, driver):
        self.driver = driver
        self.username_field = "css=input[name='username']"
        self.password_field = "css=input[name='password']"
        self.submit_button  = "id=btn-login"
        self.error_message  = "css=.alert-danger"

    def fill_username_field(self, username: str):
        self.driver.clear_and_type(self.username_field, username)

    def fill_password_field(self, password: str):
        self.driver.clear_and_type(self.password_field, password)

    def trigger_authentication_click(self):
        self.driver.click(self.submit_button)

    def get_current_url(self) -> str:
        return self.driver.get_current_url()

    def get_authentication_error_text(self) -> str:
        return self.driver.get_text(self.error_message)
```

### 10.2 Layer 3: FLOW LAYER (Business Logic Engine)

The flow orchestrates the operations exposed by `POM` and owns and executes the functional assertions (ADR-003). It depends directly on the concrete `POM` class (ADR-002, item 4) and uses only the data it receives.

```python
class LoginFlow:
    """
    Responsibility: orchestrate POM actions and own the functional assertions.
    Constraints: no selectors, no direct driver access, no test data of its own.
    """
    def __init__(self, login_pom: LoginPagePOM):
        self.login_pom = login_pom

    def submit_credentials(self, username: str, password: str):
        self.login_pom.fill_username_field(username)
        self.login_pom.fill_password_field(password)
        self.login_pom.trigger_authentication_click()

    def execute_authentication_flow(self, username: str, password: str, expected_url: str):
        self.submit_credentials(username, password)
        assert self.login_pom.get_current_url() == expected_url

    def validate_authentication_error(self, expected_error: str):
        obtained_error = self.login_pom.get_authentication_error_text()
        assert expected_error in obtained_error, (
            f"Expected error '{expected_error}', but the system returned '{obtained_error}'"
        )
```

### 10.3 Layer 2: SCENARIO LAYER (Structural Layer)

The scenario composes each journey and forwards the data it receives to `FLOW`, mapping dataset fields to `FLOW` arguments. It invokes the `FLOW` validation at the appropriate point of the journey (ADR-003), but it makes no business decisions, implements no assertions, and holds no business data of its own.

```python
class AuthenticationScenario:
    """
    Responsibility: compose the functional journeys and forward the selected data.
    Constraints: no business decisions, no hardcoded business values, no assertions of its own.
    """
    def __init__(self, login_flow: LoginFlow):
        self.login_flow = login_flow

    def login_standard_flow(self, dataset: dict):
        self.login_flow.execute_authentication_flow(
            username=dataset["username_input"],
            password=dataset["password_input"],
            expected_url=dataset["expected_landing_url"],
        )

    def login_locked_user_flow(self, dataset: dict):
        self.login_flow.submit_credentials(
            username=dataset["username_input"],
            password=dataset["password_input"],
        )
        self.login_flow.validate_authentication_error(
            expected_error=dataset["expected_error_message"],
        )
```

### 10.4 Layer 1: TEST LAYER (Runtime Ingestion)

The test layer declares each case, selects its data, and starts execution through `SCENARIO`. A runner fixture is the composition point that assembles the layers (ADR-001, ADR-002).

```python
import pytest

# Composition point: the fixture assembles the layers. `driver` comes from another fixture (not shown).
@pytest.fixture
def authentication_scenario(driver):
    return AuthenticationScenario(LoginFlow(LoginPagePOM(driver)))

def test_successful_authentication(authentication_scenario):
    # Dataset contract: username_input (str), password_input (str), expected_landing_url (str).
    # Synthetic values only; never version real credentials (ADR-004).
    dataset = {
        "username_input": "user@example.com",
        "password_input": "<synthetic-password>",
        "expected_landing_url": "https://example.com/dashboard",
    }
    # The functional assertion runs inside FLOW, not here.
    authentication_scenario.login_standard_flow(dataset)

def test_locked_user_is_rejected(authentication_scenario):
    # Dataset contract: username_input (str), password_input (str), expected_error_message (str).
    dataset = {
        "username_input": "locked.user@example.com",
        "password_input": "<synthetic-password>",
        "expected_error_message": "Access blocked after multiple failed attempts.",
    }
    authentication_scenario.login_locked_user_flow(dataset)
```

Neither test implements functional assertions or calls `FLOW` or `POM` directly: `TEST` selects the data and delegates to `SCENARIO`, `SCENARIO` composes the steps and forwards the data, `FLOW` executes the assertions, and `POM` performs the technical interaction.

---

## 11. Comparison Between Traditional Models and the LKDF Architecture

Evaluating a test architecture requires mapping its trade-offs against conventional approaches. The comparison below contrasts the design intent of LKDF with common characteristics of unstructured, script-based suites. Script-based automation is not necessarily unstructured: the left column describes a common pattern, not every script-based suite. The comparison is qualitative: actual results depend on the implementation being compared, the system under test, and the context, and they are not measured here (ADR-007).

### 11.1 Technical Comparison Matrix

| Engineering Dimension | Unstructured Script-Based Suites (Common Pattern) | Structured LKDF Approach |
| --- | --- | --- |
| **Coupling Level** | **Often high:** data, business flows, and technical selectors frequently share the same file and scope. | **Lower by design:** responsibilities are separated into four layers. `FLOW` still depends directly on concrete `POM` modules (ADR-002), so changes to the operations `POM` exposes can reach `FLOW`. |
| **Modularity & Reuse** | **Often low:** often contains procedural code, with steps and journeys duplicated across scripts. | **Designed for reuse:** `FLOW` keywords and journeys can be reused by many scenarios. |
| **Maintenance Complexity** | **Often high (domino effect):** a change to the UI or to a calculation rule may require edits across many test files. | **Expected to be lower:** each kind of change has a primary location (Section 9); some changes still reach more than one layer. |
| **Data Management** | **Often coupled:** test data is frequently hardcoded in the body of the scripts. | **Separated:** `TEST` selects data from datasets with documented contracts; each data variation still has a cost (ADR-004). |
| **Stability (Flakiness)** | **Often hard to diagnose:** when waits, selectors, and assertions are mixed, the cause of a failure is hard to locate. | **Easier to classify:** technical synchronization (`POM`) is separated from functional assertions (`FLOW`). This does not eliminate flakiness (ADR-007). |
| **Design Philosophy** | **Often empirical:** may prioritize the initial delivery of individual scripts over long-term architectural consistency. | **Architecture-oriented:** based on separation of concerns and documented decisions (ADRs); inspired by Clean Architecture without claiming conformance with it (ADR-002). |

### 11.2 The Impact on the Lifecycle Cost Curve (SDLC)

Over time, the differences between the two approaches are expected to show in maintenance cost and delivery speed:

1. **In unstructured script-based suites:** maintenance cost tends to grow with duplication. Teams can reach a point where most of their effort goes into fixing broken scripts rather than expanding coverage.
2. **In LKDF-based automation:** the initial investment in design and scaffolding is intended to make the cost of evolution more predictable. Adding test variants becomes mostly a data activity, although data still has a cost (ADR-004), which can free engineers for higher-value work. These are expected effects; whether they occur must be measured (Section 13.3).

---

## 12. Limitations, Trade-offs, and Implementation Challenges

No software architecture is a silver bullet; every architectural choice involves trade-offs. For LKDF to deliver its intended benefits, such as more predictable maintenance and localized change, the organization must be aware of its limitations and of the operational challenges of adopting it.

### 12.1 Steep Initial Learning Curve

Script-based automation has a low entry barrier, allowing beginners or manual test analysts to write functional automations quickly. LKDF requires more software engineering maturity.

* **Technical prerequisites:** engineers need to understand layered design and separation of concerns, the responsibilities and boundaries of each layer, and the design patterns used by the implementation (for example, *Facade* or *Adapter*). LKDF does not require dependency injection or inversion of control; they are needed only when a project explicitly introduces abstractions between `FLOW` and `POM` (ADR-002).
* **Impact on onboarding:** the time a new team member needs to understand the layers and work within their boundaries is higher than with conventional frameworks, which calls for structured mentoring and pair programming.

### 12.2 Initial Code Overhead (Boilerplate Code)

For very simple scenarios, early-stage products (MVPs), or applications with short lifecycles, LKDF can add disproportionate engineering overhead.

* **Minimum initialization effort:** a single simple test case requires files or modules in four layers (`TEST`, `SCENARIO`, `FLOW`, and `POM`). If the application under test is small and rarely changes, the cost of designing and connecting these layers may outweigh the benefit of the separation.
* **Applicability recommendation:** LKDF is best suited to long-lived products, critical systems, and suites expected to grow. For throwaway automation or very short-lived tests, its overhead may not pay off.

### 12.3 Risk of Degradation due to Discipline Decline (Architectural Erosion)

The main risk to a layered architecture is the loss of technical discipline over time. Under tight deadlines, teams may be more likely to bypass design boundaries, especially when architectural rules are not consistently reviewed.

* **Concept leakage:** engineers may embed business assertions in `POM` "to save time" or place hardcoded values in `SCENARIO`.
* **Breach of the dependency rules:** small violations, such as letting an upper layer access technical primitives directly or making one operation's `FLOW` depend on another operation's `FLOW`, reintroduce the coupling the layers are meant to prevent and weaken the change localization described in Section 9.

### 12.4 Verifying the Architectural Rules

Because of the risk of erosion, the architectural rules need to be verified. Verification can be manual (code review against the responsibility matrix and the review questions in Section 7.2), automated, or combined, depending on the language, structure, and maturity of the project (ADR-006). Automation is recommended when its benefit justifies the cost of implementing and maintaining it; it is not a requirement for applying LKDF.

* **Automated checks:** static dependency analysis tools, such as `import-linter` in the Python ecosystem or ArchUnit in the Java ecosystem, can encode part of the layer rules and run in a CI pipeline. When a project adopts one, it should document the tool, version, configuration, rules covered, command, and its actual CI integration (ADR-006, item 4).
* **Current state of the reference repository:** the rules are verified by review; no static dependency check or CI gate is configured (see the [README](README.md), §4.2).

The existence of architectural rules does not show that they are respected. The architecture defines responsibilities and boundaries; the implementation and the evidence from its verification show how far those boundaries are kept.

---

## 13. Expected Benefits and Return on Investment

The benefits below are expected effects of the architecture: hypotheses, not measured results. Whether they occur depends on the implementation, the system under test, the environment, the data, and how consistently the layer boundaries are kept (Section 9.2). Section 13.3 lists indicators that can be used to measure them (ADR-007).

### 13.1 Technical and Operational Benefits

* **Easier diagnosis of instability:** separating technical synchronization (`POM`) from functional assertions (`FLOW`) is intended to make it easier to tell technical failures from functional ones and to reduce some causes of instability. It does not eliminate flakiness (ADR-007, item 2).
* **Reuse:** `FLOW` keywords and journeys are designed to be reused by multiple scenarios, turning part of test engineering from replication into composition.
* **Maintenance effort:** when a visual element changes, the change is expected to concentrate in `POM`; when a business rule changes, in `FLOW`. Changes to the operations `POM` exposes, or to schemas, can reach more than one layer.
* **Tool migration:** when the automation engine changes (for example, from Selenium to Playwright), the four responsibilities are intended to remain recognizable, and part of the investment in data, journeys, and logic can be preserved. Implementations and interfaces may still change in every layer.

### 13.2 Business Impact and Return on Investment (ROI)

* **Total Cost of Ownership (TCO):** less duplication and more localized changes are expected to reduce long-term maintenance cost compared with an unstructured suite. The size of any reduction depends on the context and must be measured.
* **Delivery speed:** more reliable pipelines can reduce delays caused by automation instability. Pipeline stability also depends on causes outside the architecture, such as the environment and the system under test.
* **Team capacity:** senior engineers can focus on evolving `FLOW` and `POM`, while contributors with less programming experience can add data variants within documented dataset contracts. Those variants still need review and maintenance (ADR-004).

### 13.3 Metrics for Measuring the Expected Benefits

The matrix below lists indicators that can provide evidence for, or against, each expected benefit. It contains no expected values: results must be reported with their context, baseline, period, and limitations (ADR-007).

| Expected Benefit | Indicator | Measurement Method or Source |
| --- | --- | --- |
| Fewer intermittent failures | Instability rate: reruns needed / total executions, with an operational definition of instability | CI execution history over a defined period |
| Faster diagnosis and repair | Time to diagnose and resolve automation failures | Failure and fix records, from the failed execution to the fix |
| Lower maintenance effort | Effort recorded per change in the system under test | Effort records per change |
| More localized impact of changes | Number of files changed per change, classified by layer (an indirect indicator of how far a change spreads, not a measure of effort) | Version control history |
| Reuse instead of duplication | Reuse of keywords and adapters; amount of duplicated logic | Static analysis of the suite |
| Faster growth of coverage | Time to add a new scenario and a new data variation | Time records per change |
| Better failure classification | Failure rate attributed to environment, data, synchronization, and product, separately | Triage records of failed executions |

---

## 14. Normative and Bibliographical References

1. **ISO/IEC/IEEE 29148:2018** - *Systems and software engineering — Life cycle processes — Requirements engineering*. International Organization for Standardization (ISO), Geneva, Switzerland.
2. **ISO/IEC 25010:2023** - *Systems and software engineering — Systems and software Quality Requirements and Evaluation (SQuaRE) — Product quality model*. International Organization for Standardization (ISO), Geneva, Switzerland.
3. MARTIN, Robert C. **Clean Architecture: A Craftsman's Guide to Software Structure and Design**. Prentice Hall, 2017.
4. EVANS, Eric. **Domain-Driven Design: Tackling Complexity in the Heart of Software**. Addison-Wesley, 2003.
5. GAMMA, Erich; HELM, Richard; JOHNSON, Ralph; VLISSIDES, John. **Design Patterns: Elements of Reusable Object-Oriented Software**. Addison-Wesley, 1994.
6. INTERNATIONAL SOFTWARE TESTING QUALIFICATIONS BOARD (ISTQB). **Certified Tester Advanced Level – Test Automation Engineering Syllabus**. Version 2.0, 3 May 2024. ISTQB.
7. FOWLER, Martin. **Page Object**. 10 September 2013. Available at: <https://martinfowler.com/bliki/PageObject.html>.
8. DIJKSTRA, Edsger W. **On the role of scientific thought** (EWD 447). 30 August 1974. E. W. Dijkstra Archive. Available at: <https://www.cs.utexas.edu/~EWD/transcriptions/EWD04xx/EWD447.html>.

---

## 15. General Conclusion

The **Layered Keyword-Driven Framework (LKDF)** proposes treating test code with the same rigor, design patterns, and discipline applied to production software, rather than as a volatile byproduct.

It establishes explicit boundaries between data (`TEST`), structure (`SCENARIO`), logic (`FLOW`), and technical interaction (`POM`), with a downward dependency direction between layers and documented architectural decisions (ADRs). These boundaries are designed to localize the impact of changes, to support reuse and traceability, and to make the growth of maintenance effort more predictable.

These are expected benefits, not guarantees. Their realization depends on the implementation, on how consistently the boundaries are maintained and verified, and on the context of each project. Whether these benefits occur must be demonstrated through measurement (Section 13.3). The architecture defines the responsibilities and boundaries; the implementation and the evidence of its verification show how far those boundaries are respected.

---

## Author

**Eduardo Felizardo Cândido**  
Senior QA Automation Engineer | Software Architecture in Test Systems   
São Paulo, Brazil
