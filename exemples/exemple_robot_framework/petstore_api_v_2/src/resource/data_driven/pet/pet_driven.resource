*** Comments ***
    Swagger Petstore v2 - Pet datasets selected by the TEST layer (ADR-004: TEST selects and provides the data,
    including payloads used to seed preconditions; FLOW only uses what it receives).
    Every variable is prefixed with its exact operation name to stay unique inside the shared
    config/driven/data_driven.resource aggregator namespace.

    Dataset contract — Pet payload (Swagger Petstore v2 `Pet` schema): name (str, required), photoUrls (list of
    str, required), id, category {id, name}, tags [{id, name}], status (available|pending|sold).
    The id fields are sent as the string "0", exactly as the previous FLOW-built payload did, so this change
    does not alter the request; the server assigns the real id.
    Datasets derived from add_pet_valid_payload are deep copies (copy.deepcopy), so no dataset shares a nested
    object (category, photoUrls, tags) with another.

    Precondition datasets (*_seed_pet): TEST passes the seed payload to the operation's SCENARIO, which sends it
    to `POST Add Pet - Create For Precondition` (add_pet FLOW: asserts 200 and the Pet schema, returns the id)
    and forwards that id to the operation's FLOW (ADR-009). The seed payload is never sent by the operation's FLOW.

    Removed-pet datasets (*_removed_pet_404): the payload of a pet the 404 case creates and then deletes, so
    the case acts on an id it removed itself. No dataset holds an id presumed to be free: on the shared
    server a fixed id can belong to another client's record (see KNOWN_ISSUES.md, "Records this suite wrote
    or deleted on the shared server").

    update_pet datasets (update_pet_valid_payload_200, update_pet_invalid_id_400, update_pet_nonexistent_id_404,
    update_pet_invalid_data_405): complete Pets derived from add_pet_valid_payload, each with only the fields
    its case varies; the update_pet FLOW sends the payload it receives and does not build or default any field.
    They carry no ownership marker. update_pet_valid_payload_200 keeps id "0": the case does not update a Pet
    it created, and in the runs recorded for O-4 a PUT with id "0" received an id the server assigned
    (KNOWN_ISSUES.md). update_pet_nonexistent_id_404 holds the fixed id 999999999; its case is skipped (O-5).

    Dataset contract — ownership marker: every pet a case deletes or changes (delete_pet_seed_pet,
    update_pet_with_form_seed_pet_200, update_pet_with_form_seed_pet_405 and the *_removed_pet_404
    datasets) carries exactly one tag, named "lkdf-owner-" plus 12 random hex characters.
    - Each of these datasets is referenced by exactly one test case and generates its own random marker
      when a suite imports this resource.
    - Different datasets are intended to have different markers, but a random collision remains possible.
    - The value is generated per suite import, not per execution of a case: a retry of the same case in
      the same suite run reuses it.
    - Before deleting or changing the pet, the journey reads it back and requires the same tags
      (`GET Get Pet By Id - Confirm Ownership`).
    - The 48-bit suffix makes a collision unlikely, not impossible; the check does not prove that the id is
      exclusive.
    - The one-case rule is verified by review, counting the references in test/: no dataset with a marker
      may be referenced by zero cases or by more than one. Nothing in the framework enforces it.

    Dataset contract — find_by_tags 200 case: find_by_tags_random_tag is "lkdf-us007-" plus 12 random hex
    characters. Robot evaluates it when a suite imports this resource, so the generated value is reused
    throughout that suite. A new value is generated on each resource import. The 48-bit random suffix makes a
    collision with another suite or run unlikely, not impossible. find_by_tags_seed_pet is the valid Pet
    carrying that tag (the precondition), and find_by_tags_query_tags is the query list with that tag. The
    value is generated here, in the data layer selected by TEST, not in FLOW.
*** Variables ***
# add_pet (POST /pet) — a complete, valid Pet
${add_pet_valid_payload}                    ${{ {'id': '0', 'category': {'id': '0', 'name': 'string'}, 'name': 'doggie', 'photoUrls': ['string'], 'tags': [{'id': '0', 'name': 'string'}], 'status': 'available'} }}

