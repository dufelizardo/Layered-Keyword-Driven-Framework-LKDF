*** Settings ***
Resource    ../../../pom/pet/get_pet_by_id/get_pet_by_id_pom.resource
Resource    ../../common/schema_validation_flow.resource
Resource    ../../../resource/config/schema/schema.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Data (ADR-004): TEST selects every value. The pet this operation acts on is created by its SCENARIO,
    which calls `POST Add Pet - Create For Precondition` with the seed payload TEST provided and forwards the
    returned id here (ADR-009). This FLOW does not create the pet and does not choose its data.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
GET Get Pet By Id - Status Code 200
    [Arguments]    ${pet_id}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call GET Get Pet By Id    ${pet_id}
    Should Be Equal As Integers    ${response.status_code}    200
    Validate Object Schema    ${response.json()}    ${PET_SCHEMA}

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

GET Get Pet By Id - Status Code 400
    [Arguments]    ${pet_id}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call GET Get Pet By Id    ${pet_id}
    Should Be Equal As Integers    ${response.status_code}    400

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

GET Get Pet By Id - Status Code 404
    [Arguments]    ${pet_id}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call GET Get Pet By Id    ${pet_id}
    Should Be Equal As Integers    ${response.status_code}    404

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

GET Get Pet By Id - Confirm Ownership
    [Documentation]    Before a journey deletes or changes the pet it created, confirms that the record stored
    ...    under ${pet_id} is still that pet. Contract: receives the id the creation returned and the payload TEST
    ...    selected, whose tags carry a marker generated for the case; asserts status 200, an integer id equal to
    ...    ${pet_id} and the same tag names. When the record does not match, the journey stops here and writes
    ...    nothing. It does not prove that no other client holds the same id, and the record can still change
    ...    between this check and the write.
    [Arguments]    ${pet_id}    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call GET Get Pet By Id    ${pet_id}
    Should Be Equal As Integers    ${response.status_code}    200
    ...    msg=Ownership check failed: GET /pet/${pet_id} did not return 200; nothing was written.
    ${body}=    Set Variable    ${response.json()}
    ${sent}=    Evaluate    sorted(t['name'] for t in $payload['tags'])
    ${found}=    Evaluate    sorted(t.get('name') for t in ($body.get('tags') or []))
    Should Be True    type($body.get('id')) is int and $body.get('id') == int($pet_id) and $found == $sent
    ...    msg=Ownership check failed: the record does not carry the tags this case sent; nothing was written.

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Call GET Get Pet By Id
    [Documentation]    Calls the GET Get Pet By Id keyword from the POM.
    [Arguments]    ${pet_id}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    GET Get Pet By Id    ${pet_id}

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Pet - Get By Id - GET - By HTTP Status Code
    [Documentation]    This keyword executes the appropriate Get Pet By Id test scenario based on the provided HTTP
    ...    status code. ${meuPetId} is the id of the pet to look up: for 200, the id returned by the precondition
    ...    the SCENARIO composed; for 404, the id of a pet the SCENARIO created and deleted; for 400, the id
    ...    TEST provided.
    [Arguments]    ${meuPetId}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    IF    '${meuHTTP}' == '200'
        GET Get Pet By Id - Status Code 200    ${meuPetId}
    ELSE IF    '${meuHTTP}' == '400'
        GET Get Pet By Id - Status Code 400    ${meuPetId}
    ELSE IF    '${meuHTTP}' == '404'
        GET Get Pet By Id - Status Code 404    ${meuPetId}
    ELSE
        Fail    HTTP status code '${meuHTTP}' is not supported for Get Pet By Id test scenario.
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
