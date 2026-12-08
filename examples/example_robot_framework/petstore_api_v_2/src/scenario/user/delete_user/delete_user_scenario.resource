*** Settings ***
Resource    ../../../flow/user/create_user/create_user_flow.resource
Resource    ../../../flow/user/get_user_by_name/get_user_by_name_flow.resource
Resource    ../../../flow/user/delete_user/delete_user_flow.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    ADR-009: the journeys below compose distinct operations here. Each journey first confirms that the
    username TEST provided is not in use, creates the user and runs the marker-based ownership check
    (`GET Get User By Name - Confirm Ownership`) before any DELETE. The operation's FLOW receives the username;
    it does not create the user. The removed-user journey repeats a DELETE on a username it already deleted;
    the case that uses it runs only when the run declares an isolated environment.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
USER - DELETE - DELETE
    [Documentation]    Test scenario for deleting a user (DELETE /user/{username}) on the Swagger Petstore v2 API.
    ...    Used with the username TEST provides (400).
    [Arguments]    ${meuUsername}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    User - Delete - DELETE - By HTTP Status Code    ${meuUsername}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

USER - DELETE - DELETE - EXISTING USER
    [Documentation]    Existing-user journey: confirms that the username TEST provided is not in use, creates the
    ...    user, runs the marker-based ownership check, then deletes it (DELETE /user/{username}) with the
    ...    expected status TEST provided.
    [Arguments]    ${meuSeedUser}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    GET Get User By Name - Confirm Name Not In Use    ${meuSeedUser}[username]
    ${username}=    POST Create User - Create For Precondition    ${meuSeedUser}
    GET Get User By Name - Confirm Ownership    ${username}    ${meuSeedUser}
    User - Delete - DELETE - By HTTP Status Code    ${username}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

USER - DELETE - DELETE - REMOVED USER
    [Documentation]    Removed-user journey: confirms that the username TEST provided is not in use, creates the
    ...    user, runs the marker-based ownership check, deletes it, then deletes it again with the expected status
    ...    TEST provided. Only for an isolated environment: the second DELETE targets a username the journey
    ...    already deleted.
    [Arguments]    ${meuSeedUser}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    GET Get User By Name - Confirm Name Not In Use    ${meuSeedUser}[username]
    ${username}=    POST Create User - Create For Precondition    ${meuSeedUser}
    GET Get User By Name - Confirm Ownership    ${username}    ${meuSeedUser}
    DELETE Delete User - Status Code 200    ${username}
    User - Delete - DELETE - By HTTP Status Code    ${username}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
