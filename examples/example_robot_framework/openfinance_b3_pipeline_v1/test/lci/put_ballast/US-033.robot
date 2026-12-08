*** Settings ***
Resource    ../../../src/scenario/lci/put_ballast/put_ballast_scenario.resource
Resource    ../../../src/resource/config/driven/data_driven.resource
Suite Teardown    Close OpenFinance B3 Sessions
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
Metadata    Test Suite - US-033
Metadata    Test Suite Description        Updates a ballast (PUT /ballasts/{ballastCreditCode}).
Metadata    Test Suite Owner              Eduardo Felizardo Cândido
Metadata    Test Suite Version            1.0
Metadata    Test Suite Tags               PUT    OpenFinanceB3LCI    US-033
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
CT-001 - US-033: Validate PUT LCI Ballast - HTTP 204 NO CONTENT
    [Documentation]    Registers a ballast, confirms it, then updates it with the payload TEST provides; expects the documented
    ...    204 (InstrumentBallastPut).
    ...    Spec-derived and not verified against any implementation of the API: the expectations come
    ...    from examples/openFinance/pipelineb3v1lci.json; none of them has been observed on a server.
    [Tags]    PUT    InstrumentBallastPut    HTTP204
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    LCI - BALLAST - PUT - EXISTING BALLAST    ${lci_ballast_seed_204}    ${lci_ballast_update_204}    204
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
