*** Settings ***
Library    RequestsLibrary
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Variables ***
${HOST_URL}    https://petstore.swagger.io
${BASE_URL}    /v2
# TLS certificate verification is on by default. On a network that intercepts TLS, pass the CA bundle
# path instead of disabling it: --variable TLS_VERIFY:<path/to/ca-bundle.pem>
${TLS_VERIFY}    ${True}
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
Get Petstore V2 Session
    [Documentation]    Creates (or reuses) the shared RequestsLibrary session for the Petstore v2 API.
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Create Session    petstore_v2_session    ${HOST_URL}    verify=${TLS_VERIFY}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
