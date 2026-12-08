*** Settings ***
Library     Collections
Resource    ../../../pom/landing_page/access_landing_page/access_landing_page_pom.resource
Resource    ../../common/schema_validation_flow.resource
Resource    ../../../resource/config/schema/schema.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    FLOW — AdoPet landing page. Owns every functional assertion of US-001 (ADR-003) and uses only the data it
    receives from TEST through SCENARIO (ADR-004): expected texts, expected links and destinations all arrive
    as datasets. FLOW calls POM keywords only — no Browser keyword, no locator (README §4.1, prohibition 3).
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
Visitor Opens The Landing Page
    [Documentation]    Starts the journey on the AdoPet landing page.
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Landing Page POM - Open Landing Page
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Landing Page Should Display The Welcome Content
    [Documentation]    The logo is visible and the welcome title and description match the expected content.
    [Arguments]    ${expected_content}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Validate Object Schema    ${expected_content}    ${LANDING_PAGE_CONTENT_SCHEMA}

    ${logo_visible}=    Landing Page POM - Get Logo Visibility
    Should Be True    ${logo_visible}    msg=The AdoPet logo is not visible on the landing page.

    ${title}=    Landing Page POM - Get Welcome Title
    Should Be Equal    ${title}    ${expected_content}[welcome_title]

    ${description}=    Landing Page POM - Get Description
    Should Be Equal    ${description}    ${expected_content}[description]
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Landing Page Should Offer The Navigation Links
    [Documentation]    The welcome section offers exactly the expected links (visible label → target path).
    [Arguments]    ${expected_links}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Validate Mapping Schema    ${expected_links}    ${LANDING_PAGE_LINKS_SCHEMA}

    ${links}=    Landing Page POM - Get Navigation Links
    Dictionaries Should Be Equal    ${links}    ${expected_links}
    ...    msg=The landing page navigation links differ from the expected ones.
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Visitor Selects The Landing Page Link
    [Documentation]    Clicks the link named in the navigation case.
    [Arguments]    ${navigation_case}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Validate Object Schema    ${navigation_case}    ${LANDING_PAGE_NAVIGATION_CASE_SCHEMA}
    Landing Page POM - Click Navigation Link    ${navigation_case}[link_label]
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Visitor Should Land On The Expected Page
    [Documentation]    After the click, the visitor is on the exact destination path of the navigation case.
    ...    Staying on the landing page, or landing anywhere else, fails the test.
    [Arguments]    ${navigation_case}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Validate Object Schema    ${navigation_case}    ${LANDING_PAGE_NAVIGATION_CASE_SCHEMA}

    ${path}=    Landing Page POM - Get Current Path
    Should Be Equal    ${path}    ${navigation_case}[expected_path]
    ...    msg=Expected to land on ${navigation_case}[expected_path] after clicking "${navigation_case}[link_label]", but the current path is ${path}.
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
