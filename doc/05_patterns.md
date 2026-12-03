# 05 — Implementation Patterns (as used in this repository's public examples)

[`agent/ARCHITECTURE.md`](../agent/ARCHITECTURE.md) §5 lists these patterns in portable, tool-agnostic form, for reuse in any project. This page is the repo-specific companion: it names the actual files in this repository's public examples (`petstore_api_v_2`, `petstore_api_v_3_1`, `viacep` Robot Framework, `viacep` Playwright, and the UI example `adopet_ui`), quotes short excerpts, and notes which example demonstrates which pattern. It doesn't restate the architectural rules themselves — see [`README.md`](../README.md) and [`doc/03_constraints.md`](03_constraints.md) for those.

## Common session/auth resource

Robot Framework examples in this repository use a `pom/common/*.resource` file for shared session/bootstrap concerns. This is an observed pattern, not a requirement that every LKDF implementation must contain exactly one such file; resource organization and lifecycle depend on the tool and project. `petstore_api_v_2`'s is `exemples/exemple_robot_framework/petstore_api_v_2/src/pom/common/petstore_v2_common.resource`:

```robotframework
*** Keywords ***
Get Petstore V2 Session
    [Documentation]    Creates (or reuses) the shared RequestsLibrary session for the Petstore v2 API.
    Create Session    petstore_v2_session    ${HOST_URL}    verify=${TLS_VERIFY}
```

`${TLS_VERIFY}` is defined in the same file as `${True}`, so TLS certificates are verified by default. It is passed explicitly because RequestsLibrary's own `Create Session` default is `verify=False`. On a network that intercepts TLS, a CA bundle path can be supplied with `--variable TLS_VERIFY:<path/to/ca-bundle.pem>` instead of disabling verification.

In the Robot Framework API examples (`petstore_api_v_2`, `petstore_api_v_3_1`, `viacep`), every POM keyword calls this one keyword to obtain its session rather than hardcoding `Create Session` itself. The other examples provision their technical resource differently: the Playwright `viacep` example receives the `APIRequestContext` from a test fixture, and the UI example `adopet_ui` opens its browser through a documented `Suite Setup` (ADR-001); see their READMEs. Where an API requires an auth header, the same file is where a header-builder keyword belongs — none of the public examples need one, since Petstore v2/v3.1, ViaCEP, and the AdoPet landing page are unauthenticated for the operations covered here. When authentication is needed, credentials must not be hardcoded in versioned examples. The source should follow the target project's infrastructure and approved secrets/configuration mechanism; environment variables are one possible option, not a universal empty-default requirement.

## Shallow schema validation

`exemples/exemple_robot_framework/petstore_api_v_2/src/flow/common/schema_validation_flow.resource` holds a generic `Validate Object Schema` keyword. Each Robot Framework API example (`petstore_api_v_2`, `petstore_api_v_3_1`, `viacep`) has its own copy of this file, imported by the FLOW resources that validate response bodies; FLOW resources that do not validate a body do not import it:

```robotframework
Validate Object Schema
    [Documentation]    Validates that ${data} is a JSON object satisfying ${schema}: every key listed in
    ...    schema['required'] is present, every key present in schema['types'] has the expected Python type,
    ...    and every key present in schema['enums'] has a value inside its allowed list.
    [Arguments]    ${data}    ${schema}
    Should Be True    isinstance($data, dict)    msg=Response body is not a JSON object: ${data}
    ${errors}=    Evaluate
    ...    [m for m in (['missing required field: ' + f for f in $schema['required'] if f not in $data] + ...)]
    Should Be Empty    ${errors}    msg=Schema validation failed: ${errors}
```

This validator checks `required`, `types`, and `enums` at the **top level only**. That depth is a choice made for these examples, not a general LKDF requirement. A project should validate nested structures when its functional criteria and data contracts require it. The same file carries siblings for the other response shapes Petstore actually returns (`Validate Array Schema`, `Validate Map Of Integers`, `Validate Non Empty String`) — same shallow philosophy.

## Dispatch by status code vs. by scenario name

The default in this repo is to dispatch on the literal HTTP status code. `petstore_api_v_2`'s `get_pet_by_id_flow.resource` does this in `Pet - Get By Id - GET - By HTTP Status Code`:

```robotframework
Pet - Get By Id - GET - By HTTP Status Code
    [Arguments]    ${meuPetId}    ${meuHTTP}
    IF    '${meuHTTP}' == '200'
        GET Get Pet By Id - Status Code 200    ${meuPetId}
    ELSE IF    '${meuHTTP}' == '400'
        GET Get Pet By Id - Status Code 400    ${meuPetId}
    ELSE IF    '${meuHTTP}' == '404'
        GET Get Pet By Id - Status Code 404    ${meuPetId}
    ELSE
        Fail    HTTP status code '${meuHTTP}' is not supported for Get Pet By Id test scenario.
    END
```

`viacep` cannot do this: both of its endpoints return `200` for a valid-but-unassigned/no-match lookup as well as for a real hit — only the response *body* differs. Its dispatcher, `Cep - Get By Code - By Scenario` in `exemples/exemple_robot_framework/viacep/src/flow/cep/get_cep_by_code/get_cep_by_code_flow.resource`, routes on a scenario-name string (`found` / `not_found` / `invalid_format`) instead:

