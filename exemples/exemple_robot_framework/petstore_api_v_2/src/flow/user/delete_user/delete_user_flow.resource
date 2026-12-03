*** Settings ***
Resource    ../../../pom/user/delete_user/delete_user_pom.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Data (ADR-004): TEST selects every value. The user this operation deletes is created by its SCENARIO
    (ADR-009), which forwards the username here. This FLOW does not create the user and does not choose its data.
    The spec documents only 400 and 404 for DELETE /user/{username}; the 200 case asserts what the server returns.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
DELETE Delete User - Status Code 200
    [Arguments]    ${username}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call DELETE Delete User    ${username}
    Should Be Equal As Integers    ${response.status_code}    200

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

DELETE Delete User - Status Code 400
    [Arguments]    ${username}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call DELETE Delete User    ${username}
    Should Be Equal As Integers    ${response.status_code}    400

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

DELETE Delete User - Status Code 404
    [Arguments]    ${username}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call DELETE Delete User    ${username}
    Should Be Equal As Integers    ${response.status_code}    404

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Call DELETE Delete User
    [Documentation]    Calls the DELETE Delete User keyword from the POM.
    [Arguments]    ${username}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    DELETE Delete User    ${username}

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

User - Delete - DELETE - By HTTP Status Code
    [Documentation]    This keyword executes the appropriate Delete User test scenario based on the provided HTTP
    ...    status code. ${meuUsername} is the username to delete: for 200, the username of a user the SCENARIO
    ...    created; for 404, of a user the SCENARIO created and deleted; for 400, the username TEST provided.
    [Arguments]    ${meuUsername}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    IF    '${meuHTTP}' == '200'
        DELETE Delete User - Status Code 200    ${meuUsername}
    ELSE IF    '${meuHTTP}' == '400'
        DELETE Delete User - Status Code 400    ${meuUsername}
    ELSE IF    '${meuHTTP}' == '404'
        DELETE Delete User - Status Code 404    ${meuUsername}
    ELSE
        Fail    HTTP status code '${meuHTTP}' is not supported for Delete User test scenario.
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
