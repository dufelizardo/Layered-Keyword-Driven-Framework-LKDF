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
*** Variables ***
# add_pet (POST /pet) — a complete, valid Pet
${add_pet_valid_payload}                    ${{ {'id': '0', 'category': {'id': '0', 'name': 'string'}, 'name': 'doggie', 'photoUrls': ['string'], 'tags': [{'id': '0', 'name': 'string'}], 'status': 'available'} }}

# update_pet (PUT /pet) — 400=Invalid ID supplied, 404=Pet not found, 405=Validation exception
&{update_pet_invalid_id_400}                id=invalid-id-format
&{update_pet_nonexistent_id_404}            id=999999999
&{update_pet_invalid_data_405}              name=${EMPTY}    status=invalid_status_value

# add_pet (POST /pet) — 405=Invalid input: the valid Pet with its required fields name/photoUrls emptied
${add_pet_invalid_data_405}                 ${{ dict(copy.deepcopy($add_pet_valid_payload), name='', photoUrls='') }}

# find_by_status (GET /pet/findByStatus) — 400=Invalid status value (outside enum available|pending|sold)
@{find_by_status_invalid_value_400}         invalid_status_value

# find_by_tags (GET /pet/findByTags) — 400: no documented enum for tags; business rule: a blank tag is invalid
@{find_by_tags_invalid_value_400}           ${EMPTY}

# get_pet_by_id (GET /pet/{petId}) — 200: the pet to seed before the lookup (precondition data, selected by TEST)
${get_pet_by_id_seed_pet}                   ${{ copy.deepcopy($add_pet_valid_payload) }}
# get_pet_by_id — 400=Invalid ID supplied (petId is not int64), 404=Pet not found
${get_pet_by_id_invalid_id_400}             not-a-numeric-id
${get_pet_by_id_nonexistent_id_404}         999999999

# update_pet_with_form (POST /pet/{petId}) — the pet to seed, the valid form fields, and the 405 variant
# (405=Invalid input: the valid form with name emptied and status outside available|pending|sold)
${update_pet_with_form_seed_pet}           ${{ copy.deepcopy($add_pet_valid_payload) }}
&{update_pet_with_form_valid_form}         name=doggie    status=available
${update_pet_with_form_invalid_data_405}    ${{ dict($update_pet_with_form_valid_form, name='', status='invalid_status_value') }}

# delete_pet (DELETE /pet/{petId}) — 200: the pet to seed before deleting it (precondition data, selected by TEST)
${delete_pet_seed_pet}                     ${{ copy.deepcopy($add_pet_valid_payload) }}
# delete_pet — 400=Invalid ID supplied, 404=Pet not found
${delete_pet_invalid_id_400}                not-a-numeric-id
${delete_pet_nonexistent_id_404}            999999999
