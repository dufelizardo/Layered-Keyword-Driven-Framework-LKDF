*** Settings ***
Resource    ../../../flow/lci/post_instrument/post_instrument_flow.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    SCENARIO composes the journey and forwards the data TEST provided (ADR-009). It makes no business
    decision, calls no POM keyword and asserts nothing itself.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
LCI - INSTRUMENT - POST
    [Documentation]    Registers the LCI TEST provided (POST /instruments).
    [Arguments]    ${meuPayload}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Lci - Instrument - POST - By HTTP Status Code    ${meuPayload}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
