*** Settings ***
Library    RequestsLibrary
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Technical session for the B3 pipeline v1 LCI API (basePath /pipeline/b3/v1/lci in the spec).
    HOST_URL has no default value. The spec's host is the placeholder "Caminho_backend", which is not a
    destination. A run must pass --variable HOST_URL:<url>; without it, or with it empty, the session keyword
    fails before any connection is attempted.
    Exception to "no assertion in POM", stated explicitly: `Variable Should Exist` and `Should Not Be Empty` here
    are a technical configuration precondition of the session, not a functional assertion. They check how the
    run was configured, never the behavior of the API; every functional assertion stays in FLOW (ADR-003).
    Session lifecycle: the session is created once per suite, on the first call, and reused by every later call
    of that suite (Session Exists). The TEST suite closes it in its Suite Teardown (`Close OpenFinance B3
    Sessions`), a documented technical fixture (ADR-001), as the adopet_ui example does with its browser.
    The spec declares no securityDefinitions; its operations document 401, but no authentication mechanism is
    assumed here. No credential is stored in this example.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Variables ***
${BASE_URL}         /pipeline/b3/v1/lci
${CONTENT_TYPE}     application/json
# TLS certificate verification is on by default.
${TLS_VERIFY}       ${True}
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
Get OpenFinance B3 Session
    [Documentation]    Reuses the RequestsLibrary session for the LCI API when it already exists in this suite; otherwise
    ...    checks that HOST_URL is configured and not empty (technical precondition) and creates it.
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${exists}=    Session Exists    openfinance_b3_session
    IF    not ${exists}
        Variable Should Exist    $HOST_URL    HOST_URL must be configured before running this example.
        Should Not Be Empty    ${HOST_URL}    HOST_URL must not be empty.
        Create Session    openfinance_b3_session    ${HOST_URL}    verify=${TLS_VERIFY}
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Close OpenFinance B3 Sessions
    [Documentation]    Closes the RequestsLibrary sessions of this suite. Called by each TEST suite's Suite Teardown.
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Delete All Sessions
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
