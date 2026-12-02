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
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
PET - GET BY ID - GET
    [Documentation]    Test scenario for fetching a pet by id (GET /pet/{petId}) on the Swagger Petstore v2 API.
    [Arguments]    ${meuPetId}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Pet - Get By Id - GET - By HTTP Status Code    ${meuPetId}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

PET - GET BY ID - GET - EXISTING PET
    [Documentation]    Existing-pet journey: creates the pet TEST provided, then fetches it by id (GET /pet/{petId}).
    ...    The id returned by `POST Add Pet - Create For Precondition` and the expected status TEST provided
    ...    are forwarded to the operation's FLOW.
    [Arguments]    ${meuSeedPet}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${pet_id}=    POST Add Pet - Create For Precondition    ${meuSeedPet}
    Pet - Get By Id - GET - By HTTP Status Code    ${pet_id}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

PET - GET BY ID - GET - REMOVED PET
    [Documentation]    Removed-pet journey: creates the pet TEST provided, confirms it still carries the case's
    ...    marker, deletes it, then fetches it by id
    ...    (GET /pet/{petId}). The id of the pet this case removed and the expected status TEST provided are
    ...    forwarded to the operation's FLOW.
    [Arguments]    ${meuSeedPet}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${pet_id}=    POST Add Pet - Create For Precondition    ${meuSeedPet}
    GET Get Pet By Id - Confirm Ownership    ${pet_id}    ${meuSeedPet}
    DELETE Delete Pet - Status Code 200    ${pet_id}
    Pet - Get By Id - GET - By HTTP Status Code    ${pet_id}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
