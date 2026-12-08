*** Settings ***
Resource    ../../../pom/pet/add_pet/add_pet_pom.resource
Resource    ../../common/schema_validation_flow.resource
Resource    ../../../resource/config/schema/schema.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Data (ADR-004): every payload is selected by TEST from src/resource/data_driven/pet/pet_driven.resource and
    arrives here as an argument, including the seed payload a SCENARIO passes to `POST Add Pet - Create For
    Precondition` when another operation needs an existing pet (ADR-009). This FLOW sends it and asserts the
    outcome; it does not build or choose pet data itself.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
POST Add Pet - Status Code 200
    [Arguments]    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call POST Add Pet    ${payload}
    Should Be Equal As Integers    ${response.status_code}    200
    # Note: the 200 response body is not documented in the OpenAPI spec (only 405 is) — this validates the
    # Pet echo behavior actually observed from the live server, not a documented contract.
    Validate Object Schema    ${response.json()}    ${PET_SCHEMA}

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

POST Add Pet - Status Code 405
    [Arguments]    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call POST Add Pet    ${payload}
    Should Be Equal As Integers    ${response.status_code}    405

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

POST Add Pet - Create For Precondition
    [Documentation]    Creates the Pet TEST provided for a journey that needs it to exist and returns its id.
    ...    Contract: receives the payload TEST selected, which carries a positive integer id chosen by TEST; checks
    ...    that id before sending anything; asserts the creation (status 200 and the Pet schema, via POST Add Pet -
    ...    Status Code 200); asserts that the response carries the same id; returns it. The caller never reads the
    ...    HTTP response. A preserved id does not prove that no other client wrote, or will write, to the same id
    ...    on the shared server (see KNOWN_ISSUES.md).
    [Arguments]    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Should Be True    type($payload.get('id')) is int and $payload.get('id') > 0
    ...    msg=Precondition data error: the Pet to create has no positive integer id chosen by TEST: ${payload}
    ${response}=    POST Add Pet - Status Code 200    ${payload}
    ${body}=    Set Variable    ${response.json()}
    Should Be True    $body.get('id') == $payload.get('id')
    ...    msg=Precondition failed: the server did not create the Pet under the id sent (${payload}[id]): ${body}
    RETURN    ${body}[id]
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Call POST Add Pet
    [Documentation]    Calls the POST Add Pet keyword from the POM.
    [Arguments]    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    POST Add Pet    ${payload}

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Pet - Add - POST - By HTTP Status Code
    [Documentation]    This keyword executes the appropriate Add Pet test scenario based on the provided HTTP
    ...    status code.
    [Arguments]    ${meuPet}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    IF    '${meuHTTP}' == '200'
        POST Add Pet - Status Code 200    ${meuPet}
    ELSE IF    '${meuHTTP}' == '405'
        POST Add Pet - Status Code 405    ${meuPet}
    ELSE
        Fail    HTTP status code '${meuHTTP}' is not supported for Add Pet test scenario.
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
