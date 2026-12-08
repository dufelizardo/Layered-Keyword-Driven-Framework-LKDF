*** Settings ***
Resource    ../../../src/scenario/user/delete_user/delete_user_scenario.resource
Resource    ../../../src/resource/config/driven/data_driven.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
Metadata    Test Suite - US-022
Metadata    Test Suite Description        This test suite validates the DELETE user endpoint of the Petstore API v2.
Metadata    Test Suite Owner              Eduardo Felizardo Cândido
Metadata    Test Suite Version            1.0
Metadata    Test Suite Tags               DELETE    DeleteUser    PetstoreAPIv2    US-022
Metadata    Test Suite Created On         2026-09-06
Metadata    Test Suite Last Modified      XXXX-XX-XX
Metadata    Project                       Layered Keyword Driven Framework (LKDF)
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Variables ***
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Test Cases ***
CT-001 - US-022: Validate DELETE Delete User - HTTP 200 OK
    [Documentation]    Test case to validate the DELETE user endpoint with HTTP 200 OK response.
    [Tags]    DELETE    DeleteUser    HTTP200
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    USER - DELETE - DELETE - EXISTING USER    ${delete_user_seed_user}    200
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

CT-002 - US-022: Validate DELETE Delete User - HTTP 400 BAD REQUEST
    [Documentation]    Test case to validate the DELETE user endpoint with HTTP 400 BAD REQUEST response.
    ...    Runs only when the run declares an isolated environment (ISOLATED_ENVIRONMENT, in
    ...    data_driven.resource); skipped otherwise. It writes to a fixed username that this case did not
    ...    create, which on a shared server can belong to another client (KNOWN_ISSUES.md, user operations).
    [Tags]    DELETE    DeleteUser    HTTP400
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Skip If    '${ISOLATED_ENVIRONMENT}' != 'True'
    ...    msg=Not run on a shared server: this case writes to a fixed username it did not create.
    USER - DELETE - DELETE    ${delete_user_invalid_username_400}    400
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

CT-003 - US-022: Validate DELETE Delete User - HTTP 404 NOT FOUND
    [Documentation]    Test case to validate the DELETE user endpoint with HTTP 404 NOT FOUND response.
    ...    Runs only when the run declares an isolated environment (ISOLATED_ENVIRONMENT, in
    ...    data_driven.resource); skipped otherwise. The journey writes to a username it has already
    ...    deleted (KNOWN_ISSUES.md, user operations).
    [Tags]    DELETE    DeleteUser    HTTP404
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Skip If    '${ISOLATED_ENVIRONMENT}' != 'True'
    ...    msg=Not run on a shared server: this case writes to a username it already deleted.
    USER - DELETE - DELETE - REMOVED USER    ${delete_user_removed_user_404}    404
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
