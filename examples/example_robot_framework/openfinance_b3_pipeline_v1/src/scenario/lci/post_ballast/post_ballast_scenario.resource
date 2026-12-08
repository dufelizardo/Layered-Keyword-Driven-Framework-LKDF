*** Settings ***
Resource    ../../../flow/lci/post_ballast/post_ballast_flow.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    SCENARIO composes the journey and forwards the data TEST provided (ADR-009). It makes no business
    decision, calls no POM keyword and asserts nothing itself.
    Modeling hypothesis: the specification does not require tickerSymbol when a ballast is registered. The
    functional independence of a ballast from an LCI is not defined in the contract and remains a
    modeling hypothesis of this example, so these journeys register the ballast without an LCI.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
LCI - BALLAST - POST
    [Documentation]    Registers the ballast TEST provided (POST /ballasts).
    [Arguments]    ${meuPayload}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Lci - Ballast - POST - By HTTP Status Code    ${meuPayload}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
