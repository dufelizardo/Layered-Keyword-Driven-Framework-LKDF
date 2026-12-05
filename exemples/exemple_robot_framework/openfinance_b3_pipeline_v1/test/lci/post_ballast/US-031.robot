*** Settings ***
Resource    ../../../src/scenario/lci/post_ballast/post_ballast_scenario.resource
Resource    ../../../src/resource/config/driven/data_driven.resource
Suite Teardown    Close OpenFinance B3 Sessions
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
Metadata    Test Suite - US-031
Metadata    Test Suite Description        Registers a ballast (POST /ballasts).
Metadata    Test Suite Owner              Eduardo Felizardo Cândido
Metadata    Test Suite Version            1.0
Metadata    Test Suite Tags               POST    OpenFinanceB3LCI    US-031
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
CT-001 - US-031: Validate POST LCI Ballast - HTTP 201 CREATED
    [Documentation]    Registers the ballast TEST provides and expects the documented 201 (BallastPost).
    ...    Spec-derived and not verified against any implementation of the API: the expectations come
    ...    from exemples/openFinance/pipelineb3v1lci.json; none of them has been observed on a server.
    [Tags]    POST    BallastPost    HTTP201
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    LCI - BALLAST - POST    ${lci_ballast_new_201}    201
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
