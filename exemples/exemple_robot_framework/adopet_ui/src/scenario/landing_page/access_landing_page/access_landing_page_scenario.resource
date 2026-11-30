*** Settings ***
Resource    ../../../flow/landing_page/access_landing_page/access_landing_page_flow.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    SCENARIO — AdoPet landing page journeys. Each keyword composes a multi-step journey as a declarative
    sequence of FLOW keywords and forwards the datasets it received from TEST. It invokes FLOW validation
    keywords at the right point of the journey (ADR-003), but makes no decision, holds no data, asserts
    nothing itself, and never calls POM.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
LANDING PAGE - VIEW WELCOME CONTENT
    [Documentation]    The visitor opens the landing page and sees the welcome content and navigation links.
    [Arguments]    ${expected_content}    ${expected_links}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Given Visitor Opens The Landing Page
    Then Landing Page Should Display The Welcome Content    ${expected_content}
    And Landing Page Should Offer The Navigation Links    ${expected_links}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

LANDING PAGE - NAVIGATE FROM LANDING PAGE
    [Documentation]    The visitor opens the landing page, selects a link and lands on its destination page.
    [Arguments]    ${navigation_case}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Given Visitor Opens The Landing Page
    When Visitor Selects The Landing Page Link    ${navigation_case}
    Then Visitor Should Land On The Expected Page    ${navigation_case}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
