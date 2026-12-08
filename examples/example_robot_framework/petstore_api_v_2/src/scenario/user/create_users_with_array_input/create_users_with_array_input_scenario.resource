*** Settings ***
Resource    ../../../flow/user/create_users_with_array_input/create_users_with_array_input_flow.resource
Resource    ../../../flow/user/get_user_by_name/get_user_by_name_flow.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    ADR-009: the journey composes distinct operations here. It confirms that every username in the list TEST
    provided is not in use, sends the POST under test, then reads each user back and requires the username and
    marker it sent (`GET Get User By Name - Confirm Ownership`): the 200 alone does not prove that the users
    were stored.
    The name-in-use check reduces the risk of a collision but does not guarantee that the POST overwrites
    nothing: it is not atomic with the POST, and what the server does with an existing username is not
    known. Created users are left on the server; the suite has no general cleanup.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
USER - CREATE WITH ARRAY INPUT - POST - NEW USERS
    [Documentation]    New-users journey: confirms that no username in the list TEST provided is in use, creates the
    ...    users (POST /user/createWithArray) with the expected status TEST provided, then reads each one back
    ...    and requires the same username and lastName marker.
    [Arguments]    ${meuLista}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    FOR    ${user}    IN    @{meuLista}
        GET Get User By Name - Confirm Name Not In Use    ${user}[username]
    END
    User - Create With Array Input - POST - By HTTP Status Code    ${meuLista}    ${meuHTTP}
    FOR    ${user}    IN    @{meuLista}
        GET Get User By Name - Confirm Ownership    ${user}[username]    ${user}
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
