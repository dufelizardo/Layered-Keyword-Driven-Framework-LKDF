*** Settings ***
Resource    ../../../pom/pet/add_pet/add_pet_pom.resource
Resource    ../../common/schema_validation_flow.resource
Resource    ../../../resource/config/schema/schema.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Data (ADR-004): every payload — including the one other FLOWs use to seed a pet — is selected by TEST from
    src/resource/data_driven/pet/pet_driven.resource and arrives here as an argument. This FLOW sends it and
    asserts the outcome; it does not build or choose pet data itself.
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
    [Documentation]    Creates the Pet TEST provided for another journey that needs it to exist, asserts the
    ...    creation (status 200 and schema, via POST Add Pet - Status Code 200) and returns the new id.
    [Arguments]    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    POST Add Pet - Status Code 200    ${payload}
    RETURN    ${response.json()['id']}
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
