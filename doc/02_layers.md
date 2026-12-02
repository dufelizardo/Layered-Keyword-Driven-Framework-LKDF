# 02 — The Four Layers, In Real Code

[`README.md`](../README.md) §1.0 and §2.0 define the four layers and their Responsibility Assignment Matrix in the abstract; [`agent/ARCHITECTURE.md`](../agent/ARCHITECTURE.md) §1 shows them worked out for a fictional "Widget" resource. This page does the same walk-through, but every excerpt below is pulled from a real, committed file in this repo's `petstore_api_v_2` example — the `GET /pet/{petId}` operation (`US-008`). The excerpts show the implementation structure, not evidence of a passing execution: in the recorded runs against the live server, `CT-002` expected HTTP `400` (the documented status for a non-numeric id) and the server returned `404`, as recorded in finding 4 of the example's `KNOWN_ISSUES.md`. If a claim doesn't match the file it quotes, the file wins.

The four files are presented in functional execution order (`TEST → SCENARIO → FLOW → POM`). This is distinct from the bottom-up implementation order (`POM → FLOW → SCENARIO → TEST`) and from source-code import/dependency rules. The actual imports must be checked in the implementation; the runtime sequence alone does not define them:

- POM: `exemples/exemple_robot_framework/petstore_api_v_2/src/pom/pet/get_pet_by_id/get_pet_by_id_pom.resource`
- FLOW: `exemples/exemple_robot_framework/petstore_api_v_2/src/flow/pet/get_pet_by_id/get_pet_by_id_flow.resource`
- SCENARIO: `exemples/exemple_robot_framework/petstore_api_v_2/src/scenario/pet/get_pet_by_id/get_pet_by_id_scenario.resource`
- TEST: `exemples/exemple_robot_framework/petstore_api_v_2/test/pet/get_pet_by_id/US-008.robot`

## POM

From README §2.0's matrix: **Single Responsibility** — "Abstract and isolate technical infrastructure." **Admissible Change Trigger** — "UI layout refactoring, altered IDs or locators, endpoint or protocol changes, or the technical side of API contract changes (request construction, transport)." **Architectural Restrictions** — "Cross-cutting business rules, functional/acceptance assertions, domain validations, or logical routing based on business meaning."

```robotframework
GET Get Pet By Id
    [Documentation]    Sends a GET request to fetch a pet by its id and returns the response.
    [Arguments]    ${pet_id}
    Get Petstore V2 Session

    ${response}=    GET On Session
    ...    petstore_v2_session
    ...    ${BASE_URL}${ENDPOINT}/${pet_id}
    ...    expected_status=ANY

    Log    ${response.status_code}
    Log    ${response.text}

    RETURN    ${response}
```

Notice there is no `Should Be Equal` anywhere, only a raw call and `RETURN`. `expected_status=ANY` is doing real architectural work here, not just being permissive: it tells `RequestsLibrary` not to raise on a non-2xx code, because deciding whether a given status is "success" or "failure" is not this layer's job. The keyword's only opinions are technical — which session to use, which URL to hit, which HTTP verb — exactly the set of things that change when the API's infrastructure changes, and nothing else.

## FLOW

**Single Responsibility** — "Process domain logic and own functional assertions." **Admissible Change Trigger** — "Evolving business logic, calculations, or functional criteria." **Architectural Restrictions** — "UI selectors (XPath/CSS), raw URLs, or direct interaction with driver engines or network/database clients."

```robotframework
GET Get Pet By Id - Status Code 200
    [Arguments]    ${seed_payload}
    ${pet_id}=    Seed A Pet For Lookup    ${seed_payload}
    ${response}=    Call GET Get Pet By Id    ${pet_id}
    Should Be Equal As Integers    ${response.status_code}    200
    Validate Object Schema    ${response.json()}    ${PET_SCHEMA}

    RETURN    ${response}
```