# update_pet (PUT /pet) — complete Pets derived from add_pet_valid_payload
# 200: a valid Pet
${update_pet_valid_payload_200}             ${{ copy.deepcopy($add_pet_valid_payload) }}
# 400=Invalid ID supplied
${update_pet_invalid_id_400}                ${{ dict(copy.deepcopy($add_pet_valid_payload), id='invalid-id-format') }}
# 404=Pet not found (the case is skipped: KNOWN_ISSUES.md, O-5)
${update_pet_nonexistent_id_404}            ${{ dict(copy.deepcopy($add_pet_valid_payload), id='999999999') }}
# 405=Validation exception
${update_pet_invalid_data_405}              ${{ dict(copy.deepcopy($add_pet_valid_payload), name='', status='invalid_status_value') }}

# add_pet (POST /pet) — 405=Invalid input: the valid Pet with its required fields name/photoUrls emptied
${add_pet_invalid_data_405}                 ${{ dict(copy.deepcopy($add_pet_valid_payload), name='', photoUrls='') }}

# find_by_status (GET /pet/findByStatus) — 400=Invalid status value (outside enum available|pending|sold)
@{find_by_status_invalid_value_400}         invalid_status_value

# find_by_tags (GET /pet/findByTags) — 200: the Pet to create with a randomly suffixed tag generated for this suite, and the query using it
${find_by_tags_random_tag}                 ${{ 'lkdf-us007-' + uuid.uuid4().hex[:12] }}
${find_by_tags_seed_pet}                   ${{ dict(copy.deepcopy($add_pet_valid_payload), tags=[{'id': '0', 'name': $find_by_tags_random_tag}]) }}
${find_by_tags_query_tags}                 ${{ [$find_by_tags_random_tag] }}
# find_by_tags — 400: no documented enum for tags; business rule: a blank tag is invalid
@{find_by_tags_invalid_value_400}           ${EMPTY}

# get_pet_by_id (GET /pet/{petId}) — 200: the pet to seed before the lookup (precondition data, selected by TEST)
${get_pet_by_id_seed_pet}                   ${{ copy.deepcopy($add_pet_valid_payload) }}
# get_pet_by_id — 400=Invalid ID supplied (petId is not int64)
${get_pet_by_id_invalid_id_400}             not-a-numeric-id
# get_pet_by_id — 404=Pet not found: the pet the case creates and deletes before the lookup
${get_pet_by_id_removed_pet_404}            ${{ dict(copy.deepcopy($add_pet_valid_payload), tags=[{'id': '0', 'name': 'lkdf-owner-' + uuid.uuid4().hex[:12]}]) }}

# update_pet_with_form (POST /pet/{petId}) — one pet to seed per case, the valid form fields, and the 405
# variant (405=Invalid input: the valid form with name emptied and status outside available|pending|sold)
${update_pet_with_form_seed_pet_200}       ${{ dict(copy.deepcopy($add_pet_valid_payload), tags=[{'id': '0', 'name': 'lkdf-owner-' + uuid.uuid4().hex[:12]}]) }}
${update_pet_with_form_seed_pet_405}       ${{ dict(copy.deepcopy($add_pet_valid_payload), tags=[{'id': '0', 'name': 'lkdf-owner-' + uuid.uuid4().hex[:12]}]) }}
&{update_pet_with_form_valid_form}         name=doggie    status=available
${update_pet_with_form_invalid_data_405}    ${{ dict($update_pet_with_form_valid_form, name='', status='invalid_status_value') }}

# delete_pet (DELETE /pet/{petId}) — 200: the pet to seed before deleting it (precondition data, selected by TEST)
${delete_pet_seed_pet}                     ${{ dict(copy.deepcopy($add_pet_valid_payload), tags=[{'id': '0', 'name': 'lkdf-owner-' + uuid.uuid4().hex[:12]}]) }}
# delete_pet — 400=Invalid ID supplied
${delete_pet_invalid_id_400}                not-a-numeric-id
# delete_pet — 404=Pet not found: the pet the case creates and deletes before deleting it again
${delete_pet_removed_pet_404}               ${{ dict(copy.deepcopy($add_pet_valid_payload), tags=[{'id': '0', 'name': 'lkdf-owner-' + uuid.uuid4().hex[:12]}]) }}
