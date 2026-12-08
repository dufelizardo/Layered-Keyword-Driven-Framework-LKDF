*** Settings ***
Resource    ../../../pom/lci/put_instrument_lot/put_instrument_lot_pom.resource
Resource    ../../common/schema_validation_flow.resource
Resource    ../../../resource/config/schema/schema.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Data (ADR-004): every value this FLOW sends arrives as an argument selected by TEST and forwarded by
    SCENARIO; this FLOW does not build or choose data. It never calls the FLOW of another operation
    (ADR-009).
    Spec-derived and not verified against any implementation of the API: the expectations come
    from examples/openFinance/pipelineb3v1lci.json; none of them has been observed on a server.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
PUT Instrument Lot - Status Code 200
    [Documentation]    Links the lot TEST provided to the LCI (PUT /instruments/{tickerSymbol}/{lotNumber}). Asserts the
    ...    documented HTTP 200 and, separately, the InstrumentsRspPut body: status (required, integer) and data
    ...    (required); data.operationCode is optional (type checked only when present).
    [Arguments]    ${ticker_symbol}    ${lot_number}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call PUT LCI Instrument Lot    ${ticker_symbol}    ${lot_number}
    Should Be Equal As Integers    ${response.status_code}    200
    ${body}=    Set Variable    ${response.json()}
    Validate Object Schema    ${body}    ${INSTRUMENTS_RSP_PUT_SCHEMA}
    Validate Object Schema    ${body}[data]    ${DATA_INSTRUMENTS_RSP_PUT_SCHEMA}
    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Call PUT LCI Instrument Lot
    [Documentation]    Calls the POM keyword PUT LCI Instrument Lot.
    [Arguments]    ${ticker_symbol}    ${lot_number}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    PUT LCI Instrument Lot    ${ticker_symbol}    ${lot_number}
    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Lci - Instrument Lot - PUT - By HTTP Status Code
    [Documentation]    Routes to the scenario keyword of this operation for the expected status TEST provided.
    [Arguments]    ${meuTicker}    ${meuLot}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    IF    '${meuHTTP}' == '200'
        PUT Instrument Lot - Status Code 200    ${meuTicker}    ${meuLot}
    ELSE
        Fail    HTTP status code '${meuHTTP}' is not supported for this operation.
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
