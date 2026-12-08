*** Settings ***
Resource    ../../../pom/lci/delete_ballast/delete_ballast_pom.resource
Resource    ../../common/schema_validation_flow.resource
Resource    ../../../resource/config/schema/schema.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Data (ADR-004): every value this FLOW sends arrives as an argument selected by TEST and forwarded by
    SCENARIO; this FLOW does not build or choose data. It never calls the FLOW of another operation
    (ADR-009).
    Spec-derived and not verified against any implementation of the API: the expectations come
    from examples/openFinance/pipelineb3v1lci.json; none of them has been observed on a server.
    The spec documents 200 described as "No Content" and also declares a response schema
    (InstrumentBallastDeleteRspDelete); only the status is asserted (see the README, "Spec observations").
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
DELETE Ballast - Status Code 200
    [Documentation]    Deletes the ballast (DELETE /ballasts/{ballastCreditCode}/{otcIssuerAccountCode}) with the issuer account
    ...    received and asserts the documented 200.
    [Arguments]    ${ballast_credit_code}    ${otc_issuer_account_code}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call DELETE LCI Ballast    ${ballast_credit_code}    ${otc_issuer_account_code}
    Should Be Equal As Integers    ${response.status_code}    200
    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Call DELETE LCI Ballast
    [Documentation]    Calls the POM keyword DELETE LCI Ballast.
    [Arguments]    ${ballast_credit_code}    ${otc_issuer_account_code}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    DELETE LCI Ballast    ${ballast_credit_code}    ${otc_issuer_account_code}
    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Lci - Ballast - DELETE - By HTTP Status Code
    [Documentation]    Routes to the scenario keyword of this operation for the expected status TEST provided.
    [Arguments]    ${meuBallastCreditCode}    ${meuAccount}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    IF    '${meuHTTP}' == '200'
        DELETE Ballast - Status Code 200    ${meuBallastCreditCode}    ${meuAccount}
    ELSE
        Fail    HTTP status code '${meuHTTP}' is not supported for this operation.
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
