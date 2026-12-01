*** Settings ***
Resource    ../../../pom/pet/find_by_tags/find_by_tags_pom.resource
Resource    ../../common/schema_validation_flow.resource
Resource    ../../../resource/config/schema/schema.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Data (ADR-004): TEST selects the tags to query; this FLOW does not choose or default them.
    The 200 case receives the id of the Pet its SCENARIO created first and asserts that it is returned.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
GET Find Pets By Tags - Status Code 200
    [Arguments]    ${tags_list}    ${expected_pet_id}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call GET Find Pets By Tags    ${tags_list}
    Should Be Equal As Integers    ${response.status_code}    200
    Validate Array Schema    ${response.json()}    ${PET_SCHEMA}
    ${returned_ids}=    Evaluate    [item.get('id') for item in $response.json()]
    Should Contain    ${returned_ids}    ${expected_pet_id}
    ...    msg=Pet ${expected_pet_id}, created for this case, was not returned by findByTags: ${returned_ids}

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

GET Find Pets By Tags - Status Code 400
    [Arguments]    ${tags_list}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call GET Find Pets By Tags    ${tags_list}
    Should Be Equal As Integers    ${response.status_code}    400

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Call GET Find Pets By Tags
    [Documentation]    Calls the GET Find Pets By Tags keyword from the POM.
    [Arguments]    ${tags_list}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    GET Find Pets By Tags    ${tags_list}

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
