*** Settings ***
Resource    ../../common/openfinance_b3_common.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Raw HTTP call only, no assertion. Spec: examples/openFinance/pipelineb3v1lci.json.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Variables ***
${LCI_BALLAST_UPDATE_ENDPOINT}    /ballasts
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
PUT LCI Ballast
    [Documentation]    Sends PUT /ballasts/{ballastCreditCode} (operationId InstrumentBallastPut) with the payload received and
    ...    returns the response.
    [Arguments]    ${ballast_credit_code}    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Get OpenFinance B3 Session

    ${headers}=    Create Dictionary    Content-Type=${CONTENT_TYPE}
    ${response}=    PUT On Session
    ...    openfinance_b3_session
    ...    ${BASE_URL}${LCI_BALLAST_UPDATE_ENDPOINT}/${ballast_credit_code}
    ...    json=${payload}
    ...    headers=${headers}
    ...    expected_status=ANY

    Log    ${response.status_code}
    Log    ${response.text}

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