FLOW orchestrates the technical operations and owns the functional assertions and business criteria. These validations belong here when they express the expected behavior of the requirement; technical checks that merely expose transport or runner state are a separate concern. The example also shows: `GET Get Pet By Id - Status Code 200` seeds a fresh pet from the payload TEST supplies (via `Seed A Pet For Lookup`, a call into the `add_pet` FLOW — see the note below), while `GET Get Pet By Id - Status Code 400` and `GET Get Pet By Id - Status Code 404` use the malformed and the nonexistent id TEST supplies. FLOW owns the functional decisions and validations (ADR-003) and uses only the data it receives (ADR-004); the seeding step is also covered by the note on ADR-009 (Accepted) below. Architecturally, TEST is responsible for selecting and supplying the case data (ADR-004); SCENARIO receives and forwards it; FLOW owns functional orchestration and validations (ADR-003); and POM performs technical interaction. The current implementation's remaining deviation, cross-operation composition, is described in the note below. TEST should not contain business decision logic, but it may select and parameterize data. Finally, `Pet - Get By Id - GET - By HTTP Status Code` is the dispatcher: it routes on the literal `${meuHTTP}` value to the matching per-scenario keyword above, per the "dispatch by status code, unless one status code covers multiple business outcomes" pattern in `agent/ARCHITECTURE.md` §5 — this operation has no status-collision, so it dispatches directly on the code.

> **Precondition from another operation — current implementation versus accepted target (ADR-009, Accepted).**
> - **Current implementation (`petstore_api_v_2`):** the excerpt above is the code as it exists in the repository. `GET Get Pet By Id - Status Code 200` creates its own pet, from the seed payload TEST supplies, through `Seed A Pet For Lookup`, a call into the `add_pet` FLOW, because the shared demo server can't be relied on to keep a fixed id.
> - **Target architecture:** ADR-009 (Accepted) places such a precondition in SCENARIO — call the create-operation's FLOW (which validates the creation and returns the id) and forward the id to this FLOW — so that one operation's FLOW does not depend directly on the FLOW of another, distinct operation. The excerpt above does not follow this decision; it records the current implementation.
> - **Migration:** not carried out. Moving the precondition from the eight affected FLOWs to their SCENARIOs will be proposed and reviewed separately; this excerpt will be updated only together with the code. See `doc/05_patterns.md`, "Seed-data pattern".

## SCENARIO

**Single Responsibility** — "Compose the macro-level functional journey." **Admissible Change Trigger** — "Modifications to the system's macro user experience workflows." **Architectural Restrictions** — "Hardcoded business data, business decisions, assertions implemented in SCENARIO itself, exception handling that changes the functional outcome or bypasses FLOW, or direct calls to POM."

```robotframework
PET - GET BY ID - GET
    [Documentation]    Test scenario for fetching a pet by id (GET /pet/{petId}) on the Swagger Petstore v2 API.
    [Arguments]    ${meuPetData}    ${meuHTTP}
    Pet - Get By Id - GET - By HTTP Status Code    ${meuPetData}    ${meuHTTP}
```

SCENARIO composes the functional journey and forwards `${meuPetData}` and `${meuHTTP}` to FLOW. The example uses a concise forwarding keyword; this is an implementation choice, not a requirement that every SCENARIO be a one-line pass-through. SCENARIO does not make business decisions or perform functional assertions. Under ADR-009 (Accepted), SCENARIO also composes a precondition created by another operation (see the note under FLOW above); the one-line keyword shown here is the current implementation, which does not follow that decision yet. This is also the keyword name `doc/03_constraints.md`'s Constraint 5 exists to protect: `PET - GET BY ID - GET` is deliberately phrased nothing like the POM keyword `GET Get Pet By Id` it eventually reaches, so Robot Framework's case/whitespace-insensitive name resolution never collides the two.

## TEST

**Single Responsibility** — "Declare and parameterize test cases and their data variants." **Admissible Change Trigger** — "Appending data variations, new profiles, or environment keys." **Architectural Restrictions** — "Functional decision logic, acceptance/business assertions, or technical selectors."

