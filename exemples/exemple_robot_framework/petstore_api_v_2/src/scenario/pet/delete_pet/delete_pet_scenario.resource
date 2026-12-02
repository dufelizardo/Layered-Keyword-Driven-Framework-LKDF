*** Settings ***
Resource    ../../../flow/pet/add_pet/add_pet_flow.resource
Resource    ../../../flow/pet/delete_pet/delete_pet_flow.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    ADR-009: the "existing pet" journey composes two operations here — create the pet TEST provided, then
    act on the id the creation returned. The operation's FLOW receives the id; it does not create the pet.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
PET - DELETE - DELETE
    [Documentation]    Test scenario for deleting a pet (DELETE /pet/{petId}) on the Swagger Petstore v2 API.
    [Arguments]    ${meuPetId}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Pet - Delete - DELETE - By HTTP Status Code    ${meuPetId}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

PET - DELETE - DELETE - EXISTING PET
    [Documentation]    Existing-pet journey: creates the pet TEST provided, then deletes it (DELETE /pet/{petId}).
    ...    The id returned by `POST Add Pet - Create For Precondition` and the expected status TEST provided
    ...    are forwarded to the operation's FLOW.
    [Arguments]    ${meuSeedPet}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${pet_id}=    POST Add Pet - Create For Precondition    ${meuSeedPet}
    Pet - Delete - DELETE - By HTTP Status Code    ${pet_id}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
