*** Settings ***
Resource    ../../../flow/pet/add_pet/add_pet_flow.resource
Resource    ../../../flow/pet/get_pet_by_id/get_pet_by_id_flow.resource
Resource    ../../../flow/pet/update_pet_with_form/update_pet_with_form_flow.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    ADR-009: every journey of this operation needs an existing pet, so this SCENARIO composes two operations —
    create the pet TEST provided, then update it by the id the creation returned. The FLOW receives the id.
    Before the update, the journey reads the pet back and requires the marker tag the case sent
    (get_pet_by_id FLOW, `GET Get Pet By Id - Confirm Ownership`); if it does not match, nothing is changed.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
PET - UPDATE WITH FORM - POST
    [Documentation]    Test scenario for updating a pet via form data (POST /pet/{petId}) on the Swagger Petstore
    ...    v2 API.
    [Arguments]    ${meuSeedPet}    ${meuForm}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${pet_id}=    POST Add Pet - Create For Precondition    ${meuSeedPet}
    GET Get Pet By Id - Confirm Ownership    ${pet_id}    ${meuSeedPet}
    Pet - Update With Form - POST - By HTTP Status Code    ${pet_id}    ${meuForm}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
