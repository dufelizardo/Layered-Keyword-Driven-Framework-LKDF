*** Settings ***
Resource    ../../../pom/pet/update_pet/update_pet_pom.resource
Resource    ../../common/schema_validation_flow.resource
Resource    ../../../resource/config/schema/schema.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Data (ADR-004): TEST selects every value; this FLOW does not build or default any field. PUT /pet carries
    the id of the Pet to update in the body, not in the path: each keyword receives that id and the payload
    and sends the payload with its id replaced by the id received, in place, so the order of the fields does
    not change. For the journeys on a Pet the SCENARIO created (ADR-009), the id is the one the creation
    returned; otherwise it is the id TEST provided.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
PUT Update Pet - Status Code 200
    [Arguments]    ${pet_id}    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${body}=    Evaluate    dict($payload, id=$pet_id)
    ${response}=    Call PUT Update Pet    ${body}
    Should Be Equal As Integers    ${response.status_code}    200
    # Note: the 200 response body is not documented in the OpenAPI spec (only 400/404/405 are) — this validates
    # the Pet echo behavior actually observed from the live server, not a documented contract.
    Validate Object Schema    ${response.json()}    ${PET_SCHEMA}

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

PUT Update Pet - Status Code 400
    [Arguments]    ${pet_id}    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${body}=    Evaluate    dict($payload, id=$pet_id)
    ${response}=    Call PUT Update Pet    ${body}
    Should Be Equal As Integers    ${response.status_code}    400

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

PUT Update Pet - Status Code 404
    [Arguments]    ${pet_id}    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${body}=    Evaluate    dict($payload, id=$pet_id)
    ${response}=    Call PUT Update Pet    ${body}
    Should Be Equal As Integers    ${response.status_code}    404

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

PUT Update Pet - Status Code 405
    [Arguments]    ${pet_id}    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${body}=    Evaluate    dict($payload, id=$pet_id)
    ${response}=    Call PUT Update Pet    ${body}
    Should Be Equal As Integers    ${response.status_code}    405

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Call PUT Update Pet
    [Documentation]    Calls the PUT Update Pet keyword from the POM.
    [Arguments]    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    PUT Update Pet    ${payload}

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Pet - Update - PUT - By HTTP Status Code
    [Documentation]    This keyword executes the appropriate PUT Update Pet test scenario based on the provided HTTP
    ...    status code. ${meuPetId} is the id of the Pet to update, sent in the body; ${meuPet} is the complete
    ...    payload TEST provided.
    [Arguments]    ${meuPetId}    ${meuPet}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    IF    '${meuHTTP}' == '200'
        PUT Update Pet - Status Code 200    ${meuPetId}    ${meuPet}
    ELSE IF    '${meuHTTP}' == '400'
        PUT Update Pet - Status Code 400    ${meuPetId}    ${meuPet}
    ELSE IF    '${meuHTTP}' == '404'
        PUT Update Pet - Status Code 404    ${meuPetId}    ${meuPet}
    ELSE IF    '${meuHTTP}' == '405'
        PUT Update Pet - Status Code 405    ${meuPetId}    ${meuPet}
    ELSE
        Fail    HTTP status code '${meuHTTP}' is not supported for PUT Update Pet test scenario.
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
