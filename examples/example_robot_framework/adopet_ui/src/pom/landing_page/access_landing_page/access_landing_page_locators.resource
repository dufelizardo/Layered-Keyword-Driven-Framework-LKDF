*** Comments ***
    LOCATORS for the AdoPet landing page — a structure subordinate to POM (ADR-008). Only
    access_landing_page_pom.resource imports this file; FLOW, SCENARIO and TEST never read these values.
    Locators are structural (tag/class/attribute), not the expected texts themselves, so the FLOW assertions
    on those texts can actually fail. Structure confirmed against the live page on 2026-11-29.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Variables ***
${LANDING_PAGE_SECTION}              css=section.initial
${LANDING_PAGE_LOGO}                 css=section.initial img[alt="Logo AdoPet"]
${LANDING_PAGE_WELCOME_TITLE}        css=section.initial h3
${LANDING_PAGE_DESCRIPTION}          css=section.initial > p
${LANDING_PAGE_NAVIGATION_LINKS}     css=section.initial .home__buttons a
# {label} is replaced by the visible link text the visitor clicks (it comes from the TEST dataset).
${LANDING_PAGE_LINK_BY_LABEL}        css=section.initial .home__buttons a >> text="{label}"
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
