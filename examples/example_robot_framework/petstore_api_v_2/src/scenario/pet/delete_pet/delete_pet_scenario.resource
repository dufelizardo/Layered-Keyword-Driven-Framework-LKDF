*** Settings ***
Resource    ../../../flow/pet/add_pet/add_pet_flow.resource
Resource    ../../../flow/pet/delete_pet/delete_pet_flow.resource
Resource    ../../../flow/pet/get_pet_by_id/get_pet_by_id_flow.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    ADR-009: the "existing pet" journey composes two operations here — create the pet TEST provided, then
    act on the id the creation returned. The operation's FLOW receives the id; it does not create the pet.
    The "removed pet" journey also deletes the pet it created (delete_pet FLOW, asserting 200) before acting
    on its id, so the 404 case never depends on an id presumed to be free on the shared server.
    Before any deletion, the journey reads the pet back and requires the marker tag the case sent
    (get_pet_by_id FLOW, `GET Get Pet By Id - Confirm Ownership`); if it does not match, nothing is deleted.
    The removed-pet journey then repeats a DELETE on an id it already deleted; no check can make that
    safe on a shared server, so the case that uses it runs only when the run declares an isolated
    environment.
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
    [Documentation]    Existing-pet journey: creates the pet TEST provided, confirms it still carries the case's
    ...    marker, then deletes it (DELETE /pet/{petId}).
    ...    The id returned by `POST Add Pet - Create For Precondition` and the expected status TEST provided
    ...    are forwarded to the operation's FLOW.
    [Arguments]    ${meuSeedPet}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${pet_id}=    POST Add Pet - Create For Precondition    ${meuSeedPet}
    GET Get Pet By Id - Confirm Ownership    ${pet_id}    ${meuSeedPet}
    Pet - Delete - DELETE - By HTTP Status Code    ${pet_id}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

PET - DELETE - DELETE - REMOVED PET
    [Documentation]    Removed-pet journey: creates the pet TEST provided, confirms it still carries the case's
    ...    marker, deletes it, then deletes it again
    ...    (DELETE /pet/{petId}). The id of the pet this case removed and the expected status TEST provided are
    ...    forwarded to the operation's FLOW. Only for an isolated environment: on a shared server another
    ...    client's Pet can receive the deleted id before the second DELETE.
    [Arguments]    ${meuSeedPet}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${pet_id}=    POST Add Pet - Create For Precondition    ${meuSeedPet}
    GET Get Pet By Id - Confirm Ownership    ${pet_id}    ${meuSeedPet}
    DELETE Delete Pet - Status Code 200    ${pet_id}
    Pet - Delete - DELETE - By HTTP Status Code    ${pet_id}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
