*** Settings ***
Resource    ../../../pom/pet/get_pet_by_id/get_pet_by_id_pom.resource
Resource    ../../../flow/pet/add_pet/add_pet_flow.resource
Resource    ../../common/schema_validation_flow.resource
Resource    ../../../resource/config/schema/schema.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Data (ADR-004): TEST selects every value, including the payload of the pet seeded as a precondition.
    This FLOW does not choose the pet's data.

    Current implementation: the pet is created through the Add Pet FLOW. ADR-009 (Proposed) identifies this
    cross-operation FLOW composition as a responsibility to be moved to SCENARIO.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
Seed A Pet For Lookup
    [Documentation]    Creates a fresh pet from the seed payload TEST provided, via the Add Pet flow, and returns
    ...    its id, so the lookup does not rely on a hardcoded id that could stop existing on a shared server.
    [Arguments]    ${seed_payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    POST Add Pet - Status Code 200    ${seed_payload}
    RETURN    ${response.json()['id']}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

GET Get Pet By Id - Status Code 200
    [Arguments]    ${seed_payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${pet_id}=    Seed A Pet For Lookup    ${seed_payload}
    ${response}=    Call GET Get Pet By Id    ${pet_id}
    Should Be Equal As Integers    ${response.status_code}    200
    Validate Object Schema    ${response.json()}    ${PET_SCHEMA}

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

GET Get Pet By Id - Status Code 400
    [Arguments]    ${pet_id}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call GET Get Pet By Id    ${pet_id}
    Should Be Equal As Integers    ${response.status_code}    400

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

GET Get Pet By Id - Status Code 404
    [Arguments]    ${pet_id}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call GET Get Pet By Id    ${pet_id}
    Should Be Equal As Integers    ${response.status_code}    404

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Call GET Get Pet By Id
    [Documentation]    Calls the GET Get Pet By Id keyword from the POM.
    [Arguments]    ${pet_id}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    GET Get Pet By Id    ${pet_id}

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Pet - Get By Id - GET - By HTTP Status Code
    [Documentation]    This keyword executes the appropriate Get Pet By Id test scenario based on the provided HTTP
    ...    status code. ${meuPetData} is the seed payload for 200, or the pet id to look up for 400/404.
    [Arguments]    ${meuPetData}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    IF    '${meuHTTP}' == '200'
        GET Get Pet By Id - Status Code 200    ${meuPetData}
    ELSE IF    '${meuHTTP}' == '400'
        GET Get Pet By Id - Status Code 400    ${meuPetData}
    ELSE IF    '${meuHTTP}' == '404'
        GET Get Pet By Id - Status Code 404    ${meuPetData}
    ELSE
        Fail    HTTP status code '${meuHTTP}' is not supported for Get Pet By Id test scenario.
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
