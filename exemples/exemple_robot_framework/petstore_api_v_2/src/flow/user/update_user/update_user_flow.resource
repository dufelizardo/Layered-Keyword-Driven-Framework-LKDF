*** Settings ***
Resource    ../../../pom/user/update_user/update_user_pom.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Data (ADR-004): TEST selects every value, including the complete payload of the PUT. The user this operation
    updates is created by its SCENARIO (ADR-009), which forwards the username here. This FLOW does not create
    the user, does not build the payload and does not choose its data.
    The spec documents only 400 and 404 for PUT /user/{username}; the 200 case asserts what the server returns.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
PUT Update User - Status Code 200
    [Arguments]    ${username}    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call PUT Update User    ${username}    ${payload}
    Should Be Equal As Integers    ${response.status_code}    200

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

PUT Update User - Status Code 400
    [Arguments]    ${username}    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call PUT Update User    ${username}    ${payload}
    Should Be Equal As Integers    ${response.status_code}    400

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

PUT Update User - Status Code 404
    [Arguments]    ${username}    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call PUT Update User    ${username}    ${payload}
    Should Be Equal As Integers    ${response.status_code}    404

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Call PUT Update User
    [Documentation]    Calls the PUT Update User keyword from the POM.
    [Arguments]    ${username}    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    PUT Update User    ${username}    ${payload}

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

User - Update - PUT - By HTTP Status Code
    [Documentation]    This keyword executes the appropriate Update User test scenario based on the provided HTTP
    ...    status code. ${meuUsername} is the username in the path (for 200 and 404, the username of a user the
    ...    SCENARIO created; for 400, the username TEST provided); ${meuPayload} is the payload TEST provided.
    [Arguments]    ${meuUsername}    ${meuPayload}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    IF    '${meuHTTP}' == '200'
        PUT Update User - Status Code 200    ${meuUsername}    ${meuPayload}
    ELSE IF    '${meuHTTP}' == '400'
        PUT Update User - Status Code 400    ${meuUsername}    ${meuPayload}
    ELSE IF    '${meuHTTP}' == '404'
        PUT Update User - Status Code 404    ${meuUsername}    ${meuPayload}
    ELSE
        Fail    HTTP status code '${meuHTTP}' is not supported for Update User test scenario.
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
