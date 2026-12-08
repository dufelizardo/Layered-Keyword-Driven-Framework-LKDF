*** Settings ***
Resource    ../../../flow/lci/post_instrument/post_instrument_flow.resource
Resource    ../../../flow/lci/put_instrument_lot/put_instrument_lot_flow.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    SCENARIO composes the journey and forwards the data TEST provided (ADR-009). It makes no business
    decision, calls no POM keyword and asserts nothing itself.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
LCI - INSTRUMENT LOT - PUT - EXISTING INSTRUMENT
    [Documentation]    Existing-instrument journey: registers the LCI TEST provided, then links the lot TEST provided to the
    ...    tickerSymbol the registration returned.
    [Arguments]    ${meuSeed}    ${meuLot}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${ticker_symbol}=    POST Instrument - Create For Precondition    ${meuSeed}
    Lci - Instrument Lot - PUT - By HTTP Status Code    ${ticker_symbol}    ${meuLot}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
