*** Settings ***
Resource    ../../../pom/lci/post_instrument/post_instrument_pom.resource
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
POST Instrument - Status Code 201
    [Documentation]    Registers the LCI TEST provided (POST /instruments). Asserts the documented 201 and the LciRspPost
    ...    contract: data is required; inside it tickerSymbol is required (string) and operationCode is optional
    ...    (type checked only when present); the body's status is optional (integer when present). Before sending,
    ...    checks the payload against the LciReqPost contract; a mismatch fails with "Request data error".
    [Arguments]    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Validate Request Payload    ${payload}    ${LCI_REQ_POST_SCHEMA}
    ${response}=    Call POST LCI Instrument    ${payload}
    Should Be Equal As Integers    ${response.status_code}    201
    ${body}=    Set Variable    ${response.json()}
    Validate Object Schema    ${body}    ${LCI_RSP_POST_SCHEMA}
    Validate Object Schema    ${body}[data]    ${LCI_RSP_SCHEMA}
    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

POST Instrument - Create For Precondition
    [Documentation]    Registers the LCI TEST provided for a journey that needs it to exist (ADR-009), with the same
    ...    assertions as the 201 case, and returns data.tickerSymbol. operationCode is not returned: the contract
    ...    does not require it.
    [Arguments]    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    POST Instrument - Status Code 201    ${payload}
    RETURN    ${response.json()}[data][tickerSymbol]
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Call POST LCI Instrument
    [Documentation]    Calls the POM keyword POST LCI Instrument.
    [Arguments]    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    POST LCI Instrument    ${payload}
    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Lci - Instrument - POST - By HTTP Status Code
    [Documentation]    Routes to the scenario keyword of this operation for the expected status TEST provided.
    [Arguments]    ${meuPayload}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    IF    '${meuHTTP}' == '201'
        POST Instrument - Status Code 201    ${meuPayload}
    ELSE
        Fail    HTTP status code '${meuHTTP}' is not supported for this operation.
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
