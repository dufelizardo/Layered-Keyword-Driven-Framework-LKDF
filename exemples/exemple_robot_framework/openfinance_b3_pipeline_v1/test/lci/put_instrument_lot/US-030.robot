*** Settings ***
Resource    ../../../src/scenario/lci/put_instrument_lot/put_instrument_lot_scenario.resource
Resource    ../../../src/resource/config/driven/data_driven.resource
Suite Teardown    Close OpenFinance B3 Sessions
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
Metadata    Test Suite - US-030
Metadata    Test Suite Description        Links a lot to an LCI (PUT /instruments/{tickerSymbol}/{lotNumber}).
Metadata    Test Suite Owner              Eduardo Felizardo Cândido
Metadata    Test Suite Version            1.0
Metadata    Test Suite Tags               PUT    OpenFinanceB3LCI    US-030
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
CT-001 - US-030: Validate PUT LCI Instrument Lot - HTTP 200 OK
    [Documentation]    Registers an LCI, then links the lot TEST provides to the returned tickerSymbol; expects the documented
    ...    200 (InstrumentLotPut).
    ...    Spec-derived and not verified against any implementation of the API: the expectations come
    ...    from exemples/openFinance/pipelineb3v1lci.json; none of them has been observed on a server.
    [Tags]    PUT    InstrumentLotPut    HTTP200
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    LCI - INSTRUMENT LOT - PUT - EXISTING INSTRUMENT    ${lci_lot_seed_200}    ${lci_lot_number_200}    200
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
