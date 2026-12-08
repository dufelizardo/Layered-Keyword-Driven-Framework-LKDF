*** Settings ***
Resource    ../../../flow/user/create_user/create_user_flow.resource
Resource    ../../../flow/user/delete_user/delete_user_flow.resource
Resource    ../../../flow/user/get_user_by_name/get_user_by_name_flow.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    ADR-009: the journeys below compose distinct operations here. Each journey first confirms that the
    username TEST provided is not in use, then creates the user. The "existing user" journey reads it. The
    "removed user" journey runs the marker-based ownership check (`GET Get User By Name - Confirm Ownership`),
    deletes the user (delete_user FLOW, asserting 200) and reads the username. The operation's FLOW receives the
    username; it does not create or delete the user.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
USER - GET BY NAME - GET
    [Documentation]    Test scenario for fetching a user by username (GET /user/{username}) on the Swagger
    ...    Petstore v2 API. Used with the username TEST provides (400).
    [Arguments]    ${meuUsername}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    User - Get By Name - GET - By HTTP Status Code    ${meuUsername}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

USER - GET BY NAME - GET - EXISTING USER
    [Documentation]    Existing-user journey: confirms that the username TEST provided is not in use, creates the
    ...    user, then fetches it (GET /user/{username}) with the expected status TEST provided.
    [Arguments]    ${meuSeedUser}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    GET Get User By Name - Confirm Name Not In Use    ${meuSeedUser}[username]
    ${username}=    POST Create User - Create For Precondition    ${meuSeedUser}
    User - Get By Name - GET - By HTTP Status Code    ${username}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

USER - GET BY NAME - GET - REMOVED USER
    [Documentation]    Removed-user journey: confirms that the username TEST provided is not in use, creates the
    ...    user, runs the marker-based ownership check, deletes the user, then fetches it with the expected
    ...    status TEST provided.
    [Arguments]    ${meuSeedUser}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    GET Get User By Name - Confirm Name Not In Use    ${meuSeedUser}[username]
    ${username}=    POST Create User - Create For Precondition    ${meuSeedUser}
    GET Get User By Name - Confirm Ownership    ${username}    ${meuSeedUser}
    DELETE Delete User - Status Code 200    ${username}
    User - Get By Name - GET - By HTTP Status Code    ${username}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
