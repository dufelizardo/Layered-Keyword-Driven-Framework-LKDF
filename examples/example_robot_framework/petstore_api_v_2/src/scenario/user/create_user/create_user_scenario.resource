*** Settings ***
Resource    ../../../flow/user/create_user/create_user_flow.resource
Resource    ../../../flow/user/get_user_by_name/get_user_by_name_flow.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    ADR-009: the journey composes distinct operations here. It confirms that the username TEST provided is not
    in use, sends the POST under test through the create_user FLOW, then reads the user back and requires the
    username and marker it sent (`GET Get User By Name - Confirm Ownership`): the 200 alone does not prove
    that the user was stored.
    The name-in-use check reduces the risk of a collision but does not guarantee that the POST overwrites
    nothing: it is not atomic with the POST, and what the server does with an existing username is not
    known. Created users are left on the server; the suite has no general cleanup.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
USER - CREATE - POST - NEW USER
    [Documentation]    New-user journey: confirms that the username TEST provided is not in use, creates the user
    ...    (POST /user) with the expected status TEST provided, then reads it back and requires the same username
    ...    and lastName marker.
    [Arguments]    ${meuUser}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    GET Get User By Name - Confirm Name Not In Use    ${meuUser}[username]
    User - Create - POST - By HTTP Status Code    ${meuUser}    ${meuHTTP}
    GET Get User By Name - Confirm Ownership    ${meuUser}[username]    ${meuUser}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
