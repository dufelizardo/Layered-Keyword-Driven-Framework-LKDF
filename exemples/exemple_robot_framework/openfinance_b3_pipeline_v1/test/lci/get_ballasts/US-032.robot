*** Settings ***
Resource    ../../../src/scenario/lci/get_ballasts/get_ballasts_scenario.resource
Resource    ../../../src/resource/config/driven/data_driven.resource
Suite Teardown    Close OpenFinance B3 Sessions
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
Metadata    Test Suite - US-032
Metadata    Test Suite Description        Reads ballasts by ballastCreditCode (GET /ballasts).
Metadata    Test Suite Owner              Eduardo Felizardo Cândido
Metadata    Test Suite Version            1.0
Metadata    Test Suite Tags               GET    OpenFinanceB3LCI    US-032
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
CT-001 - US-032: Validate GET LCI Ballasts - HTTP 200 OK
    [Documentation]    Registers a ballast, then reads ballasts filtered by the returned ballastCreditCode; expects the documented
    ...    200 (BallastsGet).
    ...    Spec-derived and not verified against any implementation of the API: the expectations come
    ...    from exemples/openFinance/pipelineb3v1lci.json; none of them has been observed on a server.
    [Tags]    GET    BallastsGet    HTTP200
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    LCI - BALLASTS - GET - EXISTING BALLAST    ${lci_ballast_seed_200}    200
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
