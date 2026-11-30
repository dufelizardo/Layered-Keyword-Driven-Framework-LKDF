*** Settings ***
Library    Browser
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    AdoPet browser session (POM common). Every POM resource of this example imports this file instead of
    opening the browser itself. Open/Close are called by the TEST suite's Suite Setup/Teardown — a documented
    composition mechanism (ADR-001, see this example's README): it provisions the browser without bypassing
    the functional journey, which still runs TEST → SCENARIO → FLOW → POM.
    Run with a visible browser: ./run_tests.sh --variable HEADLESS:False
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Variables ***
${ADOPET_BASE_URL}    https://adopet-frontend-cypress.vercel.app
${HEADLESS}           ${True}
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
Open Adopet Browser
    [Documentation]    Opens a Chromium browser with one empty page; each journey navigates on its own.
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    New Browser    chromium    headless=${HEADLESS}
    New Page    about:blank
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Close Adopet Browser
    [Documentation]    Closes the browser opened by Open Adopet Browser.
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Close Browser
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
