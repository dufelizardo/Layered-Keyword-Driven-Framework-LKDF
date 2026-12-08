*** Settings ***
Resource    ../../../flow/pet/add_pet/add_pet_flow.resource
Resource    ../../../flow/pet/get_pet_by_id/get_pet_by_id_flow.resource
Resource    ../../../flow/pet/delete_pet/delete_pet_flow.resource
Resource    ../../../flow/pet/update_pet/update_pet_flow.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    ADR-009: the "existing pet" and "removed pet" journeys compose distinct operations here. Each creates the
    pet TEST provided (add_pet FLOW, which returns the id the server assigned) and runs the marker-based
    ownership check (get_pet_by_id FLOW) before any write. The operation's FLOW receives that id and the
    payload TEST provided; PUT /pet carries the id in the body. The 400 case passes the id TEST provided.
    The "removed pet" journey deletes the pet (delete_pet FLOW) and then sends the PUT under the deleted id.
    On a shared server that id can be given to another client's Pet, so the case that uses it runs only
    when the run declares an isolated environment. The journey ends with a keyword teardown
    (`PET - DELETE PET IF OWNED`). The teardown is part of the keyword's lifecycle, not a new layer: it runs
    even when the journey fails. Its cleanup is armed only after this execution completed the POST and
    confirmed the ownership marker, and even then it deletes the pet only when a new read confirms that the
    record still carries this case's marker. Being armed does not prove that this execution created the
    record: the checks are not atomic. The PUT under test may recreate the pet it targets (KNOWN_ISSUES.md,
    O-5); its payload carries the same marker as the seed, so the teardown keeps that case from leaving its
    own record behind.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
PET - UPDATE - PUT
    [Documentation]    Test scenario for the Pet update endpoint (PUT /pet) on the Swagger Petstore v2 API.
    ...    Used with the id and payload TEST provides (400).
    [Arguments]    ${meuPetId}    ${meuPet}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Pet - Update - PUT - By HTTP Status Code    ${meuPetId}    ${meuPet}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

PET - UPDATE - PUT - EXISTING PET
    [Documentation]    Existing-pet journey: creates the pet TEST provided, confirms it still carries the case's
    ...    marker, then updates it (PUT /pet) under the id the creation returned, with the payload and the
    ...    expected status TEST provided. Used by the 200 and 405 cases.
    [Arguments]    ${meuSeedPet}    ${meuPet}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${pet_id}=    POST Add Pet - Create For Precondition    ${meuSeedPet}
    GET Get Pet By Id - Confirm Ownership    ${pet_id}    ${meuSeedPet}
    Pet - Update - PUT - By HTTP Status Code    ${pet_id}    ${meuPet}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

PET - UPDATE - PUT - REMOVED PET
    [Documentation]    Removed-pet journey: creates the pet TEST provided, confirms it still carries the case's
    ...    marker, deletes it, then sends the PUT under the deleted id with the payload and the expected status
    ...    TEST provided. Only for an isolated environment: on a shared server another client's Pet can receive
    ...    the deleted id before the PUT. The cleanup in the teardown is armed only after this execution
    ...    completed the POST and confirmed the ownership marker (${cleanup_armed}, a variable local to this
    ...    keyword call). Even when armed, the teardown deletes the pet only if a new read confirms the case's
    ...    marker; it never deletes because an earlier step failed.
    [Arguments]    ${meuSeedPet}    ${meuPet}    ${meuHTTP}
    [Teardown]    PET - DELETE PET IF OWNED    ${pet_id}    ${meuSeedPet}    ${cleanup_armed}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${cleanup_armed}=    Set Variable    ${False}
    ${pet_id}=    Set Variable    ${None}
    ${pet_id}=    POST Add Pet - Create For Precondition    ${meuSeedPet}
    GET Get Pet By Id - Confirm Ownership    ${pet_id}    ${meuSeedPet}
    ${cleanup_armed}=    Set Variable    ${True}
    DELETE Delete Pet - Status Code 200    ${pet_id}
    Pet - Update - PUT - By HTTP Status Code    ${pet_id}    ${meuPet}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

PET - DELETE PET IF OWNED
    [Documentation]    Conditional cleanup, used as a keyword teardown. Does nothing unless ${armed} is true, that
    ...    is, unless this execution completed the POST and confirmed the ownership marker; that does not prove
    ...    it created the record. When armed, reads ${pet_id} and deletes the pet only if the marker-based
    ...    ownership check passes again. If the read fails for any reason (no record, another record, missing
    ...    marker, unexpected status, transport error), it deletes nothing and logs a warning. The teardown does
    ...    not mask or replace the original failure. A cleanup failure is reported separately and can cause an
    ...    otherwise passing test to fail.
    [Arguments]    ${pet_id}    ${meuSeedPet}    ${armed}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    IF    not ${armed}
        Log    Cleanup not armed: the POST and the ownership check did not both complete; nothing was deleted.
        RETURN
    END
    ${owned}=    Run Keyword And Return Status
    ...    GET Get Pet By Id - Confirm Ownership    ${pet_id}    ${meuSeedPet}
    IF    ${owned}
        DELETE Delete Pet - Status Code 200    ${pet_id}
    ELSE
        Log    Cleanup: no record carrying this case's marker was confirmed; nothing was deleted.    level=WARN
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
