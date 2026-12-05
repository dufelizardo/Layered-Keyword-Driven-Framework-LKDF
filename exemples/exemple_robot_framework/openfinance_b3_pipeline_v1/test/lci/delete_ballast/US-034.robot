*** Settings ***
Resource    ../../../src/scenario/lci/delete_ballast/delete_ballast_scenario.resource
Resource    ../../../src/resource/config/driven/data_driven.resource
Suite Teardown    Close OpenFinance B3 Sessions
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
Metadata    Test Suite - US-034
Metadata    Test Suite Description        Deletes a ballast (DELETE /ballasts/{ballastCreditCode}/{otcIssuerAccountCode}).
Metadata    Test Suite Owner              Eduardo Felizardo Cândido
Metadata    Test Suite Version            1.0
Metadata    Test Suite Tags               DELETE    OpenFinanceB3LCI    US-034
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
CT-001 - US-034: Validate DELETE LCI Ballast - HTTP 200 OK
    [Documentation]    Registers a ballast, confirms it, then deletes it with the issuer account of the same payload; expects the
    ...    documented 200 (InstrumentBallastDelete).
    ...    Spec-derived and not verified against any implementation of the API: the expectations come
    ...    from exemples/openFinance/pipelineb3v1lci.json; none of them has been observed on a server.
    [Tags]    DELETE    InstrumentBallastDelete    HTTP200
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    LCI - BALLAST - DELETE - EXISTING BALLAST    ${lci_ballast_seed_delete_200}    200
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
