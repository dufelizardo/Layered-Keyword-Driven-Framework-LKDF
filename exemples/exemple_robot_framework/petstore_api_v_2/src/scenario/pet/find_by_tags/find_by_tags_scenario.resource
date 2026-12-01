*** Settings ***
Resource    ../../../flow/pet/add_pet/add_pet_flow.resource
Resource    ../../../flow/pet/find_by_tags/find_by_tags_flow.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Pilot: the 200 journey composes two operations here, in SCENARIO (create the Pet, then find it by tag),
    following the direction proposed by ADR-009, which is still Proposed. The other seeding journeys in this
    example keep the current form, where the operation's FLOW creates its own precondition.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
PET - FIND BY TAGS - GET - EXISTING PET
    [Documentation]    Finds pets by tags (GET /pet/findByTags) after creating the Pet TEST provided, which carries
    ...    the tag TEST selected; the id returned by the create step is forwarded to the find step.
    [Arguments]    ${meuSeedPet}    ${meuTags}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${pet_id}=    POST Add Pet - Create For Precondition    ${meuSeedPet}
    GET Find Pets By Tags - Status Code 200    ${meuTags}    ${pet_id}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

PET - FIND BY TAGS - GET - INVALID TAG
    [Documentation]    Finds pets by tags (GET /pet/findByTags) with the invalid tag list TEST provided.
    [Arguments]    ${meuTags}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    GET Find Pets By Tags - Status Code 400    ${meuTags}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
