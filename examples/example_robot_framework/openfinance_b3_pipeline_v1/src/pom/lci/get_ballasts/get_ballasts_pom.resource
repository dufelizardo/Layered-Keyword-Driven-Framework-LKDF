*** Settings ***
Resource    ../../common/openfinance_b3_common.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Raw HTTP call only, no assertion. Spec: examples/openFinance/pipelineb3v1lci.json.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Variables ***
${LCI_BALLASTS_QUERY_ENDPOINT}    /ballasts
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
GET LCI Ballasts
    [Documentation]    Sends GET /ballasts (operationId BallastsGet) with the query received and returns the response.
    [Arguments]    ${query}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Get OpenFinance B3 Session

    ${response}=    GET On Session
    ...    openfinance_b3_session
    ...    ${BASE_URL}${LCI_BALLASTS_QUERY_ENDPOINT}
    ...    params=${query}
    ...    expected_status=ANY

    Log    ${response.status_code}
    Log    ${response.text}

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
