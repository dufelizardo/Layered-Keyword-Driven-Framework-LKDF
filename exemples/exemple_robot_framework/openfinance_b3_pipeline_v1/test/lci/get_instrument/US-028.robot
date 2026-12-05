*** Settings ***
Resource    ../../../src/scenario/lci/get_instrument/get_instrument_scenario.resource
Resource    ../../../src/resource/config/driven/data_driven.resource
Suite Teardown    Close OpenFinance B3 Sessions
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
Metadata    Test Suite - US-028
Metadata    Test Suite Description        Reads an LCI by tickerSymbol (GET /instruments/{tickerSymbol}).
Metadata    Test Suite Owner              Eduardo Felizardo Cândido
Metadata    Test Suite Version            1.0
Metadata    Test Suite Tags               GET    OpenFinanceB3LCI    US-028
Metadata    Test Suite Created On         2026-12-05
Metadata    Test Suite Last Modified      XXXX-XX-XX
Metadata    Project                       Layered Keyword Driven Framework (LKDF)
Metadata    Contract                      exemples/openFinance/pipelineb3v1lci.json
Metadata    Verification                  spec-derived, not verified against an implementation
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Variables ***
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Test Cases ***
CT-001 - US-028: Validate GET LCI Instrument By Ticker - HTTP 200 OK
    [Documentation]    Registers an LCI, then reads it by the returned tickerSymbol; expects the documented 200
    ...    (AnalyticalInstrumentGet).
    ...    Spec-derived and not verified against any implementation of the API: the expectations come
    ...    from exemples/openFinance/pipelineb3v1lci.json; none of them has been observed on a server.
    [Tags]    GET    AnalyticalInstrumentGet    HTTP200
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    LCI - INSTRUMENT - GET - EXISTING INSTRUMENT    ${lci_instrument_seed_200}    200
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
