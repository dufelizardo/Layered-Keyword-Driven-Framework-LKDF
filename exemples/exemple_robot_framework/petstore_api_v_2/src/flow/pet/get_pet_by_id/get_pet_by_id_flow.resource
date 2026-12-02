*** Settings ***
Resource    ../../../pom/pet/get_pet_by_id/get_pet_by_id_pom.resource
Resource    ../../common/schema_validation_flow.resource
Resource    ../../../resource/config/schema/schema.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Data (ADR-004): TEST selects every value. The pet this operation acts on is created by its SCENARIO,
    which calls `POST Add Pet - Create For Precondition` with the seed payload TEST provided and forwards the
    returned id here (ADR-009). This FLOW does not create the pet and does not choose its data.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
GET Get Pet By Id - Status Code 200
    [Arguments]    ${pet_id}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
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
    ...    status code. ${meuPetId} is the id of the pet to look up: for 200, the id returned by the precondition
    ...    the SCENARIO composed; for 400/404, the id TEST provided.
    [Arguments]    ${meuPetId}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    IF    '${meuHTTP}' == '200'
        GET Get Pet By Id - Status Code 200    ${meuPetId}
    ELSE IF    '${meuHTTP}' == '400'
        GET Get Pet By Id - Status Code 400    ${meuPetId}
    ELSE IF    '${meuHTTP}' == '404'
        GET Get Pet By Id - Status Code 404    ${meuPetId}
    ELSE
        Fail    HTTP status code '${meuHTTP}' is not supported for Get Pet By Id test scenario.
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
