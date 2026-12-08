*** Settings ***
Resource    ../../../pom/user/create_users_with_list_input/create_users_with_list_input_pom.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Data (ADR-004): TEST selects every value; this FLOW sends the list of users it receives and does not build
    or default any user. The spec documents only `default` for POST /user/createWithList; the 200 case asserts
    the status the server returns. A 200 does not prove that the users were stored as sent: the SCENARIO reads
    each one back.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
POST Create Users With List Input - Status Code 200
    [Arguments]    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call POST Create Users With List Input    ${payload}
    Should Be Equal As Integers    ${response.status_code}    200

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Call POST Create Users With List Input
    [Documentation]    Calls the POST Create Users With List Input keyword from the POM.
    [Arguments]    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    POST Create Users With List Input    ${payload}

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

User - Create With List Input - POST - By HTTP Status Code
    [Documentation]    This keyword executes the appropriate Create Users With List Input test scenario based on
    ...    the provided HTTP status code. ${meuLista} is the complete list of users TEST provided.
    [Arguments]    ${meuLista}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    IF    '${meuHTTP}' == '200'
        POST Create Users With List Input - Status Code 200    ${meuLista}
    ELSE
        Fail    HTTP status code '${meuHTTP}' is not supported for Create Users With List Input test scenario.
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
