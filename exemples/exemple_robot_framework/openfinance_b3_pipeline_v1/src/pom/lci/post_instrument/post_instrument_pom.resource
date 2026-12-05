*** Settings ***
Resource    ../../common/openfinance_b3_common.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Raw HTTP call only, no assertion. Spec: exemples/openFinance/pipelineb3v1lci.json.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Variables ***
${LCI_INSTRUMENTS_ENDPOINT}    /instruments
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
POST LCI Instrument
    [Documentation]    Sends POST /instruments (operationId InstrumentPost) with the payload received and returns the response.
    [Arguments]    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Get OpenFinance B3 Session

    ${headers}=    Create Dictionary    Content-Type=${CONTENT_TYPE}
    ${response}=    POST On Session
    ...    openfinance_b3_session
    ...    ${BASE_URL}${LCI_INSTRUMENTS_ENDPOINT}
    ...    json=${payload}
    ...    headers=${headers}
    ...    expected_status=ANY

    Log    ${response.status_code}
    Log    ${response.text}

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
