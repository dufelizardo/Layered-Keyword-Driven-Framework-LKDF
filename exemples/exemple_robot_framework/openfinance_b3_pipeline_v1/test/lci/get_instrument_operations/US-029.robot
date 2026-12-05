*** Settings ***
Resource    ../../../src/scenario/lci/get_instrument_operations/get_instrument_operations_scenario.resource
Resource    ../../../src/resource/config/driven/data_driven.resource
Suite Teardown    Close OpenFinance B3 Sessions
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
Metadata    Test Suite - US-029
Metadata    Test Suite Description        Reads the operations of an LCI (GET /instruments/{tickerSymbol}/operations).
Metadata    Test Suite Owner              Eduardo Felizardo Cândido
Metadata    Test Suite Version            1.0
Metadata    Test Suite Tags               GET    OpenFinanceB3LCI    US-029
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
CT-001 - US-029: Validate GET LCI Instrument Operations - HTTP 200 OK
    [Documentation]    Registers an LCI, then reads its operations with the returned tickerSymbol and the tradeDate query TEST
    ...    provides; expects the documented 200 (OperationGet).
    ...    Spec-derived and not verified against any implementation of the API: the expectations come
    ...    from exemples/openFinance/pipelineb3v1lci.json; none of them has been observed on a server.
    [Tags]    GET    OperationGet    HTTP200
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    LCI - INSTRUMENT OPERATIONS - GET - EXISTING INSTRUMENT    ${lci_operations_seed_200}    ${lci_operations_query_200}    200
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
