*** Settings ***
Resource    ../../../pom/lci/get_instrument/get_instrument_pom.resource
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
GET Instrument By Ticker - Status Code 200
    [Documentation]    Reads the LCI by tickerSymbol (GET /instruments/{tickerSymbol}). Asserts the documented 200, the
    ...    required fields of LciStatusRspGet (data, links; data.lci; tickerSymbol, lciStatusName, issuer; the five
    ...    links), and that data.lci.tickerSymbol is the ticker that was read.
    [Arguments]    ${ticker_symbol}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call GET LCI Instrument    ${ticker_symbol}
    Should Be Equal As Integers    ${response.status_code}    200
    ${body}=    Set Variable    ${response.json()}
    Validate Object Schema    ${body}    ${LCI_STATUS_RSP_GET_SCHEMA}
    Validate Object Schema    ${body}[data]    ${DATA_LCI_STATUS_RSP_SCHEMA}
    Validate Object Schema    ${body}[data][lci]    ${LCI_STATUS_SCHEMA}
    Validate Object Schema    ${body}[links]    ${LINK_SCHEMA}
    Should Be Equal    ${body}[data][lci][tickerSymbol]    ${ticker_symbol}
    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Call GET LCI Instrument
    [Documentation]    Calls the POM keyword GET LCI Instrument.
    [Arguments]    ${ticker_symbol}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    GET LCI Instrument    ${ticker_symbol}
    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Lci - Instrument - GET - By HTTP Status Code
    [Documentation]    Routes to the scenario keyword of this operation for the expected status TEST provided.
    [Arguments]    ${meuTicker}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    IF    '${meuHTTP}' == '200'
        GET Instrument By Ticker - Status Code 200    ${meuTicker}
    ELSE
        Fail    HTTP status code '${meuHTTP}' is not supported for this operation.
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
