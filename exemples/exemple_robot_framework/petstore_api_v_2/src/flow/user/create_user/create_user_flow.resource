*** Settings ***
Resource    ../../../pom/user/create_user/create_user_pom.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
Build Create User Payload
    [Documentation]    Builds a flexible payload for creating a user, based on the Swagger Petstore v2 User schema.
    [Arguments]    ${custom_fields}=${EMPTY}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${base}=    Create Dictionary
    ...    id=0
    ...    username=lkdf_user
    ...    firstName=John
    ...    lastName=Doe
    ...    email=john.doe@example.com
    ...    password=Password123
    ...    phone=+55 11 90000-0000
    ...    userStatus=1
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    IF    $custom_fields == ''
        ${payload}=    Set Variable    ${base}
    ELSE
        ${payload}=    Evaluate    dict(${base}, **${custom_fields})
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    RETURN    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

POST Create User - Status Code 200
    [Arguments]    ${custom_fields}=${EMPTY}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${payload}=    Build Create User Payload    ${custom_fields}
    ${response}=    Call POST Create User    ${payload}
    Should Be Equal As Integers    ${response.status_code}    200

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

POST Create User - Create For Precondition
    [Documentation]    Creates the user TEST provided for a journey that needs it to exist and returns its
    ...    username. Contract: receives the complete payload TEST selected; asserts status 200 (via
    ...    POST Create User - Status Code 200) and that the response message is a positive integer, the only
    ...    confirmation the response offers; returns the username of the payload. The 200 does not prove
    ...    that the record exists with the content sent: a journey that writes to the user confirms that
    ...    with a read first (`GET Get User By Name - Confirm Ownership`).
    [Arguments]    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    POST Create User - Status Code 200    ${payload}
    ${body}=    Set Variable    ${response.json()}
    Should Be True    isinstance($body, dict) and str($body.get('message')).isdigit() and int($body['message']) > 0
    ...    msg=Precondition failed: the create response carries no positive integer message: ${body}

    RETURN    ${payload}[username]
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Call POST Create User
    [Documentation]    Calls the POST Create User keyword from the POM.
    [Arguments]    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    POST Create User    ${payload}

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

User - Create - POST - By HTTP Status Code
    [Documentation]    This keyword executes the appropriate Create User test scenario based on the provided HTTP
    ...    status code.
    [Arguments]    ${meuUser}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    IF    '${meuHTTP}' == '200'
        POST Create User - Status Code 200    ${meuUser}
    ELSE
        Fail    HTTP status code '${meuHTTP}' is not supported for Create User test scenario.
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
