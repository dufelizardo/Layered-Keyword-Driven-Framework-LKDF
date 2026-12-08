*** Settings ***
Library     Collections
Resource    ../../common/adopet_common.resource
Resource    access_landing_page_locators.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    POM — AdoPet landing page. Technical interaction and observed state only: every keyword either acts on
    the page or returns what it observed. No assertion and no business decision lives here — FLOW decides
    whether the observed state meets the requirement (ADR-003). Waits are technical synchronization.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
Landing Page POM - Open Landing Page
    [Documentation]    Navigates to the landing page and waits until its welcome section is rendered.
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Go To    ${ADOPET_BASE_URL}/
    Wait For Elements State    ${LANDING_PAGE_SECTION}    visible    timeout=10s
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Landing Page POM - Get Logo Visibility
    [Documentation]    Returns True if the AdoPet logo becomes visible within the timeout, False otherwise.
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${visible}=    Run Keyword And Return Status
    ...    Wait For Elements State    ${LANDING_PAGE_LOGO}    visible    timeout=10s
    RETURN    ${visible}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Landing Page POM - Get Welcome Title
    [Documentation]    Returns the text of the welcome title.
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${text}=    Get Text    ${LANDING_PAGE_WELCOME_TITLE}
    RETURN    ${text}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Landing Page POM - Get Description
    [Documentation]    Returns the text of the description paragraph below the welcome title.
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${text}=    Get Text    ${LANDING_PAGE_DESCRIPTION}
    RETURN    ${text}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Landing Page POM - Get Navigation Links
    [Documentation]    Returns a dictionary of every navigation link in the welcome section: visible label → href.
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${links}=    Create Dictionary
    ${elements}=    Get Elements    ${LANDING_PAGE_NAVIGATION_LINKS}
    FOR    ${element}    IN    @{elements}
        ${label}=    Get Text    ${element}
        ${href}=    Get Attribute    ${element}    href
        Set To Dictionary    ${links}    ${label}=${href}
    END
    RETURN    ${links}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Landing Page POM - Click Navigation Link
    [Documentation]    Clicks the navigation link with the given visible label, then waits until the landing
    ...    section is gone (technical synchronization for the client-side route change).
    [Arguments]    ${label}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${locator}=    Evaluate    $LANDING_PAGE_LINK_BY_LABEL.format(label=$label)
    Click    ${locator}
    Wait For Elements State    ${LANDING_PAGE_SECTION}    detached    timeout=10s
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Landing Page POM - Get Current Path
    [Documentation]    Returns the path of the current URL (e.g. /home), without scheme or host.
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${url}=    Get Url
    ${path}=    Evaluate    urllib.parse.urlparse($url).path    modules=urllib.parse
    RETURN    ${path}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
