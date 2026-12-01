# 04 — Runtime Execution Model, Traced Through Real Code

[`README.md`](../README.md) §5.0 presents a five-stage runtime model. The stages describe responsibilities and do not prescribe runner-specific memory behavior. Quoting README §5.1:

> 1. **Test declaration and data selection (`TEST`):** TEST declares the case, selects or provides the required dataset/configuration, and starts execution. The runtime and memory behavior depend on the test runner and are not prescribed by LKDF.
> 2. **Journey composition (`SCENARIO`):** SCENARIO composes the functional journey, receives the selected data, and forwards the required values to FLOW. It does not make business decisions or own functional assertions.
> 3. **Functional orchestration and validation (`FLOW`):** FLOW prepares and orchestrates the operation with the data it receives, makes the functional decisions required by the case, invokes POM operations, and evaluates functional/business criteria. FLOW does not merely prepare assertions; it owns and executes the applicable functional validations.
> 4. **Technical interaction (`POM`):** POM encapsulates the technical interaction with the SUT, such as UI, API, database, or protocol-specific operations. For UI implementations, LOCATORS is an organizational structure subordinate to POM, not a fifth architectural layer. POM alone consumes LOCATORS; TEST, SCENARIO, and FLOW must not access locator definitions directly. LOCATORS is not required for non-UI implementations.
> 5. **SUT response and result propagation:** The SUT is the external system affected by the interaction, not an additional LKDF layer. Technical results return through POM to FLOW for interpretation and functional validation; SCENARIO maintains journey composition, and TEST receives the runner's final outcome.

Below is that same lifecycle, traced through one real, complete request/response trip: the `GET /pet/{petId}` operation (`US-008`) in `petstore_api_v_2`, against the live Swagger Petstore v2 server. Same four files as `doc/02_layers.md`.

## 1. Test Declaration & Data Selection (TEST phase)

In `exemples/exemple_robot_framework/petstore_api_v_2/test/pet/get_pet_by_id/US-008.robot`, `CT-001` calls the SCENARIO keyword with the selected dataset and the expected status, and nothing else:

```robotframework
PET - GET BY ID - GET    ${get_pet_by_id_seed_pet}    200
```

At this point TEST selects/provides the values for the case. The exact storage and memory allocation are Robot Framework runner details, not an LKDF architectural guarantee. `${get_pet_by_id_seed_pet}` (the payload of the pet to create), `200`, and the referenced variables are inputs; technical resources such as sessions and clients are managed separately from test datasets.

In this example, TEST provides every value the case uses: the payload of the pet to create (`${get_pet_by_id_seed_pet}`, defined in `src/resource/data_driven/pet/pet_driven.resource`) and the expected status `200`. FLOW only uses what it receives (ADR-004).

## 2. Journey Composition (SCENARIO phase)

`exemples/exemple_robot_framework/petstore_api_v_2/src/scenario/pet/get_pet_by_id/get_pet_by_id_scenario.resource` receives that call as `${meuPetData}` and `${meuHTTP}`, and does exactly one thing with them:

```robotframework
PET - GET BY ID - GET
    [Arguments]    ${meuPetData}    ${meuHTTP}
    Pet - Get By Id - GET - By HTTP Status Code    ${meuPetData}    ${meuHTTP}
```

SCENARIO receives and forwards the values required by FLOW. This example keeps the keyword concise, but the architectural responsibility is journey composition and data forwarding—not a universal requirement for a pure pass-through implementation. Under the target architecture proposed in ADR-009 (status Proposed, not yet accepted), a journey that needs a resource created by another operation would be composed here as well; the current `get_pet_by_id` SCENARIO does not do so — see §3.

## 3. Functional Orchestration & Validation (FLOW phase)

`exemples/exemple_robot_framework/petstore_api_v_2/src/flow/pet/get_pet_by_id/get_pet_by_id_flow.resource` is where the dataset stops being inert. The dispatcher keyword, `Pet - Get By Id - GET - By HTTP Status Code`, routes on `${meuHTTP}`:

```robotframework
IF    '${meuHTTP}' == '200'
    GET Get Pet By Id - Status Code 200    ${meuPetData}
ELSE IF    '${meuHTTP}' == '400'
    GET Get Pet By Id - Status Code 400    ${meuPetData}
ELSE IF    '${meuHTTP}' == '404'
    GET Get Pet By Id - Status Code 404    ${meuPetData}
ELSE
    Fail    HTTP status code '${meuHTTP}' is not supported for Get Pet By Id test scenario.
END
```

and the per-scenario keyword it lands on, `GET Get Pet By Id - Status Code 200`, seeds a fresh pet from the payload TEST provided, then, once the POM call returns, evaluates the result:

```robotframework
Should Be Equal As Integers    ${response.status_code}    200
Validate Object Schema    ${response.json()}    ${PET_SCHEMA}
```

FLOW is responsible for functional orchestration and the applicable functional assertions. Technical checks may expose status or transport information, but FLOW interprets the result against the case's functional criteria.

The seeding step above is the current implementation: this FLOW creates the pet itself, from the payload TEST provided, by calling the `add_pet` FLOW. ADR-009 (status Proposed, not yet accepted) proposes moving that composition to SCENARIO, with this FLOW keyword receiving the pet id. That migration has not been carried out; it will be proposed and reviewed separately (see `doc/05_patterns.md`, "Seed-data pattern").

## 4. Technical Interaction (POM phase)

The FLOW keyword's `Call GET Get Pet By Id` forwards into `exemples/exemple_robot_framework/petstore_api_v_2/src/pom/pet/get_pet_by_id/get_pet_by_id_pom.resource`, whose `GET Get Pet By Id` keyword issues the actual command:

```robotframework
${response}=    GET On Session
...    petstore_v2_session
...    ${BASE_URL}${ENDPOINT}/${pet_id}
...    expected_status=ANY
```

`GET On Session` is the technical HTTP operation encapsulated by POM. POM may perform the technical work needed to execute and return the response, but it does not decide whether the response satisfies a functional requirement.

## 5. SUT Response & Result Propagation

`GET On Session` actually leaves the process: it is a live HTTP call to `https://petstore.swagger.io/v2/pet/{petId}`, the real Swagger Petstore v2 demo server. The server's response—status code and JSON body—is the external SUT result. POM returns the technical response; FLOW interprets and validates it against functional criteria; SCENARIO maintains the journey composition; and the test runner reports the final outcome to TEST.

## Why this matters operationally

This 5-stage model is exactly why the "no layer may skip a level" rule (README §4.1 rule 1, elaborated in `doc/03_constraints.md`) is not a style preference. If SCENARIO called POM directly and bypassed FLOW, the intended functional orchestration and validation could be omitted. The technical request might still execute and the SUT might respond, but the response would not necessarily be evaluated against the required functional criteria. The result could be an incomplete or falsely positive test depending on the runner and remaining checks; bypassing FLOW therefore creates a concrete validation risk.


## LOCATORS within the POM boundary

In UI automation, POM owns the technical interaction with the interface and consumes the locator definitions organized under LOCATORS. The dependency remains inside the POM responsibility:

```text
FLOW → POM → LOCATORS
```

FLOW invokes POM operations; it does not select elements or read locator files. SCENARIO and TEST likewise remain unaware of locator organization. This is an architectural boundary, not a mandate for one universal directory layout or selector format. The concrete organization follows the UI adapter and tool.

For API, database, messaging, and other non-UI adapters, LOCATORS is not applicable and must not be introduced as an artificial requirement. See [ADR-008](adr/ADR-008-locators-as-pom-substructure.md).
