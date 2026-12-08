*** Settings ***
Resource    ../../../flow/lci/post_instrument/post_instrument_flow.resource
Resource    ../../../flow/lci/get_instrument/get_instrument_flow.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    SCENARIO composes the journey and forwards the data TEST provided (ADR-009). It makes no business
    decision, calls no POM keyword and asserts nothing itself.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
LCI - INSTRUMENT - GET - EXISTING INSTRUMENT
    [Documentation]    Existing-instrument journey: registers the LCI TEST provided, then reads it by the tickerSymbol the
    ...    registration returned.
    [Arguments]    ${meuSeed}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${ticker_symbol}=    POST Instrument - Create For Precondition    ${meuSeed}
    Lci - Instrument - GET - By HTTP Status Code    ${ticker_symbol}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