```robotframework
CT-001 - US-008: Validate GET Get Pet By Id - HTTP 200 OK
    [Documentation]    Test case to validate the GET pet by id endpoint with HTTP 200 OK response.
    [Tags]    GET    GetPetById    HTTP200
    PET - GET BY ID - GET    ${get_pet_by_id_seed_pet}    200

CT-002 - US-008: Validate GET Get Pet By Id - HTTP 400 BAD REQUEST
    [Documentation]    Test case to validate the GET pet by id endpoint with HTTP 400 BAD REQUEST response.
    [Tags]    GET    GetPetById    HTTP400
    PET - GET BY ID - GET    ${get_pet_by_id_invalid_id_400}    400
```

TEST declares the case, selects/provides its data, and starts execution through SCENARIO. Parameterization is allowed; the restriction is against embedding functional decisions and acceptance assertions in TEST. The exact data source and runner mechanics are implementation-specific.

## Layer equivalence across tools

The same four responsibilities, same operation shape, realized in the Playwright/TypeScript ViaCEP port (`GET /ws/{cep}/json/`, `US-025`):

```typescript
// POM — src/pom/cep/getCepByCode.pom.ts
export async function getCepByCode(session: APIRequestContext, cep: string): Promise<APIResponse> {
    return session.get(`/ws/${cep}/json/`);
}
```

```typescript
// FLOW — src/flow/cep/getCepByCode.flow.ts
export async function getCepByCodeFound(
    session: APIRequestContext,
    cep: string,
): Promise<APIResponse> {
    const response = await callGetCepByCode(session, cep);
    expect(response.status()).toBe(200);
    validateObjectSchema(await response.json(), ADDRESS_SCHEMA);
    return response;
}
```

```typescript
// SCENARIO — src/scenario/cep/getCepByCode.scenario.ts
export async function cepGetByCode(
    session: APIRequestContext,
    scenario: GetCepByCodeScenario,
    cep?: string,
): Promise<APIResponse> {
    return getCepByCodeByScenario(session, scenario, cep);
}
```

```typescript
// TEST — tests/cep/US-025-get-cep-by-code.spec.ts
test('CT-001: Found', async ({ viacepSession }) => {
    await cepGetByCode(viacepSession, 'found', GET_CEP_BY_CODE_FOUND);
});
```

The responsibilities correspond to those in the Robot Framework version: POM encapsulates technical interaction, FLOW orchestrates and owns functional validations, SCENARIO composes the journey and forwards data, and TEST declares the case and supplies its inputs. The implementation details and interfaces differ; portability preserves responsibilities, not identical syntax or code: `.resource` files become `.ts` modules, `Resource` imports become ES `import`s, and Robot's free-form `${meuHTTP}` string becomes a compile-checked `GetCepByCodeScenario` union type. The ViaCEP Playwright example's own README documents this mapping in a table (layer-by-layer, Robot path vs. TypeScript path) and explains the two deliberate adaptations — dropping the `resource/config/{driven,schema}` aggregator pair (a workaround for Robot's flat global namespace that TypeScript's module imports don't need) and using a union type for the dispatch key instead of a free string. For the general principle of adapting LKDF to a different tool, see `agent/ARCHITECTURE.md` §6 rather than re-deriving it here.


## LOCATORS — UI locators within POM

For UI implementations, LOCATORS is an organizational structure subordinate to POM. It is not a fifth LKDF layer. It groups the selectors or locator definitions used by POM to identify interface elements.

```text
TEST → SCENARIO → FLOW → POM
                         └── LOCATORS
```

POM is the only architectural component that should consume LOCATORS directly. TEST, SCENARIO, and FLOW must not import or access locator definitions. This keeps UI-specific selectors encapsulated behind the technical interaction exposed by POM.

LOCATORS applies when the adapter interacts with a user interface. API, database, messaging, and other non-UI implementations do not need to create an empty LOCATORS structure or adopt UI locator concepts. File names, selector formats, and directory details remain adapter/tool-specific, while the responsibility boundary is architectural.

See [ADR-008](adr/ADR-008-locators-as-pom-substructure.md) for the decision and [ADR-005](adr/ADR-005-technical-adapters-and-pom-scope.md) for the broader scope of POM.
