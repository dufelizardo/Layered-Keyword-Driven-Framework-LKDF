*** Settings ***
Library    RequestsLibrary
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Technical session for the B3 pipeline v1 LCI API (basePath /pipeline/b3/v1/lci in the spec).
    HOST_URL has no default value. The spec's host is the placeholder "Caminho_backend", which is not a
    destination. A run must pass --variable HOST_URL:<url>; without it, or with it empty, the session keyword
    fails before any connection is attempted. These two checks are a technical configuration precondition,
    not a functional assertion.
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
    [Documentation]    Creates (or reuses) the RequestsLibrary session for the LCI API, after checking that HOST_URL is
    ...    configured and not empty.
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Variable Should Exist    $HOST_URL    HOST_URL must be configured before running this example.
    Should Not Be Empty    ${HOST_URL}    HOST_URL must not be empty.
    Create Session    openfinance_b3_session    ${HOST_URL}    verify=${TLS_VERIFY}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
