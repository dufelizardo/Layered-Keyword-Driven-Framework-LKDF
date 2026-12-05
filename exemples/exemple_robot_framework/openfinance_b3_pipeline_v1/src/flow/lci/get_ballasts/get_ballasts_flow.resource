*** Settings ***
Resource    ../../../pom/lci/get_ballasts/get_ballasts_pom.resource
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
GET Ballasts - Status Code 200
    [Documentation]    Reads ballasts filtered by the ballastCreditCode received (GET /ballasts?ballastCreditCode=...). Asserts
    ...    the documented 200, the required fields of BallastRspGet (data, links; data.ballasts as a list whose
    ...    items carry the required Ballasts fields; the five links), and that one item has that ballastCreditCode.
    [Arguments]    ${ballast_credit_code}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${query}=    Create Dictionary    ballastCreditCode=${ballast_credit_code}
    ${response}=    Call GET LCI Ballasts    ${query}
    Should Be Equal As Integers    ${response.status_code}    200
    ${body}=    Set Variable    ${response.json()}
    Validate Object Schema    ${body}    ${BALLAST_RSP_GET_SCHEMA}
    Validate Object Schema    ${body}[data]    ${DATA_BALLASTS_RSP_SCHEMA}
    Validate Array Schema    ${body}[data][ballasts]    ${BALLASTS_SCHEMA}
    Validate Object Schema    ${body}[links]    ${LINK_SCHEMA}
    ${codes}=    Evaluate    [b.get('ballastCreditCode') for b in $body['data']['ballasts']]
    Should Contain    ${codes}    ${ballast_credit_code}
    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

GET Ballasts - Confirm Ownership
    [Documentation]    Before a journey changes or deletes the ballast it registered, reads it back by ballastCreditCode and
    ...    requires an item with that ballastCreditCode and the scrContractCode of the payload the journey sent
    ...    (a business identifier of the contract, synthetic and unique per dataset). If no item matches, the
    ...    journey stops here and nothing is changed or deleted. This lowers the risk of acting on another record;
    ...    it does not prove that the code is exclusive.
    [Arguments]    ${ballast_credit_code}    ${payload}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${query}=    Create Dictionary    ballastCreditCode=${ballast_credit_code}
    ${response}=    Call GET LCI Ballasts    ${query}
    Should Be Equal As Integers    ${response.status_code}    200
    ${expected}=    Set Variable    ${payload}[data][scr][scrContractCode]
    ${matches}=    Evaluate    [b for b in ($response.json().get('data') or {}).get('ballasts') or [] if b.get('ballastCreditCode') == $ballast_credit_code and b.get('scrContractCode') == $expected]
    Should Not Be Empty    ${matches}
    ...    msg=Ownership not confirmed: no ballast ${ballast_credit_code} with scrContractCode ${expected}.
    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Call GET LCI Ballasts
    [Documentation]    Calls the POM keyword GET LCI Ballasts.
    [Arguments]    ${query}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    GET LCI Ballasts    ${query}
    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Lci - Ballasts - GET - By HTTP Status Code
    [Documentation]    Routes to the scenario keyword of this operation for the expected status TEST provided.
    [Arguments]    ${meuBallastCreditCode}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    IF    '${meuHTTP}' == '200'
        GET Ballasts - Status Code 200    ${meuBallastCreditCode}
    ELSE
        Fail    HTTP status code '${meuHTTP}' is not supported for this operation.
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
