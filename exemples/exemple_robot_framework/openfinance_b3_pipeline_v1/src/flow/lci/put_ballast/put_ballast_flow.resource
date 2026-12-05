*** Settings ***
Resource    ../../../pom/lci/put_ballast/put_ballast_pom.resource
Resource    ../../common/schema_validation_flow.resource
Resource    ../../../resource/config/schema/schema.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Data (ADR-004): every value this FLOW sends arrives as an argument selected by TEST and forwarded by
    SCENARIO; this FLOW does not build or choose data. It never calls the FLOW of another operation
    (ADR-009).
    Spec-derived and not verified against any implementation of the API: the expectations come
    from exemples/openFinance/pipelineb3v1lci.json; none of them has been observed on a server.
    The spec documents 204 for this operation and also declares a response schema (BallastRspPut); a 204
    carries no body, so only the status is asserted (see the README, "Spec observations").
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
PUT Ballast - Status Code 204
    [Documentation]    Updates the ballast (PUT /ballasts/{ballastCreditCode}) with the payload TEST provided and asserts the
    ...    documented 204. Before sending, checks the payload against the BallastReqPut contract; a mismatch fails
    ...    with "Request data error".
    [Arguments]    ${ballast_credit_code}    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Validate Request Payload    ${payload}    ${BALLAST_REQ_PUT_SCHEMA}
    ${response}=    Call PUT LCI Ballast    ${ballast_credit_code}    ${payload}
    Should Be Equal As Integers    ${response.status_code}    204
    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Call PUT LCI Ballast
    [Documentation]    Calls the POM keyword PUT LCI Ballast.
    [Arguments]    ${ballast_credit_code}    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    PUT LCI Ballast    ${ballast_credit_code}    ${payload}
    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Lci - Ballast - PUT - By HTTP Status Code
    [Documentation]    Routes to the scenario keyword of this operation for the expected status TEST provided.
    [Arguments]    ${meuBallastCreditCode}    ${meuPayload}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    IF    '${meuHTTP}' == '204'
        PUT Ballast - Status Code 204    ${meuBallastCreditCode}    ${meuPayload}
    ELSE
        Fail    HTTP status code '${meuHTTP}' is not supported for this operation.
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
