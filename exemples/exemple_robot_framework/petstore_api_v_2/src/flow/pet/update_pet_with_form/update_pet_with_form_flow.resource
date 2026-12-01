*** Settings ***
Resource    ../../../pom/pet/update_pet_with_form/update_pet_with_form_pom.resource
Resource    ../../../flow/pet/add_pet/add_pet_flow.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Data (ADR-004): TEST selects the pet seed payload and the form fields to send. This FLOW does not choose
    either value.

    Current implementation: the pet is created through the Add Pet FLOW. ADR-009 (Proposed) identifies this
    cross-operation FLOW composition as a responsibility to be moved to SCENARIO.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
Seed A Pet For Form Update
    [Documentation]    Creates a fresh pet from the seed payload TEST provided, via the Add Pet flow, so this
    ...    test has a guaranteed valid petId to update.
    [Arguments]    ${seed_payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    POST Add Pet - Status Code 200    ${seed_payload}
    RETURN    ${response.json()['id']}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

POST Update Pet With Form - Status Code 200
    [Arguments]    ${seed_payload}    ${form_data}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${pet_id}=    Seed A Pet For Form Update    ${seed_payload}
    ${response}=    Call POST Update Pet With Form    ${pet_id}    ${form_data}
    Should Be Equal As Integers    ${response.status_code}    200

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

POST Update Pet With Form - Status Code 405
    [Arguments]    ${seed_payload}    ${form_data}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${pet_id}=    Seed A Pet For Form Update    ${seed_payload}
    ${response}=    Call POST Update Pet With Form    ${pet_id}    ${form_data}
    Should Be Equal As Integers    ${response.status_code}    405

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Call POST Update Pet With Form
    [Documentation]    Calls the POST Update Pet With Form keyword from the POM.
    [Arguments]    ${pet_id}    ${form_data}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    POST Update Pet With Form    ${pet_id}    ${form_data}

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Pet - Update With Form - POST - By HTTP Status Code
    [Documentation]    This keyword executes the appropriate Update Pet With Form test scenario based on the provided
    ...    HTTP status code. ${meuSeedPet} is the pet to seed; ${meuForm} the form fields to send.
    [Arguments]    ${meuSeedPet}    ${meuForm}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    IF    '${meuHTTP}' == '200'
        POST Update Pet With Form - Status Code 200    ${meuSeedPet}    ${meuForm}
    ELSE IF    '${meuHTTP}' == '405'
        POST Update Pet With Form - Status Code 405    ${meuSeedPet}    ${meuForm}
    ELSE
        Fail    HTTP status code '${meuHTTP}' is not supported for Update Pet With Form test scenario.
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
