*** Settings ***
Resource    ../../../src/scenario/pet/update_pet/update_pet_scenario.resource
Resource    ../../../src/resource/config/driven/data_driven.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
Metadata    Test Suite - US-003
Metadata    Test Suite Description        This test suite validates the PUT update pet endpoint of the Petstore API v2.
Metadata    Test Suite Owner              Eduardo Felizardo Cândido
Metadata    Test Suite Version            1.0
Metadata    Test Suite Tags               PUT    UpdatePet    PetstoreAPIv2    US-003
Metadata    Test Suite Created On         2026-09-06
Metadata    Test Suite Last Modified      XXXX-XX-XX
Metadata    Project                       Layered Keyword Driven Framework (LKDF)
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Variables ***
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Test Cases ***
CT-001 - US-003: Validate PUT Update Pet - HTTP 200 OK
    [Documentation]    Test case to validate the PUT update pet endpoint with HTTP 200 OK response.
    [Tags]    PUT    UpdatePet    HTTP200
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    PET - UPDATE - PUT - EXISTING PET    ${update_pet_seed_pet_200}    ${update_pet_update_200}    200
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

CT-002 - US-003: Validate PUT Update Pet - HTTP 400 BAD REQUEST
    [Documentation]    Test case to validate the PUT update pet endpoint with HTTP 400 BAD REQUEST response.
    [Tags]    PUT    UpdatePet    HTTP400
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    PET - UPDATE - PUT    ${update_pet_invalid_id_400}    ${update_pet_payload_400}    400
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

CT-003 - US-003: Validate PUT Update Pet - HTTP 404 NOT FOUND
    [Documentation]    Test case to validate the PUT update pet endpoint with HTTP 404 NOT FOUND response.
    ...    Runs only when the run declares an isolated environment (ISOLATED_ENVIRONMENT, in
    ...    data_driven.resource); skipped otherwise. The journey sends a PUT to a pet id it has already
    ...    deleted: on a shared server that id can be given to another client's Pet before the PUT arrives
    ...    (KNOWN_ISSUES.md, server-assigned ids on 2026-12-02), and PUT /pet on an id with no record created
    ...    the Pet (O-5).
    [Tags]    PUT    UpdatePet    HTTP404
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Skip If    '${ISOLATED_ENVIRONMENT}' != 'True'
    ...    msg=Not run on a shared server: this case sends a PUT to a pet id it already deleted.
    PET - UPDATE - PUT - REMOVED PET    ${update_pet_removed_pet_404}    ${update_pet_removed_update_404}
    ...    404
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

CT-004 - US-003: Validate PUT Update Pet - HTTP 405 METHOD NOT ALLOWED
    [Documentation]    Test case to validate the PUT update pet endpoint with HTTP 405 METHOD NOT ALLOWED response.
    [Tags]    PUT    UpdatePet    HTTP405
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    PET - UPDATE - PUT - EXISTING PET    ${update_pet_seed_pet_405}    ${update_pet_invalid_data_405}    405
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
