*** Settings ***
Resource    ../../../pom/lci/post_ballast/post_ballast_pom.resource
Resource    ../../common/schema_validation_flow.resource
Resource    ../../../resource/config/schema/schema.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Data (ADR-004): every value this FLOW sends arrives as an argument selected by TEST and forwarded by
    SCENARIO; this FLOW does not build or choose data. It never calls the FLOW of another operation
    (ADR-009).
    Spec-derived and not verified against any implementation of the API: the expectations come
    from exemples/openFinance/pipelineb3v1lci.json; none of them has been observed on a server.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
POST Ballast - Status Code 201
    [Documentation]    Registers the ballast TEST provided (POST /ballasts). Asserts the documented 201 and the BallastRspPost
    ...    contract: data is required; inside it ballastCreditCode is required (string). Before sending, checks the
    ...    payload against the BallastReqPost contract; a mismatch fails with "Request data error".
    [Arguments]    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Validate Request Payload    ${payload}    ${BALLAST_REQ_POST_SCHEMA}
    ${response}=    Call POST LCI Ballast    ${payload}
    Should Be Equal As Integers    ${response.status_code}    201
    ${body}=    Set Variable    ${response.json()}
    Validate Object Schema    ${body}    ${BALLAST_RSP_POST_SCHEMA}
    Validate Object Schema    ${body}[data]    ${DATA_BALLAST_RSP_SCHEMA}
    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

POST Ballast - Create For Precondition
    [Documentation]    Registers the ballast TEST provided for a journey that needs it to exist (ADR-009), with the same
    ...    assertions as the 201 case, and returns data.ballastCreditCode.
    [Arguments]    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    POST Ballast - Status Code 201    ${payload}
    RETURN    ${response.json()}[data][ballastCreditCode]
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Call POST LCI Ballast
    [Documentation]    Calls the POM keyword POST LCI Ballast.
    [Arguments]    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    POST LCI Ballast    ${payload}
    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Lci - Ballast - POST - By HTTP Status Code
    [Documentation]    Routes to the scenario keyword of this operation for the expected status TEST provided.
    [Arguments]    ${meuPayload}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    IF    '${meuHTTP}' == '201'
        POST Ballast - Status Code 201    ${meuPayload}
    ELSE
        Fail    HTTP status code '${meuHTTP}' is not supported for this operation.
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
