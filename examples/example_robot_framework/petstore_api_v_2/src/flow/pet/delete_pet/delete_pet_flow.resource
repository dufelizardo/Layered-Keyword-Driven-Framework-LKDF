*** Settings ***
Resource    ../../../pom/pet/delete_pet/delete_pet_pom.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Data (ADR-004): TEST selects every value. The pet this operation acts on is created by its SCENARIO,
    which calls `POST Add Pet - Create For Precondition` with the seed payload TEST provided and forwards the
    returned id here (ADR-009). This FLOW does not create the pet and does not choose its data.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
DELETE Delete Pet - Status Code 200
    [Arguments]    ${pet_id}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call DELETE Delete Pet    ${pet_id}
    Should Be Equal As Integers    ${response.status_code}    200

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

DELETE Delete Pet - Status Code 400
    [Arguments]    ${pet_id}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call DELETE Delete Pet    ${pet_id}
    Should Be Equal As Integers    ${response.status_code}    400

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

DELETE Delete Pet - Status Code 404
    [Arguments]    ${pet_id}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call DELETE Delete Pet    ${pet_id}
    Should Be Equal As Integers    ${response.status_code}    404

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Call DELETE Delete Pet
    [Documentation]    Calls the DELETE Delete Pet keyword from the POM.
    [Arguments]    ${pet_id}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    DELETE Delete Pet    ${pet_id}

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Pet - Delete - DELETE - By HTTP Status Code
    [Documentation]    This keyword executes the appropriate Delete Pet test scenario based on the provided HTTP
    ...    status code. ${meuPetId} is the id of the pet to delete: for 200, the id returned by the precondition
    ...    the SCENARIO composed; for 404, the id of a pet the SCENARIO created and deleted; for 400, the id
    ...    TEST provided.
    [Arguments]    ${meuPetId}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    IF    '${meuHTTP}' == '200'
        DELETE Delete Pet - Status Code 200    ${meuPetId}
    ELSE IF    '${meuHTTP}' == '400'
        DELETE Delete Pet - Status Code 400    ${meuPetId}
    ELSE IF    '${meuHTTP}' == '404'
        DELETE Delete Pet - Status Code 404    ${meuPetId}
    ELSE
        Fail    HTTP status code '${meuHTTP}' is not supported for Delete Pet test scenario.
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
