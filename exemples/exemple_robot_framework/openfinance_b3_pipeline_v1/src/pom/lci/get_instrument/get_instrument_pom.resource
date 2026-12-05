*** Settings ***
Resource    ../../common/openfinance_b3_common.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Raw HTTP call only, no assertion. Spec: exemples/openFinance/pipelineb3v1lci.json.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Variables ***
${LCI_INSTRUMENT_BY_TICKER_ENDPOINT}    /instruments
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
GET LCI Instrument
    [Documentation]    Sends GET /instruments/{tickerSymbol} (operationId AnalyticalInstrumentGet) and returns the response.
    [Arguments]    ${ticker_symbol}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Get OpenFinance B3 Session

    ${response}=    GET On Session
    ...    openfinance_b3_session
    ...    ${BASE_URL}${LCI_INSTRUMENT_BY_TICKER_ENDPOINT}/${ticker_symbol}
    ...    expected_status=ANY

    Log    ${response.status_code}
    Log    ${response.text}

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
