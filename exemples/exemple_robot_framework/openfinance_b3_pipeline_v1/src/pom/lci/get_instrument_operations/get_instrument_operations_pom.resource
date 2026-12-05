*** Settings ***
Resource    ../../common/openfinance_b3_common.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Raw HTTP call only, no assertion. Spec: exemples/openFinance/pipelineb3v1lci.json.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Variables ***
${LCI_INSTRUMENT_OPERATIONS_ENDPOINT}    /instruments
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
GET LCI Instrument Operations
    [Documentation]    Sends GET /instruments/{tickerSymbol}/operations (operationId OperationGet) with the query received and
    ...    returns the response.
    [Arguments]    ${ticker_symbol}    ${query}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Get OpenFinance B3 Session

    ${response}=    GET On Session
    ...    openfinance_b3_session
    ...    ${BASE_URL}${LCI_INSTRUMENT_OPERATIONS_ENDPOINT}/${ticker_symbol}/operations
    ...    params=${query}
    ...    expected_status=ANY

    Log    ${response.status_code}
    Log    ${response.text}

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
