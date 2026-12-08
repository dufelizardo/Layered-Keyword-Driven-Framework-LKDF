*** Settings ***
Library    RequestsLibrary
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Variables ***
${HOST_URL}    https://viacep.com.br
# TLS certificate verification is on by default. On a network that intercepts TLS, pass the CA bundle
# path instead of disabling it: --variable TLS_VERIFY:<path/to/ca-bundle.pem>
${TLS_VERIFY}    ${True}
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
Get ViaCEP Session
    [Documentation]    Creates (or reuses) the shared RequestsLibrary session for the ViaCEP API.
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Create Session    viacep_session    ${HOST_URL}    verify=${TLS_VERIFY}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
