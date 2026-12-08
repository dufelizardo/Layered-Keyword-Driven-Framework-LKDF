*** Settings ***
Library    RequestsLibrary
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Variables ***
${HOST_URL}    https://petstore31.swagger.io
${BASE_URL}    /api/v31
# TLS certificate verification is on by default. On a network that intercepts TLS, pass the CA bundle
# path instead of disabling it: --variable TLS_VERIFY:<path/to/ca-bundle.pem>
${TLS_VERIFY}    ${True}
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
Get Petstore V31 Session
    [Documentation]    Creates (or reuses) the shared RequestsLibrary session for the Petstore OpenAPI 3.1 API.
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Create Session    petstore_v31_session    ${HOST_URL}    verify=${TLS_VERIFY}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
