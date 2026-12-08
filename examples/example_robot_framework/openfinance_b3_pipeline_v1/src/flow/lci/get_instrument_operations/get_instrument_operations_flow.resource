*** Settings ***
Resource    ../../../pom/lci/get_instrument_operations/get_instrument_operations_pom.resource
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
GET Instrument Operations - Status Code 200
    [Documentation]    Reads the operations of an LCI (GET /instruments/{tickerSymbol}/operations) with the query TEST
    ...    provided. Asserts the documented 200 and the required fields of OperationRspGet (data, links;
    ...    data.operations as a list whose items carry the required Operation fields; the five links). It does not
    ...    assert which operations are returned: the contract does not relate the query to the LCI's registration.
    [Arguments]    ${ticker_symbol}    ${query}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call GET LCI Instrument Operations    ${ticker_symbol}    ${query}
    Should Be Equal As Integers    ${response.status_code}    200
    ${body}=    Set Variable    ${response.json()}
    Validate Object Schema    ${body}    ${OPERATION_RSP_GET_SCHEMA}
    Validate Object Schema    ${body}[data]    ${DATA_OPERATION_RSP_SCHEMA}
    Validate Array Schema    ${body}[data][operations]    ${OPERATION_SCHEMA}
    Validate Object Schema    ${body}[links]    ${LINK_SCHEMA}
    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Call GET LCI Instrument Operations
    [Documentation]    Calls the POM keyword GET LCI Instrument Operations.
    [Arguments]    ${ticker_symbol}    ${query}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    GET LCI Instrument Operations    ${ticker_symbol}    ${query}
    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Lci - Instrument Operations - GET - By HTTP Status Code
    [Documentation]    Routes to the scenario keyword of this operation for the expected status TEST provided.
    [Arguments]    ${meuTicker}    ${meuQuery}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    IF    '${meuHTTP}' == '200'
        GET Instrument Operations - Status Code 200    ${meuTicker}    ${meuQuery}
    ELSE
        Fail    HTTP status code '${meuHTTP}' is not supported for this operation.
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
