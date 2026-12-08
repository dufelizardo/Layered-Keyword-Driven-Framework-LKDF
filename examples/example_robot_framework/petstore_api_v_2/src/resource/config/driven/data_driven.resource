*** Settings ***
# PET
Resource    ../../data_driven/pet/pet_driven.resource

# STORE
Resource    ../../data_driven/store/store_driven.resource

# USER
Resource    ../../data_driven/user/user_driven.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Execution environment, selected for the whole run, not per case.
    ISOLATED_ENVIRONMENT is False unless the run passes --variable ISOLATED_ENVIRONMENT:True. Pass it only
    when HOST_URL (--variable HOST_URL:<url>) points to a Petstore server that no other client uses. Cases
    that repeat a write on an id they already deleted, or that write to an identifier they did not create,
    run only then and are skipped otherwise. This is a declaration by whoever runs the suite: nothing
    checks where HOST_URL points.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Variables ***
${ISOLATED_ENVIRONMENT}    ${False}
