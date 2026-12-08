*** Settings ***
Resource    ../../../src/scenario/lci/post_instrument/post_instrument_scenario.resource
Resource    ../../../src/resource/config/driven/data_driven.resource
Suite Teardown    Close OpenFinance B3 Sessions
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
Metadata    Test Suite - US-027
Metadata    Test Suite Description        Registers an LCI (POST /instruments).
Metadata    Test Suite Owner              Eduardo Felizardo Cândido
Metadata    Test Suite Version            1.0
Metadata    Test Suite Tags               POST    OpenFinanceB3LCI    US-027
Metadata    Test Suite Created On         2026-12-05
Metadata    Test Suite Last Modified      XXXX-XX-XX
Metadata    Project                       Layered Keyword Driven Framework (LKDF)
Metadata    Contract                      examples/openFinance/pipelineb3v1lci.json
Metadata    Verification                  spec-derived, not verified against an implementation
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Variables ***
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Test Cases ***
CT-001 - US-027: Validate POST LCI Instrument - HTTP 201 CREATED
    [Documentation]    Registers the LCI TEST provides and expects the documented 201 (InstrumentPost).
    ...    Spec-derived and not verified against any implementation of the API: the expectations come
    ...    from examples/openFinance/pipelineb3v1lci.json; none of them has been observed on a server.
    [Tags]    POST    InstrumentPost    HTTP201
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    LCI - INSTRUMENT - POST    ${lci_instrument_new_201}    201
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
