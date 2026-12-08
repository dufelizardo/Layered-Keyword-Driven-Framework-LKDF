*** Settings ***
Resource    ../../common/openfinance_b3_common.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Raw HTTP call only, no assertion. Spec: examples/openFinance/pipelineb3v1lci.json.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Variables ***
${LCI_INSTRUMENT_LOT_ENDPOINT}    /instruments
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
PUT LCI Instrument Lot
    [Documentation]    Sends PUT /instruments/{tickerSymbol}/{lotNumber} (operationId InstrumentLotPut), which has no body, and
    ...    returns the response.
    [Arguments]    ${ticker_symbol}    ${lot_number}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Get OpenFinance B3 Session

    ${response}=    PUT On Session
    ...    openfinance_b3_session
    ...    ${BASE_URL}${LCI_INSTRUMENT_LOT_ENDPOINT}/${ticker_symbol}/${lot_number}
    ...    expected_status=ANY

    Log    ${response.status_code}
    Log    ${response.text}

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
