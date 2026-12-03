*** Settings ***
Resource    ../../../src/scenario/user/update_user/update_user_scenario.resource
Resource    ../../../src/resource/config/driven/data_driven.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
Metadata    Test Suite - US-021
Metadata    Test Suite Description        This test suite validates the PUT update user endpoint of the Petstore API v2.
Metadata    Test Suite Owner              Eduardo Felizardo Cândido
Metadata    Test Suite Version            1.0
Metadata    Test Suite Tags               PUT    UpdateUser    PetstoreAPIv2    US-021
Metadata    Test Suite Created On         2026-09-06
Metadata    Test Suite Last Modified      XXXX-XX-XX
Metadata    Project                       Layered Keyword Driven Framework (LKDF)
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Variables ***
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Test Cases ***
CT-001 - US-021: Validate PUT Update User - HTTP 200 OK
    [Documentation]    Test case to validate the PUT update user endpoint with HTTP 200 OK response.
    [Tags]    PUT    UpdateUser    HTTP200
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    USER - UPDATE - PUT - EXISTING USER    ${update_user_seed_user}    ${update_user_update_200}    200
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

CT-002 - US-021: Validate PUT Update User - HTTP 400 BAD REQUEST
    [Documentation]    Test case to validate the PUT update user endpoint with HTTP 400 BAD REQUEST response.
    ...    Runs only when the run declares an isolated environment (ISOLATED_ENVIRONMENT, in
    ...    data_driven.resource); skipped otherwise. It writes to a fixed username that this case did not
    ...    create, which on a shared server can belong to another client (KNOWN_ISSUES.md, user operations).
    [Tags]    PUT    UpdateUser    HTTP400
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Skip If    '${ISOLATED_ENVIRONMENT}' != 'True'
    ...    msg=Not run on a shared server: this case writes to a fixed username it did not create.
    USER - UPDATE - PUT    ${update_user_invalid_username_400}    ${update_user_invalid_payload_400}    400
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

CT-003 - US-021: Validate PUT Update User - HTTP 404 NOT FOUND
    [Documentation]    Test case to validate the PUT update user endpoint with HTTP 404 NOT FOUND response.
    ...    Runs only when the run declares an isolated environment (ISOLATED_ENVIRONMENT, in
    ...    data_driven.resource); skipped otherwise. The journey writes to a username it has already
    ...    deleted (KNOWN_ISSUES.md, user operations).
    [Tags]    PUT    UpdateUser    HTTP404
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Skip If    '${ISOLATED_ENVIRONMENT}' != 'True'
    ...    msg=Not run on a shared server: this case writes to a username it already deleted.
    USER - UPDATE - PUT - REMOVED USER    ${update_user_removed_user_404}    ${update_user_removed_update_404}
    ...    404
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
