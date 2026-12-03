*** Settings ***
Resource    ../../../pom/user/login_user/login_user_pom.resource
Resource    ../../common/schema_validation_flow.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Data (ADR-004): TEST selects the credentials (for the 200 case, those of a user the SCENARIO created); this
    FLOW does not default them. The 200 case checks the endpoint's response, not authentication: on 2026-11-29
    the server also answered 200 to blank credentials (US-018 CT-002), so a 200 here does not show that the
    credentials were validated.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
GET Login User - Status Code 200
    [Arguments]    ${username}    ${password}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call GET Login User    ${username}    ${password}
    Should Be Equal As Integers    ${response.status_code}    200
    # Known live-server issue — see KNOWN_ISSUES.md #1: server returns an ApiResponse object, doc says string.
    Validate Non Empty String    ${response.json()}

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

GET Login User - Status Code 400
    [Arguments]    ${username}    ${password}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call GET Login User    ${username}    ${password}
    Should Be Equal As Integers    ${response.status_code}    400

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Call GET Login User
    [Documentation]    Calls the GET Login User keyword from the POM.
    [Arguments]    ${username}    ${password}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    GET Login User    ${username}    ${password}

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

User - Login - GET - By HTTP Status Code
    [Documentation]    This keyword executes the appropriate Login User test scenario based on the provided HTTP
    ...    status code.
    [Arguments]    ${meuUsername}    ${meuSenha}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    IF    '${meuHTTP}' == '200'
        GET Login User - Status Code 200    ${meuUsername}    ${meuSenha}
    ELSE IF    '${meuHTTP}' == '400'
        GET Login User - Status Code 400    ${meuUsername}    ${meuSenha}
    ELSE
        Fail    HTTP status code '${meuHTTP}' is not supported for Login User test scenario.
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
