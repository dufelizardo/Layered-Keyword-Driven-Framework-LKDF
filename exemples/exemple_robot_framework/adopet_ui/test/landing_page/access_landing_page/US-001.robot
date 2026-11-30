*** Settings ***
Resource    ../../../src/scenario/landing_page/access_landing_page/access_landing_page_scenario.resource
Resource    ../../../src/resource/config/driven/data_driven.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# Composition mechanism (ADR-001): the browser is provisioned by the pom/common session keywords around the suite.
# It does not bypass the journey — every test case still runs TEST → SCENARIO → FLOW → POM.
Suite Setup       Open Adopet Browser
Suite Teardown    Close Adopet Browser
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
Metadata    Test Suite - US-001
Metadata    Test Suite Description        This test suite validates the AdoPet landing page: its welcome content and its navigation links.
Metadata    Test Suite Owner              Eduardo Felizardo Candido
Metadata    Test Suite Version            2.0
Metadata    Test Suite Tags               UI    AccessLandingPage    AdoPet    US-001
Metadata    Test Suite Created On         2026-09-05
Metadata    Test Suite Last Modified      2026-11-30
Metadata    Project                       Layered Keyword Driven Framework (LKDF)
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Test Cases ***
CT-001 - US-001: Validate Access Landing Page - Welcome Content
    [Documentation]    Test case to validate that the landing page shows the logo, the welcome texts and exactly
    ...    the expected navigation links.
    [Tags]    UI    AccessLandingPage    WelcomeContent    smoke
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    LANDING PAGE - VIEW WELCOME CONTENT    ${landing_page_expected_content}    ${landing_page_expected_links}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

CT-002 - US-001: Validate Access Landing Page - Navigate To Home
    [Documentation]    Test case to validate that "Ver pets disponíveis para adoção" leads to the adopter home page.
    [Tags]    UI    AccessLandingPage    NavigateToHome    smoke
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    LANDING PAGE - NAVIGATE FROM LANDING PAGE    ${landing_page_to_home}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

CT-003 - US-001: Validate Access Landing Page - Navigate To Login
    [Documentation]    Test case to validate that "Fazer login" leads to the adopter login page.
    [Tags]    UI    AccessLandingPage    NavigateToLogin
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    LANDING PAGE - NAVIGATE FROM LANDING PAGE    ${landing_page_to_login}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

CT-004 - US-001: Validate Access Landing Page - Navigate To Registration
    [Documentation]    Test case to validate that "Cadastrar" leads to the adopter registration page.
    [Tags]    UI    AccessLandingPage    NavigateToRegistration    smoke
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    LANDING PAGE - NAVIGATE FROM LANDING PAGE    ${landing_page_to_registration}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
