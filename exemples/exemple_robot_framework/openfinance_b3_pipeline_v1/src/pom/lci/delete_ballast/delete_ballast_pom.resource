*** Settings ***
Resource    ../../common/openfinance_b3_common.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Raw HTTP call only, no assertion. Spec: exemples/openFinance/pipelineb3v1lci.json.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Variables ***
${LCI_BALLAST_DELETE_ENDPOINT}    /ballasts
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
DELETE LCI Ballast
    [Documentation]    Sends DELETE /ballasts/{ballastCreditCode}/{otcIssuerAccountCode} (operationId InstrumentBallastDelete) and
    ...    returns the response.
    [Arguments]    ${ballast_credit_code}    ${otc_issuer_account_code}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Get OpenFinance B3 Session

    ${response}=    DELETE On Session
    ...    openfinance_b3_session
    ...    ${BASE_URL}${LCI_BALLAST_DELETE_ENDPOINT}/${ballast_credit_code}/${otc_issuer_account_code}
    ...    expected_status=ANY

    Log    ${response.status_code}
    Log    ${response.text}

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
