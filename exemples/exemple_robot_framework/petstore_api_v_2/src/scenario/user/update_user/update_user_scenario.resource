*** Settings ***
Resource    ../../../flow/user/create_user/create_user_flow.resource
Resource    ../../../flow/user/get_user_by_name/get_user_by_name_flow.resource
Resource    ../../../flow/user/delete_user/delete_user_flow.resource
Resource    ../../../flow/user/update_user/update_user_flow.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    ADR-009: the journeys below compose distinct operations here. Each journey first confirms that the
    username TEST provided is not in use, creates the user and runs the marker-based ownership check before
    any write. The operation's FLOW receives the username and the payload TEST provided.
    The "removed user" journey ends with a keyword teardown (`USER - DELETE USER IF OWNED`). The teardown is
    part of the keyword's lifecycle, not a new layer: it runs even when the journey fails. Its cleanup is armed
    only after this execution completed the POST and confirmed the expected username and ownership marker, and
    even then it deletes the user only when a new read confirms that the record still carries this case's
    marker. Being armed does not prove that this execution created the record: the checks are not atomic, and
    another client could have created the same username with the same marker in between. The PUT under test
    may recreate the user it targets (KNOWN_ISSUES.md), so the teardown keeps that case from leaving its own
    record behind.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
USER - UPDATE - PUT
    [Documentation]    Test scenario for updating a user (PUT /user/{username}) on the Swagger Petstore v2 API.
    ...    Used with the username and payload TEST provides (400).
    [Arguments]    ${meuUsername}    ${meuPayload}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    User - Update - PUT - By HTTP Status Code    ${meuUsername}    ${meuPayload}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

USER - UPDATE - PUT - EXISTING USER
    [Documentation]    Existing-user journey: confirms that the username TEST provided is not in use, creates the
    ...    user, runs the marker-based ownership check, then updates it (PUT /user/{username}) with the payload
    ...    and the expected status TEST provided.
    [Arguments]    ${meuSeedUser}    ${meuPayload}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    GET Get User By Name - Confirm Name Not In Use    ${meuSeedUser}[username]
    ${username}=    POST Create User - Create For Precondition    ${meuSeedUser}
    GET Get User By Name - Confirm Ownership    ${username}    ${meuSeedUser}
    User - Update - PUT - By HTTP Status Code    ${username}    ${meuPayload}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

USER - UPDATE - PUT - REMOVED USER
    [Documentation]    Removed-user journey: confirms that the username TEST provided is not in use, creates the
    ...    user, runs the marker-based ownership check, deletes it, then sends the PUT with the payload and the
    ...    expected status TEST provided. Only for an isolated environment: the PUT writes to a username the
    ...    journey already deleted. The cleanup in the teardown is armed only after this execution completed the
    ...    POST and confirmed the expected username and ownership marker (${cleanup_armed}, a variable local to
    ...    this keyword call, so no other test or call shares it). Even when armed, the teardown deletes the
    ...    user only if a new read confirms the case's marker; it never deletes because an earlier step failed.
    [Arguments]    ${meuSeedUser}    ${meuPayload}    ${meuHTTP}
    [Teardown]    USER - DELETE USER IF OWNED    ${meuSeedUser}    ${cleanup_armed}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${cleanup_armed}=    Set Variable    ${False}
    GET Get User By Name - Confirm Name Not In Use    ${meuSeedUser}[username]
    ${username}=    POST Create User - Create For Precondition    ${meuSeedUser}
    GET Get User By Name - Confirm Ownership    ${username}    ${meuSeedUser}
    ${cleanup_armed}=    Set Variable    ${True}
    DELETE Delete User - Status Code 200    ${username}
    User - Update - PUT - By HTTP Status Code    ${username}    ${meuPayload}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

USER - DELETE USER IF OWNED
    [Documentation]    Conditional cleanup, used as a keyword teardown. Does nothing unless ${armed} is true, that
    ...    is, unless this execution completed the POST and confirmed the expected username and ownership
    ...    marker; that does not prove it created the record. When armed, reads ${meuSeedUser}[username] and
    ...    deletes the user only if the marker-based ownership check passes again. If the read fails for any
    ...    reason (no record, another record, missing marker, unexpected status, transport error), it deletes
    ...    nothing and logs a warning. The teardown does not mask or replace the original failure. A cleanup
    ...    failure is reported separately and can cause an otherwise passing test to fail.
    [Arguments]    ${meuSeedUser}    ${armed}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    IF    not ${armed}
        Log    Cleanup not armed: the POST and the ownership check did not both complete; nothing was deleted.
        RETURN
    END
    ${owned}=    Run Keyword And Return Status
    ...    GET Get User By Name - Confirm Ownership    ${meuSeedUser}[username]    ${meuSeedUser}
    IF    ${owned}
        DELETE Delete User - Status Code 200    ${meuSeedUser}[username]
    ELSE
        Log    Cleanup: no record carrying this case's marker was confirmed; nothing was deleted.    level=WARN
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
