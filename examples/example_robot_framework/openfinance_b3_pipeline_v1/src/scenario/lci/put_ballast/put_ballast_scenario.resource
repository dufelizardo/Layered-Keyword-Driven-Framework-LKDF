*** Settings ***
Resource    ../../../flow/lci/post_ballast/post_ballast_flow.resource
Resource    ../../../flow/lci/get_ballasts/get_ballasts_flow.resource
Resource    ../../../flow/lci/put_ballast/put_ballast_flow.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    SCENARIO composes the journey and forwards the data TEST provided (ADR-009). It makes no business
    decision, calls no POM keyword and asserts nothing itself.
    Modeling hypothesis: the specification does not require tickerSymbol when a ballast is registered. The
    functional independence of a ballast from an LCI is not defined in the contract and remains a
    modeling hypothesis of this example, so these journeys register the ballast without an LCI.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
LCI - BALLAST - PUT - EXISTING BALLAST
    [Documentation]    Existing-ballast journey: registers the ballast TEST provided, confirms it by ballastCreditCode and
    ...    scrContractCode, then updates it with the payload TEST provided.
    [Arguments]    ${meuSeed}    ${meuPayload}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${ballast_credit_code}=    POST Ballast - Create For Precondition    ${meuSeed}
    GET Ballasts - Confirm Ownership    ${ballast_credit_code}    ${meuSeed}
    Lci - Ballast - PUT - By HTTP Status Code    ${ballast_credit_code}    ${meuPayload}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
