*** Settings ***
Resource    ../../../flow/lci/post_ballast/post_ballast_flow.resource
Resource    ../../../flow/lci/get_ballasts/get_ballasts_flow.resource
Resource    ../../../flow/lci/delete_ballast/delete_ballast_flow.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    SCENARIO composes the journey and forwards the data TEST provided (ADR-009). It makes no business
    decision, calls no POM keyword and asserts nothing itself.
    Modeling hypothesis: the specification does not require tickerSymbol when a ballast is registered. The
    functional independence of a ballast from an LCI is not defined in the contract and remains a
    modeling hypothesis of this example, so these journeys register the ballast without an LCI.
    The DELETE uses the otcIssuerAccountCode of the same payload the journey registered; SCENARIO only reads
    that field and forwards it, so creation and deletion use the same issuer account.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
LCI - BALLAST - DELETE - EXISTING BALLAST
    [Documentation]    Existing-ballast journey: registers the ballast TEST provided, confirms it by ballastCreditCode and
    ...    scrContractCode, then deletes it with the issuer account of that same payload.
    [Arguments]    ${meuSeed}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${ballast_credit_code}=    POST Ballast - Create For Precondition    ${meuSeed}
    GET Ballasts - Confirm Ownership    ${ballast_credit_code}    ${meuSeed}
    ${otc_issuer_account_code}=    Set Variable    ${meuSeed}[data][ballast][otcIssuerAccountCode]
    Lci - Ballast - DELETE - By HTTP Status Code    ${ballast_credit_code}    ${otc_issuer_account_code}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
