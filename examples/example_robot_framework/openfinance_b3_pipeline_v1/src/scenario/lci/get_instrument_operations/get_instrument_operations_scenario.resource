*** Settings ***
Resource    ../../../flow/lci/post_instrument/post_instrument_flow.resource
Resource    ../../../flow/lci/get_instrument_operations/get_instrument_operations_flow.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    SCENARIO composes the journey and forwards the data TEST provided (ADR-009). It makes no business
    decision, calls no POM keyword and asserts nothing itself.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
LCI - INSTRUMENT OPERATIONS - GET - EXISTING INSTRUMENT
    [Documentation]    Existing-instrument journey: registers the LCI TEST provided, then reads its operations with the
    ...    tickerSymbol the registration returned and the query TEST provided.
    [Arguments]    ${meuSeed}    ${meuQuery}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${ticker_symbol}=    POST Instrument - Create For Precondition    ${meuSeed}
    Lci - Instrument Operations - GET - By HTTP Status Code    ${ticker_symbol}    ${meuQuery}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
