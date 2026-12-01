*** Settings ***
Resource    ../../../pom/pet/delete_pet/delete_pet_pom.resource
Resource    ../../../flow/pet/add_pet/add_pet_flow.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Data (ADR-004): TEST selects every value, including the payload of the pet seeded before the 200 deletion.
    This FLOW does not choose the pet's data.

    Current implementation: the pet is created through the Add Pet FLOW. ADR-009 (Proposed) identifies this
    cross-operation FLOW composition as a responsibility to be moved to SCENARIO.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
Seed A Pet For Deletion
    [Documentation]    Creates a fresh pet from the seed payload TEST provided, via the Add Pet flow, so this
    ...    test has a guaranteed valid petId to delete.
    [Arguments]    ${seed_payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    POST Add Pet - Status Code 200    ${seed_payload}
    RETURN    ${response.json()['id']}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

DELETE Delete Pet - Status Code 200
    [Arguments]    ${seed_payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${pet_id}=    Seed A Pet For Deletion    ${seed_payload}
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
    ...    status code. ${meuPetData} is the seed payload for 200, or the pet id to delete for 400/404.
    [Arguments]    ${meuPetData}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    IF    '${meuHTTP}' == '200'
        DELETE Delete Pet - Status Code 200    ${meuPetData}
    ELSE IF    '${meuHTTP}' == '400'
        DELETE Delete Pet - Status Code 400    ${meuPetData}
    ELSE IF    '${meuHTTP}' == '404'
        DELETE Delete Pet - Status Code 404    ${meuPetData}
    ELSE
        Fail    HTTP status code '${meuHTTP}' is not supported for Delete Pet test scenario.
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
