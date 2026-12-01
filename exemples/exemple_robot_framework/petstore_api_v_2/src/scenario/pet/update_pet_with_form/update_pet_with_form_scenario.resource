*** Settings ***
Resource    ../../../flow/pet/update_pet_with_form/update_pet_with_form_flow.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
PET - UPDATE WITH FORM - POST
    [Documentation]    Test scenario for updating a pet via form data (POST /pet/{petId}) on the Swagger Petstore
    ...    v2 API.
    [Arguments]    ${meuSeedPet}    ${meuForm}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Pet - Update With Form - POST - By HTTP Status Code    ${meuSeedPet}    ${meuForm}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
