*** Settings ***
Resource    ../../../pom/pet/update_pet_with_form/update_pet_with_form_pom.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Data (ADR-004): TEST selects the pet seed payload and the form fields to send. The pet is created by the
    SCENARIO, which calls `POST Add Pet - Create For Precondition` with that payload and forwards the returned
    id here (ADR-009). This FLOW does not create the pet and does not choose either value.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
POST Update Pet With Form - Status Code 200
    [Arguments]    ${pet_id}    ${form_data}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call POST Update Pet With Form    ${pet_id}    ${form_data}
    Should Be Equal As Integers    ${response.status_code}    200

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

POST Update Pet With Form - Status Code 405
    [Arguments]    ${pet_id}    ${form_data}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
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
    ...    HTTP status code. ${meuPetId} is the id returned by the precondition the SCENARIO composed; ${meuForm}
    ...    the form fields to send.
    [Arguments]    ${meuPetId}    ${meuForm}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    IF    '${meuHTTP}' == '200'
        POST Update Pet With Form - Status Code 200    ${meuPetId}    ${meuForm}
    ELSE IF    '${meuHTTP}' == '405'
        POST Update Pet With Form - Status Code 405    ${meuPetId}    ${meuForm}
    ELSE
        Fail    HTTP status code '${meuHTTP}' is not supported for Update Pet With Form test scenario.
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
