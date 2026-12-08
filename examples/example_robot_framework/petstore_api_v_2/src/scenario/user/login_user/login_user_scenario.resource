*** Settings ***
Resource    ../../../flow/user/create_user/create_user_flow.resource
Resource    ../../../flow/user/get_user_by_name/get_user_by_name_flow.resource
Resource    ../../../flow/user/login_user/login_user_flow.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    ADR-009: the "existing user" journey composes distinct operations here: it creates the user TEST provided,
    reads it back, then logs in with that user's username and password. It checks the endpoint's response for
    the credentials of a user that exists; it does not show that authentication works, because on 2026-11-29
    the server also answered 200 to blank credentials (US-018 CT-002).
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
USER - LOGIN - GET
    [Documentation]    Test scenario for logging a user in (GET /user/login) on the Swagger Petstore v2 API.
    ...    Used with the credentials TEST provides (400).
    [Arguments]    ${meuUsername}    ${meuSenha}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    User - Login - GET - By HTTP Status Code    ${meuUsername}    ${meuSenha}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

USER - LOGIN - GET - EXISTING USER
    [Documentation]    Existing-user journey: confirms that the username TEST provided is not in use, creates the
    ...    user, reads it back (marker-based ownership check), then logs in (GET /user/login) with its username
    ...    and password and the expected status TEST provided. This checks the endpoint's response, not
    ...    authentication.
    [Arguments]    ${meuSeedUser}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    GET Get User By Name - Confirm Name Not In Use    ${meuSeedUser}[username]
    ${username}=    POST Create User - Create For Precondition    ${meuSeedUser}
    GET Get User By Name - Confirm Ownership    ${username}    ${meuSeedUser}
    User - Login - GET - By HTTP Status Code    ${username}    ${meuSeedUser}[password]    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