```robotframework
Cep - Get By Code - By Scenario
    [Arguments]    ${cep}    ${scenario}
    IF    '${scenario}' == 'found'
        GET Get Cep By Code - Found    ${cep}
    ELSE IF    '${scenario}' == 'not_found'
        GET Get Cep By Code - Not Found    ${cep}
    ELSE IF    '${scenario}' == 'invalid_format'
        GET Get Cep By Code - Invalid Format    ${cep}
    ELSE
        Fail    Scenario '${scenario}' is not supported for Get Cep By Code test scenario.
    END
```

The real HTTP status is still asserted *inside* each per-scenario keyword either way (`GET Get Cep By Code - Not Found` asserts `200`, `GET Get Cep By Code - Invalid Format` asserts `400`); only the *routing key* changed. `viacep`'s own README explains why: since "not found" isn't a distinct HTTP status on this API, a status-code dispatcher couldn't tell `found` from `not_found` apart. The pattern shown here selects a dispatch key that can distinguish the outcomes defined by the API contract and the test case. HTTP status is suitable when it uniquely identifies the expected outcome; a scenario name or another explicit discriminator may be appropriate when the same status covers multiple business outcomes.

## Seed-data pattern

A case that reads, updates or deletes an existing resource needs a reference to it that is valid right now — an id, or another identifier such as a username. When the target is a shared server whose data isn't under the project's control (as with `petstore_api_v_2`'s public demo instance), a hardcoded reference could vanish at any time, so the case creates the resource first.

### Following ADR-009: pet and store operations, and the `find_by_tags` pilot

ADR-009 (Accepted) decides that SCENARIO composes the journey: it calls the create-operation's FLOW with the seed payload TEST provides, receives the created id, and forwards it to the read/update/delete FLOW. Each FLOW performs only its own operation and validations; the create-operation's FLOW validates that the creation succeeded before returning the id. In `petstore_api_v_2`, the pet operations that need an existing pet (`get_pet_by_id`, `delete_pet`, `update_pet_with_form`) and the `find_by_tags` pilot (US-007 CT-001) follow this decision. `get_pet_by_id` does it with:

```robotframework
# get_pet_by_id_scenario.resource
PET - GET BY ID - GET - EXISTING PET
    [Arguments]    ${meuSeedPet}    ${meuHTTP}
    ${pet_id}=    POST Add Pet - Create For Precondition    ${meuSeedPet}
    Pet - Get By Id - GET - By HTTP Status Code    ${pet_id}    ${meuHTTP}

# add_pet_flow.resource
POST Add Pet - Create For Precondition
    [Arguments]    ${payload}
    ${response}=    POST Add Pet - Status Code 200    ${payload}
    ${body}=    Set Variable    ${response.json()}
    Should Be True    type($body.get('id')) is int and $body.get('id') > 0
    ...    msg=Precondition failed: the created Pet has no positive integer id: ${body}
    RETURN    ${body}[id]
```

TEST supplies the seed payload (`${get_pet_by_id_seed_pet}` in `pet_driven.resource`) and the expected status; the FLOW dispatcher receives the id and the status, and `GET Get Pet By Id - Status Code 200` performs only the lookup. `delete_pet` has the same shape. In `update_pet_with_form`, both cases (`200` and `405`) need an existing pet, so its only SCENARIO keyword composes the precondition before calling the dispatcher. The precondition returns only a positive integer id; a valid id does not prove that no other client received the same id on the shared server (see the example's `KNOWN_ISSUES.md`). No regressions attributable to the migration were observed in the post-migration execution (2026-12-02). The results were assessed against the historical baseline, with differences in server state and execution timing taken into account.

The pilot, `find_by_tags_scenario.resource`, composes the `200` journey the same way: `PET - FIND BY TAGS - GET - EXISTING PET` creates the Pet TEST provided, which carries a tag generated for the suite with a random suffix, and then calls `GET Find Pets By Tags - Status Code 200` with that tag and the returned id; the find FLOW asserts that the created Pet is returned. The pilot was initially blocked by the endpoint-variable collision described in `doc/03_constraints.md`, Constraint 7. After the endpoint variables were renamed under Constraint 7, the first subsequent live execution passed: the Pet created by the test was returned by the tag query. The Pets these cases create are not deleted afterwards.

The store operations that need an existing order (`get_order_by_id`, `delete_order`) follow the same decision. Their SCENARIOs place the order TEST provided through `POST Place Order - Create For Precondition` and forward the returned id to the operation's FLOW. `Order` has no tags, so the ownership marker is the order's `petId`: before deleting an order it placed, a journey reads it back and requires the same id and `petId` (`GET Get Order By Id - Confirm Ownership`). The check is not atomic with the deletion. The `404` journey of `delete_order` repeats a DELETE on an id it already deleted; because the server can give a deleted id to a new order before that DELETE arrives, and no check can prevent it, US-014 CT-003 runs only when the run declares an isolated environment (`--variable ISOLATED_ENVIRONMENT:True`, with `HOST_URL` pointing to a server no other client uses) and is skipped otherwise. Pet US-010 CT-003 repeats a DELETE on the id of the Pet it deleted in the same way, and runs under the same condition. `ISOLATED_ENVIRONMENT` is a declaration by whoever runs the suite, not a check: nothing verifies that `HOST_URL` points to an isolated server. In the live run of 2026-12-03 (US-011, US-013 and US-014 against `https://petstore.swagger.io/v2`, with `ISOLATED_ENVIRONMENT=False`), 4 cases passed, 3 failed and 1 was skipped, and no new failure attributable to the change was found. The three failures (CT-002 of US-011, US-013 and US-014) are the same as in the runs of 2026-11-29 and remain pending; US-014 CT-003 was skipped on purpose. The server returned each `petId` marker unchanged, both ownership checks passed, and no DELETE was repeated.

### Not yet migrated: user operations (`petstore_api_v_2`)

Three FLOWs still create their own precondition by calling the create-operation's FLOW: `get_user_by_name`, `update_user` and `delete_user` (calling `create_user`). `get_user_by_name_flow.resource` does it with:

```robotframework
Seed A User For Lookup
    ${suffix}=    Generate Random String    8    [LOWER]
    ${username}=    Set Variable    lkdf_${suffix}
    ${custom_fields}=    Create Dictionary
    ...    username=${username}
    POST Create User - Status Code 200    ${custom_fields}
    RETURN    ${username}
```

which `GET Get User By Name - Status Code 200` calls when TEST passes `${EMPTY}` as the username. These FLOWs also build their seed data themselves (a random username built inside the user FLOWs), which diverges from ADR-004. This shape is not the recommended one for new code.

### Migration of the remaining operations (not carried out)

Nothing in this subsection has been executed. Migrating the three remaining FLOWs (user) must be proposed and reviewed separately. It would: remove the create-operation import, the `Seed …` keyword and the `${EMPTY}` sentinel from each FLOW, and have its per-scenario keyword receive the username; add a precondition keyword to the `create_user` FLOW that asserts the creation and returns the username; move the seed data to TEST datasets with a documented contract (ADR-004); compose create → identifier → operation in each operation's SCENARIO; and adjust the TEST cases that need an existing resource, keeping their test case names. Until then, this section records the current implementation of those operations as it is.

## The `resource/config/{driven,schema}` aggregator pair (Robot-only)

Each of the four Robot Framework examples in this repository (`petstore_api_v_2`, `petstore_api_v_3_1`, `viacep`, and `adopet_ui`) carries a schema aggregator, `resource/config/schema/schema.resource`, and a data aggregator, `resource/config/driven/data_driven.resource` — files with no logic, only `Resource` lines aggregating the individual per-domain files:

```robotframework
*** Settings ***
# PET
Resource    ../../schema/pet/pet_schema.resource
# STORE
Resource    ../../schema/store/store_schema.resource
# USER
Resource    ../../schema/user/user_schema.resource
```

The schema aggregator is imported by the FLOW resources that validate against a schema: response schemas in the API examples, and dataset schemas in `adopet_ui`. The data aggregator is imported by the TEST files that use data-driven resources. The consuming FLOW and TEST files import the relevant aggregator rather than individual schema or data files directly. This aggregation is a Robot Framework-specific organization pattern for its resource/variable model; it is not a mandatory LKDF architectural component. The Playwright port of `viacep` (`exemples/exemple_playwright/viacep/README.md`) drops this pair entirely: TypeScript's ES modules import each symbol by name, so there's no flat-namespace risk to work around, and the aggregator becomes pure indirection with no payoff. **This is a tool-specific workaround, not a portable LKDF rule** — see `agent/ARCHITECTURE.md` §6 for the general caution against carrying a namespace workaround into a tool that doesn't have the underlying problem.

## Auth via environment variable

None of this repo's public examples require authentication, so none demonstrate this pattern in a committed file. The general rule is to keep secrets out of version control and use the destination project's approved secrets/configuration mechanism. Environment variables, secret stores, CI-managed variables, or local configuration may be appropriate depending on the infrastructure. Examples should use synthetic values and must not prescribe an empty environment-variable default as a universal requirement.


## UI locator organization under POM

For UI automation, keep locator definitions within the POM structure, as a subordinate concern rather than a separate architectural layer. POM operations consume these definitions and encapsulate the interaction with the interface.

Recommended responsibility boundary:

```text
POM
└── LOCATORS
    ├── page/component locator definitions
    └── selectors used by the corresponding POM operations
```

This is a conceptual illustration, not a mandatory directory tree. The exact file format and organization depend on the UI adapter and automation tool. The architectural requirements are that LOCATORS remains within POM's scope and that TEST, SCENARIO, and FLOW do not access locator definitions directly.

Do not create LOCATORS for API, database, messaging, or other implementations that do not locate UI elements. Their POM specialization should use the technical abstractions appropriate to the protocol.

See [ADR-008](adr/ADR-008-locators-as-pom-substructure.md) and [ADR-005](adr/ADR-005-technical-adapters-and-pom-scope.md).
