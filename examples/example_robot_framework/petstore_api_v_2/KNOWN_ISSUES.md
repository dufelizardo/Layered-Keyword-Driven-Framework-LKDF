# Known issues found against the live Petstore v2 demo server

This file documents discrepancies between the official OpenAPI spec
(`https://petstore.swagger.io/v2/swagger.json`) and the actual behavior of the
public demo server (`https://petstore.swagger.io`), discovered while building
and running the `petstore_api_v_2` example. The numbered findings and the
divergences under monitoring (O-1 to O-10) are cases where a test asserting the
documented contract received a different response; they are not defects in this
test suite. The file also records other material that is not a contract
divergence: observations of the server (such as the ids it assigns), expectations
of this suite that the spec does not require (such as US-018 CT-002), and the
records this suite wrote or deleted on the shared server. All of it is recorded
so the suite's "expected" failures can be told apart from regressions.
One section, "Isolated Petstore server: D12 run of 2026-12-04", is the exception:
it records responses from a local server built from the Petstore image, not from
the public demo server.

---

## 1. `GET /user/login` returns an object, not the documented string

- **Suite**: `test/user/login_user/US-018.robot` (CT-001)
- **Spec** (`paths./user/login.get.responses.200`):
  ```json
  {"description":"successful operation","schema":{"type":"string"}}
  ```
- **Expected**: response body is a plain JSON string, e.g. `"logged in user session:..."`.
- **Actual**: response body is a JSON object shaped like `ApiResponse`:
  ```json
  {"code": 200, "type": "unknown", "message": "logged in user session:1788698084010"}
  ```
- **Repro**: `GET https://petstore.swagger.io/v2/user/login?username=lkdf_user&password=Password123`
- **Impact**: any client coded strictly against the documented `string` schema
  (e.g. `response.text` as a token) would receive an object instead and likely
  mishandle it.
- **Where it's asserted in this repo**: `src/flow/user/login_user/login_user_flow.resource`,
  keyword `GET Login User - Status Code 200`, via `Validate Non Empty String`
  (`src/flow/common/schema_validation_flow.resource`). Left failing on
  purpose — the schema was not "corrected" to match the server, since doing
  so would defeat the point of contract validation.

## 2. `GET /pet/findByStatus` can return Pet objects missing the required `name` field

- **Suite**: `test/pet/find_by_status/US-006.robot` (CT-001)
- **Spec** (`definitions.Pet.required`): `["name", "photoUrls"]`
- **Expected**: every Pet object in the array has a non-null `name`.
- **Actual**: at least one Pet returned for `status=available` on the shared
  public server is missing `name` entirely.
  ```
  Schema validation failed: ['missing required field: name']
  ```
- **Repro**: `GET https://petstore.swagger.io/v2/pet/findByStatus?status=available`,
  inspect the returned array for an entry without a `name` key.
- **Likely cause**: this is a shared, publicly-writable demo server — some
  other consumer almost certainly created a Pet via `POST /pet` without
  supplying the (documented-as-required-but-not-server-enforced) `name`
  field, and it was persisted and is now surfaced by this read endpoint.
- **Where it's asserted in this repo**: `src/flow/pet/find_by_status/find_by_status_flow.resource`,
  keyword `GET Find Pets By Status - Status Code 200`, via `Validate Array Schema`
  → `Validate Object Schema` against `${PET_SCHEMA}`.

---

## 3. `POST /pet` with an invalid Pet returns `500`, not the documented `405`

- **Suite**: `test/pet/add_pet/US-004.robot` (CT-002 — `Validate POST Add Pet - HTTP 405 METHOD NOT ALLOWED`)
- **Method / endpoint**: `POST https://petstore.swagger.io/v2/pet`
- **Scenario**: a Pet whose required fields `name` and `photoUrls` are emptied (`${add_pet_invalid_data_405}` in
  `src/resource/data_driven/pet/pet_driven.resource`). Body as sent by the suite:
  ```json
  {"id": "0", "category": {"id": "0", "name": "string"}, "name": "", "photoUrls": "", "tags": [{"id": "0", "name": "string"}], "status": "available"}
  ```
- **Spec** (`paths./pet.post.responses`): only `405` is documented (`"Invalid input"`).
- **Expected**: `405`.
- **Actual**: `500`, body:
  ```json
  {"code":500,"type":"unknown","message":"something bad happened"}
  ```
- **Repro** (body above saved as `add_pet_405_payload.json`):
  ```
  curl -i -X POST https://petstore.swagger.io/v2/pet -H "Content-Type: application/json" -H "Accept: application/json" --data-binary @add_pet_405_payload.json
  ```
- **Verified**: `500 != 405` in 9 of 9 live suite runs, on 2 days (test start times, local machine clock, UTC−03:00).
  - 2026-11-29: all 7 runs (13:28:00, 13:28:06, 13:53:48, 13:54:37, 14:13:10, 14:13:23, 14:13:35). Direct
    reproduction: a request with the same body returned `500` with server `Date: Sun, 29 Nov 2026 17:21:16 GMT`.
  - 2026-11-30: both runs (14:25:43, 14:26:01). No direct reproduction that day.
- **Cause**: not determined. The response body gives no detail, and these observations don't identify which part
  of the request (the emptied required fields, `photoUrls` sent as a string rather than an array, or the `id`
  fields sent as strings) the server rejects.
- **Impact**: a client relying on the documented `405` to detect invalid input gets a `500` instead.
- **Where it's asserted in this repo**: `src/flow/pet/add_pet/add_pet_flow.resource`, keyword
  `POST Add Pet - Status Code 405`. The assertion follows the documented contract; it was not changed to match the
  server.

---

## 4. `GET /pet/{petId}` with a non-numeric id returns `404`, not the documented `400`

- **Suite**: `test/pet/get_pet_by_id/US-008.robot` (CT-002 — `Validate GET Get Pet By Id - HTTP 400 BAD REQUEST`)
- **Method / endpoint**: `GET https://petstore.swagger.io/v2/pet/not-a-numeric-id`
- **Scenario**: a `petId` that is not an integer (`${get_pet_by_id_invalid_id_400}` = `not-a-numeric-id`).
- **Spec** (`paths./pet/{petId}.get`): `petId` is `integer`/`int64`; responses `200` (successful operation),
  `400` ("Invalid ID supplied"), `404` ("Pet not found").
- **Expected**: `400`.
- **Actual**: `404`, body:
  ```json
  {"code":404,"type":"unknown","message":"java.lang.NumberFormatException: For input string: \"not-a-numeric-id\""}
  ```
- **Repro**: `curl -i https://petstore.swagger.io/v2/pet/not-a-numeric-id -H "Accept: application/json"`
- **Verified**: `404 != 400` in 13 of 13 live suite runs, on 4 days (test start times, local machine clock,
  UTC−03:00).
  - 2026-11-29: all 7 runs (13:28:02, 13:28:08, 13:54:00, 13:54:50, 14:13:12, 14:13:25, 14:13:38). Direct
    reproduction: a request returned `404` with server `Date: Sun, 29 Nov 2026 17:21:16 GMT`.
  - 2026-11-30: both runs (14:25:45, 14:26:03). No direct reproduction that day.
  - 2026-12-02: all 3 runs (13:50:59, 13:51:28, 16:18:51), with the same body, each on a different version of the code
    (`main` before the pet migration, the migrated branch, and the branch with the endpoint-variable and 404
    corrections). They are three suite runs on one date, not independent reproductions on different days. No direct
    reproduction that day.
  - 2026-12-05: one run (08:42:24), with the same body, on the code later committed as `ac1c197`. No direct
    reproduction that day.
- **Cause**: not determined. The body is quoted verbatim above; this file does not infer the server's internal
  handling from it.
- **Impact**: a client relying on the documented `400` to distinguish a malformed id from a missing pet can't, since
  both return `404`.
- **Where it's asserted in this repo**: `src/flow/pet/get_pet_by_id/get_pet_by_id_flow.resource`, keyword
  `GET Get Pet By Id - Status Code 400`. The assertion follows the documented contract; it was not changed to match
  the server.

---

## Divergences under monitoring

The entries below are divergences from the documented contract observed in live suite runs against the shared,
publicly writable demo server. They remain under monitoring and are not yet classified as confirmed findings: they are
recorded so a failing case can be told apart from a regression in this suite. Each entry states its own runs: O-1 (11
of 11) and O-2 (13 of 13) on four days (2026-11-29, 2026-11-30, 2026-12-02 and 2026-12-05); O-3 and O-5 (2 of 2
each) on one day (2026-11-29); O-4 (3 of 3 with id `"0"`, on 2026-11-29 and 2026-12-04, and 2 of 2 with a Pet its
journey created, on 2026-12-05); O-6 (2 of 2) on two days (2026-12-02 and 2026-12-05); O-7, O-8 and O-9 (4 of 4 each)
on three days (2026-11-29, 2026-12-03 and 2026-12-04); O-10 (3 of 3) on two days (2026-12-04 and 2026-12-05). On
2026-12-01 each of O-1 to O-4 was observed again in a direct
reproduction (Python `requests`, one request per step, no suite run). Each entry should be reviewed (moved to the
numbered findings above, or removed) once additional evidence beyond the dates it currently documents is available,
such as a direct reproduction on a subsequent day, a live suite run on another date, or independent evidence of the
same server behavior. With the 2026-12-01 reproductions, O-1 to O-4 now have such evidence, and O-4 was also observed
in suite runs on 2026-12-04 and, with a different request body, on 2026-12-05. O-6 and O-10 were observed in suite
runs on two dates. O-5 does not have such evidence. O-7 to O-9 were observed in suite runs on three dates. No
reclassification decision has been made.

### O-1. `POST /pet/{petId}` with an invalid form returned `200`, not the documented `405`

- **Suite**: `test/pet/update_pet_with_form/US-009.robot` (CT-002 — `Validate POST Update Pet With Form - HTTP 405 METHOD NOT ALLOWED`)
- **Method / endpoint**: `POST https://petstore.swagger.io/v2/pet/{petId}` (`application/x-www-form-urlencoded`)
- **Scenario**: a pet is first seeded with `POST /pet` (`${update_pet_with_form_seed_pet}` in the runs recorded
  here; it was renamed `${update_pet_with_form_seed_pet_405}` after these runs, and no live run with the renamed
  dataset has been recorded), then its form is posted
  with `name` empty and `status` outside the `Pet.status` enum (`available, pending, sold`):
  `name=&status=invalid_status_value` (`${update_pet_with_form_invalid_data_405}`).
- **Spec** (`paths./pet/{petId}.post`): `petId` is `integer`/`int64`; `name` and `status` are `formData` strings;
  the only documented response is `405` ("Invalid input").
- **Expected**: `405`.
- **Observed**: `200`, body `{"code":200,"type":"unknown","message":"<petId>"}`. In the direct reproductions of
  2026-11-29 and 2026-12-01, reading the pet back right after returned it with `"status":"invalid_status_value"`
  and `"name":"doggie"` (unchanged): the out-of-enum `status` was stored, the empty `name` was not.
- **Runs**: `200 != 405` in 11 of 11 live suite runs, on 4 days (test start times, local machine clock,
  UTC−03:00).
  - 2026-11-29: all 5 runs (13:54:06, 13:54:56, 14:13:15, 14:13:28, 14:13:40). Direct reproduction with Python
    `requests` (the library RequestsLibrary uses): seed, form update and read-back at server
    `Date: Sun, 29 Nov 2026 17:20:54–17:20:55 GMT`. The seeded pet was deleted afterwards.
  - 2026-11-30: both runs (14:25:48, 14:26:06). No direct reproduction that day.
  - 2026-12-01: direct reproduction with Python `requests` (seed, form update, read-back) at server
    `Date: Tue, 01 Dec 2026 21:42:54 GMT`. No suite run that day. This reproduction skipped its cleanup: the
    read-back state did not match the state its cleanup rule required, so it did not delete the seeded pet. The
    O-4 reproduction then received the same id, replaced that record and deleted it (see "Server-assigned ids on
    2026-12-01" below).
  - 2026-12-02: all 3 runs (13:51:05, 13:51:34, 16:19:07), with the same kind of body, each on a different version of
    the code (`main` before the pet migration, the migrated branch, and the branch with the endpoint-variable and 404
    corrections). They are three suite runs on one date, not independent reproductions on different days. No direct
    reproduction that day.
  - 2026-12-05: one run (08:42:35), on the code later committed as `ac1c197`: the seeded Pet was created under
    the id its dataset chose (`2173690242296670`), and the form `name=&status=invalid_status_value` posted to it
    returned `200` with body `{"code":200,"type":"unknown","message":"2173690242296670"}`. The Pet was not read
    back after the form update. No direct reproduction that day.
- **Repro**:
  ```
  curl -s -X POST https://petstore.swagger.io/v2/pet -H "Content-Type: application/json" -H "Accept: application/json" \
    -d '{"id":"0","category":{"id":"0","name":"string"},"name":"doggie","photoUrls":["string"],"tags":[{"id":"0","name":"string"}],"status":"available"}'
  # use the returned id as <petId>
  curl -i -X POST https://petstore.swagger.io/v2/pet/<petId> -H "Accept: application/json" --data "name=&status=invalid_status_value"
  ```
- **Cause**: not determined.
- **Where it's asserted in this repo**: `src/flow/pet/update_pet_with_form/update_pet_with_form_flow.resource`,
  keyword `POST Update Pet With Form - Status Code 405`. The assertion follows the documented contract.

### O-2. `DELETE /pet/{petId}` with a non-numeric id returned `404`, not the documented `400`

- **Suite**: `test/pet/delete_pet/US-010.robot` (CT-002 — `Validate DELETE Delete Pet - HTTP 400 BAD REQUEST`)
- **Method / endpoint**: `DELETE https://petstore.swagger.io/v2/pet/not-a-numeric-id`
- **Scenario**: a `petId` that is not an integer (`${delete_pet_invalid_id_400}` = `not-a-numeric-id`). No body,
  no `api_key` header (the spec declares `api_key` as an optional header).
- **Spec** (`paths./pet/{petId}.delete`): `petId` is `integer`/`int64`; responses `400` ("Invalid ID supplied"),
  `404` ("Pet not found").
- **Expected**: `400`.
- **Observed**: `404`, body
  `{"code":404,"type":"unknown","message":"java.lang.NumberFormatException: For input string: \"not-a-numeric-id\""}`
  (quoted verbatim, not interpreted here).
- **Runs**: `404 != 400` in 13 of 13 live suite runs, on 4 days (test start times, local machine clock,
  UTC−03:00).
  - 2026-11-29: all 7 runs (13:53:50, 13:54:39, 13:56:19, 13:56:28, 14:13:18, 14:13:31, 14:13:43). Direct
    reproduction with Python `requests` at server `Date: Sun, 29 Nov 2026 17:20:57 GMT`.
  - 2026-11-30: both runs (14:25:51, 14:26:09). No direct reproduction that day.
  - 2026-12-01: direct reproduction with Python `requests` at server `Date: Tue, 01 Dec 2026 21:42:54 GMT`:
    `404`, same body. No suite run that day.
  - 2026-12-02: all 3 runs (13:51:10, 13:51:39, 16:19:18), with the same body, each on a different version of the code
    (`main` before the pet migration, the migrated branch, and the branch with the endpoint-variable and 404
    corrections). They are three suite runs on one date, not independent reproductions on different days. No direct
    reproduction that day.
  - 2026-12-05: one run (08:42:43), with the same body, on the code later committed as `ac1c197`. No direct
    reproduction that day.
- **Repro**: `curl -i -X DELETE https://petstore.swagger.io/v2/pet/not-a-numeric-id -H "Accept: application/json"`
- **Cause**: not determined.
- **Where it's asserted in this repo**: `src/flow/pet/delete_pet/delete_pet_flow.resource`, keyword
  `DELETE Delete Pet - Status Code 400`. The assertion follows the documented contract.

### O-3. `GET /pet/findByTags` returned Pets whose `status` is outside the documented enum

- **Suite**: `test/pet/find_by_tags/US-007.robot` (CT-001 — `Validate GET Find Pets By Tags - HTTP 200 OK`)
- **Method / endpoint**: `GET https://petstore.swagger.io/v2/pet/findByTags?tags=string`
- **Scenario**: in the runs recorded on 2026-11-29, the positive case queried the tag `string`, a default set in
  FLOW (`Build Find Pets By Tags Params`) because TEST passed `${EMPTY}`. The case has since been redesigned (see
  "Test isolation" below); the observations in this entry come from that earlier design.
- **Spec** (`paths./pet/findByTags.get`, read on 2026-12-01): the `200` response is an array of
  `#/definitions/Pet`; `Pet.status` is a string with `enum: [available, pending, sold]`. The operation is marked
  `deprecated: true`.
- **Expected**: every item in the array satisfies `Pet`, including the `status` enum.
- **Observed (2026-11-29 suite runs)**: `200`, with 277 items in the first run and 285 in the second, all tagged
  `string`. 255 and 257 of them had `"status":"string"`; the second run also had 2 items with
  `"status":"invalid_status_value"`. No item lacked `name` or `photoUrls`. The schema check stops at the first
  non-conforming item, which was the first item in both runs:
  `field status value 'string' not in allowed values ['available', 'pending', 'sold']`.
- **Observed (2026-12-01 direct reproduction)**: `200` at server `Date: Tue, 01 Dec 2026 21:42:54 GMT`, with 42
  items, all tagged `string`, none lacking `name`, `photoUrls` or `status`. 17 of them had a `status` outside the
  enum: 15 `"string"` and 2 `""` (empty). The first item had `"status":"string"`. The 42 items carried 40 distinct
  ids (`4820` and `4294967297` appeared twice each). Why the result was much smaller than on 2026-11-29 was not
  determined.
- **Origin of the out-of-enum items**: the two `invalid_status_value` items were written by this suite itself in
  the first run: id `9223372016900050426` by US-003 CT-004 (see O-4) and id `9223372016900050430` by US-009 CT-002
  (see O-1). The origin of the items with `"status":"string"` was not determined; no payload in this example sends
  that value. The origin of the out-of-enum items seen on 2026-12-01 was not determined either.
- **Runs**: 2 of 2 live suite runs, on 2026-11-29 (test start times, local machine clock, UTC−03:00: 13:53:57,
  13:54:47). One direct reproduction with Python `requests` on 2026-12-01 (above); no suite run that day.
- **Test isolation** (not a server behavior): in that design the case read shared data through a generic tag,
  including data this suite writes in other cases, so its result depended on the server's state and on the order
  of execution. The case now creates its own Pet with a randomly suffixed tag generated for the suite and asserts
  that this Pet is returned (README, "Pilot"). It therefore no longer reads the shared data in which these
  out-of-enum items were observed, and will not produce new evidence for this entry. The Pet it creates is not
  deleted afterwards. Its first live runs with this design, on 2026-12-02, sent the query to `/pet` because of
  an endpoint-variable collision (`doc/03_constraints.md`, Constraint 7) and failed with `405`; after the
  endpoint variables were renamed, the case passed.
- **Cause**: not determined.
- **Where it's asserted in this repo**: `src/flow/pet/find_by_tags/find_by_tags_flow.resource`, keyword
  `GET Find Pets By Tags - Status Code 200`, via `Validate Array Schema` → `Validate Object Schema` against
  `${PET_SCHEMA}` (reached through the SCENARIO `PET - FIND BY TAGS - GET - EXISTING PET`). The FLOW also asserts
  that the returned array contains the id of the Pet created by the SCENARIO for this case. The schema assertion
  follows the documented response contract; the id assertion verifies that the Pet created as this case's
  precondition is present in the search result.

### O-4. `PUT /pet` with an empty `name` and an out-of-enum `status` returned `200`, not the documented `405`

- **Suite**: `test/pet/update_pet/US-003.robot` (CT-004 — `Validate PUT Update Pet - HTTP 405 METHOD NOT ALLOWED`)
- **Method / endpoint**: `PUT https://petstore.swagger.io/v2/pet`
- **Scenario**: the payload FLOW builds (`Build Flexible Update Pet PUT Payload`), with `"name": ""` and
  `"status": "invalid_status_value"` merged in from `${update_pet_invalid_data_405}`. Body as sent:
  ```json
  {"id": "0", "category": {"id": "0", "name": "string"}, "name": "", "photoUrls": ["string"], "tags": [{"id": "0", "name": "string"}], "status": "invalid_status_value"}
  ```
  Since commit `69dfb38` (2026-12-04), TEST passes the complete Pet: `${update_pet_invalid_data_405}` is a copy of
  `add_pet_valid_payload` with `name` and `status` changed, and the update_pet FLOW sends it without building or
  merging anything. The first sentence of this item describes how the recorded runs built the body. An offline
  before/after probe with a stubbed POM keyword showed the same serialized body as the body above.
  From commit `4310c26` until commit `bcc4daa` (both 2026-12-05), TEST passed the id (`${update_pet_id_405}` =
  `0`) separately and the FLOW placed it in the payload; the live run of 2026-12-04, made on the code later
  committed as `4310c26`, sent the body above unchanged. Since commit `bcc4daa`, CT-004 follows the existing-pet
  journey: it creates a Pet from `${update_pet_seed_pet_405}`, confirms its marker and sends
  `${update_pet_invalid_data_405}` (the seed with `name` emptied and `status` outside the enum, with the same
  marker) under the id the creation returned; `${update_pet_id_405}` no longer exists. Body as sent in the live run
  of 2026-12-05:
  ```json
  {"id": 9223372000001083640, "category": {"id": "0", "name": "string"}, "name": "", "photoUrls": ["string"], "tags": [{"id": "0", "name": "lkdf-owner-bf31c6538d26"}], "status": "invalid_status_value"}
  ```
  Runs using the journey-created Pet are counted separately from runs using id `"0"`.
  Since commit `ac1c197` the journey creates the Pet under an id its dataset chose (see "Client-chosen ids on
  2026-12-05"); the run of 2026-12-05 at 08:42 sent the request body shown above, substituting id
  `2279791997555340` and marker `lkdf-owner-eb239631b1a6`.
- **Spec** (`paths./pet.put`, read on 2026-12-01): responses `400` ("Invalid ID supplied"), `404` ("Pet not
  found"), `405` ("Validation exception"); `Pet.required` is `name`, `photoUrls`; `Pet.status` has
  `enum: [available, pending, sold]`. `Pet.id` is an integer (`int64`), but the request also sent it as a string
  (`"0"`). Since commit `bcc4daa` the top-level `id` is sent as the integer the journey's creation returned;
  `category.id` and `tags[].id` are still sent as strings (`"0"`).
- **Expected**: `405`.
- **Observed**: `200`. The response echoed `"name":""` and `"status":"invalid_status_value"`, with a new id
  assigned by the server (`9223372016900050426`, `9223372016900050434`). The 2026-12-01 direct reproduction also
  got `200` with the same echo; the id returned was `9223372036854775807` (see "Server-assigned ids on
  2026-12-01" below). In the suite run of 2026-12-04 the response was again `200` with the same echo, under id
  `9223372036854775807`, the id US-003 CT-001 had received in the same run (see "Server-assigned ids on
  2026-12-04"). In the suite run of 2026-12-05, with the Pet its journey created, the response was `200` and echoed
  `"name":""`, `"status":"invalid_status_value"` and the case's marker under that id (`9223372000001083640`).
  The run of 2026-12-05 at 08:42 got the same: `200`, echoing `"name":""`, `"status":"invalid_status_value"` and
  the marker under the id the case chose (`2279791997555340`).
- **Runs**:
  - With id `"0"`: `200 != 405` in 3 of 3 live suite runs, on two days: 2026-11-29 (13:54:04, 13:54:54) and
    2026-12-04 (request at 17:18:58, local machine clock, UTC−03:00). One direct reproduction with Python
    `requests` on 2026-12-01 at server `Date: Tue, 01 Dec 2026 21:42:55 GMT`; no suite run that day. The record it
    wrote, at the id it shared with the O-1 reproduction (`9223372036854775807`), was read back with the same
    content and then deleted. The record the 2026-12-04 run wrote was not deleted.
  - With a Pet its journey created (since commit `bcc4daa`): `200 != 405` in 2 of 2 live suite runs, on
    2026-12-05 (requests at 07:41:35, on the code later committed as `bcc4daa`, and at 08:42:18, on the code
    later committed as `ac1c197`; local machine clock, UTC−03:00). Neither record, each carrying the case's
    marker, was deleted.
- **Related**: O-1 (an out-of-enum `status` accepted through the form endpoint); the pet written here was later
  returned by `findByTags` (O-3).
- **Cause**: not determined.
- **Where it's asserted in this repo**: `src/flow/pet/update_pet/update_pet_flow.resource`, keyword
  `PUT Update Pet - Status Code 405`. The assertion follows the documented contract.

### O-5. `PUT /pet` with an id that had no record returned `200` and created the Pet, not the documented `404`

- **Suite**: `test/pet/update_pet/US-003.robot` (CT-003 — `Validate PUT Update Pet - HTTP 404 NOT FOUND`)
- **Method / endpoint**: `PUT https://petstore.swagger.io/v2/pet`
- **Scenario**: the payload FLOW builds (`Build Flexible Update Pet PUT Payload`), with `"id": "999999999"`
  merged in from `${update_pet_nonexistent_id_404}`. Since commit `69dfb38` (2026-12-04), TEST passes the complete
  Pet: `${update_pet_nonexistent_id_404}` is a copy of `add_pet_valid_payload` with `id` `"999999999"`, and the
  update_pet FLOW sends it without building or merging anything. The first sentence of this item describes how the
  recorded runs built the body. The case remained skipped, so no run sent that body; an offline before/after probe,
  which un-skipped it in memory with a stubbed POM keyword, showed the same serialized body as before the change.
  Since commit `4310c26` (2026-12-05) the case no longer uses a fixed id, and `${update_pet_nonexistent_id_404}` no
  longer exists: the journey creates a Pet (`${update_pet_removed_pet_404}`), confirms its marker, deletes it and
  sends `${update_pet_removed_update_404}` under the deleted id.
- **Spec** (`paths./pet.put`, read on 2026-12-01): response `404` ("Pet not found").
- **Expected**: `404`.
- **Observed**: `200`, with the Pet echoed under id `999999999`. In each run, seconds earlier, `DELETE` and
  `GET` on `/pet/999999999` had returned `404`, so the id had no record; the `PUT` created one (see "Records
  this suite wrote or deleted on the shared server").
- **Runs**: `200 != 404` in 2 of 2 live suite runs on 2026-11-29 (13:54:04, 13:54:54). No direct reproduction.
  In the live run of 2026-12-04 the case was skipped (shared server; see below).
- **Cause**: not determined.
- **Where it's asserted in this repo**: `src/flow/pet/update_pet/update_pet_flow.resource`, keyword
  `PUT Update Pet - Status Code 404`. From 2026-12-02 until commit `4310c26` the case was skipped (`robot:skip`),
  because running it wrote a Pet at a fixed id on the shared server. It now runs only when the run declares an
  isolated environment (`--variable ISOLATED_ENVIRONMENT:True`) and is skipped otherwise: on a shared server the
  deleted id may be assigned to another client's Pet before the `PUT` (see "Server-assigned ids on 2026-12-02"),
  and the `PUT` could then overwrite it. Its keyword teardown deletes the Pet only if cleanup was armed and a new
  read confirms the case's marker. The new journey and its teardown have run only against stubbed POM keywords; no
  run on an isolated server has been recorded.

### O-6. `GET /pet/findByTags` with an empty tag value returned `200`, not the documented `400`

- **Suite**: `test/pet/find_by_tags/US-007.robot` (CT-002 — `Validate GET Find Pets By Tags - HTTP 400 BAD REQUEST`)
- **Method / endpoint**: `GET https://petstore.swagger.io/v2/pet/findByTags?tags=`
- **Scenario**: TEST selects `@{find_by_tags_invalid_value_400}`, a list holding one empty string, so the
  request carries `tags=` with no value.
- **Spec** (`paths./pet/findByTags.get`, read on 2026-12-01): `tags` is required (array, `collectionFormat:
  multi`); response `400` ("Invalid tag value"). The operation is marked `deprecated: true`.
- **Expected**: `400`.
- **Observed**: `200` at server `Date: Wed, 02 Dec 2026 19:18:46 GMT`, with an array of 3 Pets, each carrying
  one tag whose `name` is `""`; 2 of them had `"status":""`. On 2026-12-05 the response was again `200`, at server
  `Date: Sat, 05 Dec 2026 11:42:21 GMT`, with an array of 6 Pets, each carrying one tag whose `name` is `""`; 4 of
  them had `"status":""`. No direct reproduction.
- **Runs**: `200 != 400` in 2 of 2 live suite runs that reached this endpoint, on two days (2026-12-02, test start
  16:18:47; 2026-12-05, test start 08:42:21, on the code later committed as `ac1c197`).
  The earlier runs that day failed for a different reason, in the suite: an endpoint-variable collision
  (`doc/03_constraints.md`, Constraint 7) sent the request to `/pet`, which answered `405`. That framework
  failure is fixed; this entry records the server's answer once the request reached the endpoint.
- **Cause**: not determined.
- **Where it's asserted in this repo**: `src/flow/pet/find_by_tags/find_by_tags_flow.resource`, keyword
  `GET Find Pets By Tags - Status Code 400`. The assertion follows the documented contract.

### O-7. `POST /store/order` with an out-of-enum `status` returned `200` and stored it, not the documented `400`

- **Suite**: `test/store/place_order/US-011.robot` (CT-002 — `Validate POST Place Order - HTTP 400 BAD REQUEST`)
- **Method / endpoint**: `POST https://petstore.swagger.io/v2/store/order`
- **Scenario**: TEST selects `&{place_order_invalid_data_400}` (`quantity=-1`, `status=invalid_status_value`), and
  the place_order FLOW merges it into the order it builds (`Build Place Order Payload`). The body sent was
  `{"id": "0", "petId": "0", "quantity": "-1", "shipDate": "2026-09-06T00:00:00.000Z", "status":
  "invalid_status_value", "complete": false}`. Since 2026-12-04 (commit `7e9e40e`) `id`, `petId` and `quantity`
  are sent as integers, as the `Order` schema declares: `{"id": 0, "petId": 0, "quantity": -1, "shipDate":
  "2026-09-06T00:00:00.000Z", "status": "invalid_status_value", "complete": false}`. The body above is the one the
  earlier runs sent. Since commit `0b515fe` (2026-12-04), TEST passes the complete Order:
  `&{place_order_invalid_data_400}` carries all six fields, and the place_order FLOW sends it without building or
  merging anything. The first sentence of this item describes how the recorded runs built the body. An offline
  before/after probe with stubbed POM keywords showed the same serialized body as the integer body above; no live
  run has been made since this change.
- **Spec** (`paths./store/order.post`, read on 2026-12-01): responses `200` and `400` ("Invalid Order").
  `Order.status` is a string with the enum `placed`, `approved`, `delivered`; `Order.quantity` is
  `integer`/`int32`, with no documented minimum.
- **Expected**: `400`, because `status` is outside the documented enum. That a negative `quantity` is invalid is
  this suite's own rule (comment of the dataset), not a documented constraint.
- **Observed**: `200`, with the order echoed back as sent, for example
  `{"id":8565494129692769616,"petId":0,"quantity":-1,"shipDate":"2026-09-06T00:00:00.000+0000","status":"invalid_status_value","complete":false}`.
  The request carried both conditions; which of them, if any, the server checks is not known. With integers in
  the body (2026-12-04), the response was the same: `200`, with the order echoed back (`"quantity":-1`,
  `"status":"invalid_status_value"`).
- **Runs**: `200 != 400` in 4 of 4 live suite runs that reached this endpoint, on 3 days (request times, local
  machine clock, UTC−03:00): 2026-11-29 at 13:54:17 and 13:55:06; 2026-12-03 at 05:32:23; 2026-12-04 at
  10:12:06 (integer body).
- **Orders written**: each run stored an order under an id the server assigned: `8565494129692769616` and
  `8565494129692769620` (2026-11-29), `1796279200114947` (2026-12-03) and `7409652440312` (2026-12-04). None of
  them was deleted.
- **Repro** (writes an order to the shared server): `curl -i -X POST https://petstore.swagger.io/v2/store/order
  -H "Content-Type: application/json" -d '{"id": "0", "petId": "0", "quantity": "-1", "shipDate":
  "2026-09-06T00:00:00.000Z", "status": "invalid_status_value", "complete": false}'`. This repro uses the string
  body of the runs before 2026-12-04; the 2026-12-04 run sent the integer body quoted under "Scenario" and
  received the same response.
- **Cause**: not determined.
- **Where it's asserted in this repo**: `src/flow/store/place_order/place_order_flow.resource`, keyword
  `POST Place Order - Status Code 400`. The assertion follows the documented contract.

### O-8. `GET /store/order/{orderId}` with a non-numeric id returned `404`, not the documented `400`

- **Suite**: `test/store/get_order_by_id/US-013.robot`
  (CT-002 — `Validate GET Get Order By Id - HTTP 400 BAD REQUEST`)
- **Method / endpoint**: `GET https://petstore.swagger.io/v2/store/order/not-a-numeric-id`
- **Scenario**: an `orderId` that is not an integer (`${get_order_by_id_invalid_id_400}` = `not-a-numeric-id`).
- **Spec** (`paths./store/order/{orderId}.get`, read on 2026-12-01): `orderId` is `integer`/`int64`; responses
  `400` ("Invalid ID supplied") and `404` ("Order not found").
- **Expected**: `400`.
- **Observed**: `404`, body
  `{"code":404,"type":"unknown","message":"java.lang.NumberFormatException: For input string: \"not-a-numeric-id\""}`
  (quoted verbatim, not interpreted here). It is the same body as finding 4 (`GET /pet/{petId}`) and O-2
  (`DELETE /pet/{petId}`); no common cause is claimed.
- **Runs**: `404 != 400` in 4 of 4 live suite runs that reached this endpoint, on 3 days (request times, local
  machine clock, UTC−03:00): 2026-11-29 at 13:54:15 and 13:55:04; 2026-12-03 at 05:32:27; 2026-12-04 at
  10:12:10.
- **Repro**: `curl -i https://petstore.swagger.io/v2/store/order/not-a-numeric-id -H "Accept: application/json"`
- **Cause**: not determined.
- **Where it's asserted in this repo**: `src/flow/store/get_order_by_id/get_order_by_id_flow.resource`, keyword
  `GET Get Order By Id - Status Code 400`. The assertion follows the documented contract.

### O-9. `DELETE /store/order/{orderId}` with a non-numeric id returned `404`, not the documented `400`

- **Suite**: `test/store/delete_order/US-014.robot` (CT-002 — `Validate DELETE Delete Order - HTTP 400 BAD REQUEST`)
- **Method / endpoint**: `DELETE https://petstore.swagger.io/v2/store/order/not-a-numeric-id`
- **Scenario**: an `orderId` that is not an integer (`${delete_order_invalid_id_400}` = `not-a-numeric-id`).
- **Spec** (`paths./store/order/{orderId}.delete`, read on 2026-12-01): `orderId` is `integer`/`int64`; responses
  `400` ("Invalid ID supplied") and `404` ("Order not found").
- **Expected**: `400`.
- **Observed**: `404`, body
  `{"code":404,"type":"unknown","message":"java.lang.NumberFormatException: For input string: \"not-a-numeric-id\""}`
  (quoted verbatim, not interpreted here). It is the same body as O-2 (`DELETE /pet/{petId}`); no common cause
  is claimed.
- **Runs**: `404 != 400` in 4 of 4 live suite runs that reached this endpoint, on 3 days (request times, local
  machine clock, UTC−03:00): 2026-11-29 at 13:54:11 and 13:55:00; 2026-12-03 at 05:32:42; 2026-12-04 at
  10:12:21.
- **Repro**:
  `curl -i -X DELETE https://petstore.swagger.io/v2/store/order/not-a-numeric-id -H "Accept: application/json"`
- **Cause**: not determined.
- **Where it's asserted in this repo**: `src/flow/store/delete_order/delete_order_flow.resource`, keyword
  `DELETE Delete Order - Status Code 400`. The assertion follows the documented contract.

### O-10. `PUT /pet` with a non-numeric id returned `500`, not the documented `400`

- **Suite**: `test/pet/update_pet/US-003.robot` (CT-002 — `Validate PUT Update Pet - HTTP 400 BAD REQUEST`)
- **Method / endpoint**: `PUT https://petstore.swagger.io/v2/pet`
- **Scenario**: TEST provides the id `invalid-id-format` (`${update_pet_invalid_id_400}`) and a valid Pet
  (`${update_pet_payload_400}`), and the update_pet FLOW sends the Pet under that id. Body as sent:
  `{"id": "invalid-id-format", "category": {"id": "0", "name": "string"}, "name": "doggie", "photoUrls":
  ["string"], "tags": [{"id": "0", "name": "string"}], "status": "available"}`. The request body was
  byte-identical to the pre-redesign body in the offline comparison. The response is a newly observed server
  behavior, not a payload change introduced by the redesign. The available evidence does not establish whether
  the response is related to any other aspect of the redesign or to the server's behavior at the time of the
  request.
- **Spec** (`paths./pet.put`, read on 2026-12-01): `Pet.id` is `integer`/`int64`; responses `400` ("Invalid ID
  supplied"), `404` ("Pet not found"), `405` ("Validation exception").
- **Expected**: `400`.
- **Observed**: `500`, body `{"code":500,"type":"unknown","message":"something bad happened"}` (quoted verbatim,
  not interpreted here). It is the same body as finding 3 (`POST /pet`); no common cause is claimed.
- **Runs**: `500 != 400` in 3 of 3 live suite runs in which this response was recorded, on two days: 2026-12-04
  (request at 17:18:56) and 2026-12-05 (requests at 07:41:31 and 08:42:14), local machine clock, UTC−03:00. All
  three runs sent the same request body and received the same response body. The runs of 2026-12-05 were made on
  the code later committed as `bcc4daa` and `ac1c197`, neither of which changed this case. No earlier response to
  this case is recorded in this file. No direct reproduction.
- **Repro**: `curl -i -X PUT https://petstore.swagger.io/v2/pet -H "Content-Type: application/json" -d '{"id":
  "invalid-id-format", "category": {"id": "0", "name": "string"}, "name": "doggie", "photoUrls": ["string"],
  "tags": [{"id": "0", "name": "string"}], "status": "available"}'`. Whether the server writes anything for this
  request is not known.
- **Cause**: not determined.
- **Where it's asserted in this repo**: `src/flow/pet/update_pet/update_pet_flow.resource`, keyword
  `PUT Update Pet - Status Code 400`. The assertion follows the documented contract.

**About the times above:** suite start times come from Robot Framework's `output.xml` and use the local machine
clock (Windows, `E. South America Standard Time`, UTC−03:00, no DST). On 2026-11-29 that clock ran about 7 seconds
ahead of the server's `Date` header (measured three times), so the server `Date` values are the reference for the
direct reproductions. The offset was not measured on 2026-11-30, when no direct reproduction was made. On
2026-12-01 the local timestamps of the direct reproductions were about 1 second later than the server's `Date`
header, which has one-second resolution; no clock offset was measured that day. No clock offset was measured
on 2026-12-03 or 2026-12-04 either.

## Server-assigned ids on 2026-12-01 (observation, not a contract divergence)

- **Fact**: in the 2026-12-01 direct reproductions, two distinct write requests, both sending `"id": "0"`,
  received the same id: the O-1 seed (`POST /pet`) and the O-4 write (`PUT /pet`) both got
  `9223372036854775807`, which is 2^63−1, the largest `int64` value. The O-4 write replaced the record the O-1
  reproduction had left, and the O-4 cleanup deleted it. On 2026-11-29 the assigned ids were distinct and
  increasing (`9223372016900050426`, `…050430`, `…050434`, `…050436`). The 2026-12-01 `findByTags` result
  contained ids up to `9223372036854775789`.
- **Hypothesis (not verified)**: the server's id sequence may have reached its limit.
- **Observed implication**: receiving an id from a write request did not show that the record belonged only to
  that request.

## Server-assigned ids on 2026-12-02 (observation, not a contract divergence)

- **Fact — reuse after deletion**: in the run of 2026-12-02 at 16:18 (local clock, UTC−03:00), US-010 CT-001
  created a Pet that received id `9223372036854775306`, confirmed it and deleted it (`200`). Seconds later, the
  Pet created by US-010 CT-003 received the same id. The ownership check read the new Pet's marker, so the
  deletion that followed acted on that case's own Pet.
- **Fact — range**: the ids assigned in that run were `9223372036854775292` to `9223372036854775306`, about 500
  below `9223372036854775807` (2^63−1), and lower than ids seen on 2026-12-01 (2^63−1, assigned twice; up to
  `9223372036854775789` in a `findByTags` result).
- **Projection (not observed)**: if the assigned ids reach 2^63−1 again, repeated ids may become more frequent,
  as on 2026-12-01. When that will happen, and how the server will then behave, has not been determined.
- **Observed implication**: the server may reuse an id after deletion. Therefore, an id returned by the server
  is not guaranteed to remain unique across successive creations or permanently associated with one creation.
  Before deleting or changing a Pet it created, a case confirms that the record still carries its marker.

## Server-assigned ids on 2026-12-04 (observation, not a contract divergence)

- **Fact — the same id for two cases**: in the run of US-003 on 2026-12-04 at 17:18 (local clock, UTC−03:00),
  the `POST /pet` of CT-001 (17:18:12) received id `9223372036854775807` (2^63−1). The case's ownership check
  (17:18:14) read its marker, and its `PUT` (17:18:54), sent with that id as an integer and `name`
  `lkdf-updated`, returned `200` with the new name and the marker. Four seconds later (17:18:58), the `PUT` of
  CT-004, sent with `"id": "0"`, also received `9223372036854775807`; its response showed `name` `""` and
  `status` `invalid_status_value`. CT-004 overwrote the content stored under the same id that CT-001 had
  created and updated.
- **Fact — repeated server-assigned value**: `9223372036854775807`, the largest positive value an `int64` can
  hold, was assigned again, as on 2026-12-01. This is what the 2026-12-02 projection anticipated; it was
  observed in one run.
- **Not known**: whether `9223372036854775807` held another client's record before the `POST` of CT-001.
- **Observed implication**: the marker-based ownership check is valid when the record is read; it does not
  give the case exclusive use of the id until its next write, and it cannot prevent a concurrent or later
  write to the same id. In CT-001, 40 seconds passed between the check and the `PUT`. A `PUT /pet` with
  `"id": "0"` (CT-004) writes under whatever id the server assigns, which here was a record another case had
  just updated. One record remains under that id, with the content CT-004 sent; it was not deleted.

## Client-chosen ids on 2026-12-05 (observation, not a contract divergence)

The spec does not say whether the client or the server chooses a Pet's id; this section records what the server did
with an id the client chose.

- **Fact — direct reproduction (stage 0)**: on 2026-12-05 (server `Date` 11:28:51–11:28:54 GMT), with Python
  `requests`: `GET /pet/3320580728386068` returned `404`; `POST /pet` with `"id": 3320580728386068` (an integer
  chosen at random) and a marker tag returned `200` with that id; `GET /pet/3320580728386068` returned the same id
  and marker. No `DELETE` was sent.
- **Fact — suite run**: in the run of 2026-12-05 at 08:42 (local clock, UTC−03:00; US-003, US-007, US-008, US-009
  and US-010, on the code later committed as `ac1c197`), each of the 8 journeys that created a Pet sent an id its
  dataset chose in [10^15, 2^53−1] and received the same id; the later requests of each journey used it.
- **Change**: since commit `ac1c197`, the Pets the journeys create no longer receive a server-assigned id, and
  `POST Add Pet - Create For Precondition` fails if the response carries another id. The three "Server-assigned
  ids" sections above describe the earlier behavior; US-004 CT-001 still sends id `"0"` and receives a
  server-assigned id.
- **Not known**: whether any of these ids held another client's record before the `POST`; the journeys do not
  read the id before creating the Pet, since such a read would not be atomic with the write.
- **Observed implication**: choosing the id removes the dependence on the server's id sequence, which assigned the
  same id to different writes on 2026-12-01 and 2026-12-04. A random id makes a collision unlikely, not
  impossible, and the ownership check does not prevent a later write to the same id. One stage-0 reproduction and
  one suite run are not evidence of stability.

## Store operations: documented contract versus observed behavior (observation, not a divergence under monitoring)

These observations concern Swagger Petstore v2 only: the spec `swagger.json` (Swagger 2.0, `info.version`
1.0.7, read on 2026-12-01) and the server at `https://petstore.swagger.io/v2`, the base URL of every run
cited here. They are not claimed for other Petstore servers, which have their own contracts and were not
observed for these behaviors (`petstore_api_v_3_1` targets `https://petstore31.swagger.io/api/v31`, which
documents no store operations).

- **`GET /store/order/{orderId}` id range**: the v2 spec declares `orderId` with `minimum: 1`
  and `maximum: 10` ("For valid response try integer IDs with value >= 1 and <= 10. Other values will
  generated exceptions"). In both suite runs of 2026-11-29, the server assigned 19-digit ids to placed orders
  (e.g. `8565494129692769614`); in the run of 2026-12-03, it assigned consecutive 16-digit ids
  (`1796279200114946` to `1796279200114950`); in the run of 2026-12-04, the server assigned 13-digit ids in the
  range `7409652440311` to `7409652440314`; id `7409652440314` was reused after deletion, as described below.
  All three are outside the documented range, and `GET` returned `200` for them. Three observations on different
  days do not show how the server will assign ids later. On
  2026-11-29, `999999999`, also outside the documented range, returned `404` (`Order not found`). Impact:
  US-013 CT-001 reads an id outside the documented range. The assertions follow the documented response
  codes and were not changed.
- **`DELETE /store/order/{orderId}` success status**: the v2 spec documents only `400` and `404`. In both suite
  runs of 2026-11-29 and in the runs of 2026-12-03 and 2026-12-04 the server answered `200` (body
  `{"code":200,"type":"unknown","message":"<orderId>"}`).
  Impact: US-014 CT-001 asserts the observed `200`; the spec offers no documented success status to assert
  instead.
- **Order ids reused after deletion**: in each run of 2026-11-29, US-014 CT-001 deleted the order it had placed
  (`8565494129692769614` in the first run, `…769618` in the second), and seconds later the order placed by
  US-013 CT-001 received the same id. The store journeys therefore confirm ownership before deleting.
  US-014 CT-003 (`DELETE` 404) repeats a DELETE on an id it already deleted; a reused id would make that
  DELETE remove another client's order, and no check sent before it is atomic with it. The case runs
  only when the run declares an isolated environment (`--variable ISOLATED_ENVIRONMENT:True`, with
  `HOST_URL` pointing to a server no other client uses) and is skipped otherwise. In the run of 2026-12-03,
  the order placed after a deletion (US-014 CT-001, after US-013 CT-003 deleted `…114949`) received a new
  id; that one observation does not show that ids are no longer reused. In the run of 2026-12-04, US-013 CT-003
  deleted its order `7409652440314` (10:12:13), and the order US-014 CT-001 placed three seconds later received
  the same id. The ownership check of US-014 CT-001 found its own marker, and the case deleted the order it had
  placed. This is again consistent with id reuse; it does not show how often it happens.
- **Live run of 2026-12-03** (05:32 local time, UTC−03:00; US-011, US-013 and US-014, with
  `ISOLATED_ENVIRONMENT=False`): 4 passed, 3 failed, 1 skipped. The comparison with the 2026-11-29 baseline
  did not identify any new failure attributable to the Store migration.
  - The three failures are the same as in both runs of 2026-11-29: US-011 CT-002 (`200 != 400`), US-013
    CT-002 and US-014 CT-002 (`404 != 400`). They remain pending and are now documented above, in
    "Divergences under monitoring", as O-7, O-8 and O-9, respectively.
  - US-014 CT-003 was skipped on purpose: `ISOLATED_ENVIRONMENT` was not enabled (default value: `False`).
  - Each `petId` marker sent (`4788592459865`, `231330019328205`, `123225051491270`) was returned
    unchanged, as an integer, by both `POST` and `GET`. The ownership checks of US-013 CT-003 and US-014
    CT-001 passed; each case then sent one `DELETE`, and none was repeated.
  - No request was sent to `999999999`. The orders `1796279200114946` to `…114948` (US-011 CT-001,
    US-011 CT-002 and US-013 CT-001) remain on the server; `…114949` and `…114950` were deleted.
- **Live run of 2026-12-04** (10:12 local time, UTC−03:00; US-011, US-013 and US-014, with
  `ISOLATED_ENVIRONMENT=False`), after the change that sends `id`, `petId` and `quantity` as integers
  (commit `7e9e40e`; the run used that content before it was committed): 4 passed, 3 failed, 1 skipped,
  the same as the run of 2026-12-03.
  - The five `POST /store/order` requests sent carried `id`, `petId` and `quantity` as JSON numbers: the POM
    passes the payload to RequestsLibrary as `json=`, and the request bodies RequestsLibrary logged show the
    three values unquoted. The sixth Order payload, the precondition of US-014 CT-003, was not sent because
    the case was skipped. An offline probe with stubbed POM keywords had first shown that the six Order
    payloads reach the POM as integers.
  - The three failures are O-7, O-8 and O-9, with the same responses as before; US-014 CT-003 was skipped
    on purpose.
  - Each `petId` marker sent (`5705989325436`, `210021785732425`, `25548617629574`) was returned unchanged,
    as an integer, by both `POST` and `GET`. The ownership checks of US-013 CT-003 and US-014 CT-001 passed;
    each case then sent one `DELETE`, and none was repeated.
  - The orders `7409652440311` to `…313` (US-011 CT-001, US-011 CT-002 and US-013 CT-001) remain on the
    server; two orders that received the id `7409652440314` (US-013 CT-003, then US-014 CT-001) were each
    deleted by the case that placed them. This is one run, not evidence of stability across runs.

## User operations: documented contract, observed behavior and a hypothesis under monitoring

These observations concern Swagger Petstore v2 only: the spec `swagger.json` (Swagger 2.0, `info.version` 1.0.7,
read on 2026-12-01) and the server at `https://petstore.swagger.io/v2`. The evidence comes from four runs on
2026-11-29 (local time UTC−03:00): two full suite runs (13:53 and 13:54) and two runs of US-022 only (13:56). Only
the items the run of 2026-12-03 repeated (listed at the end of this section) have been observed again; the rest is
not claimed to describe the server today.

**Documented contract**

- `PUT /user/{username}` and `DELETE /user/{username}` document only `400` ("Invalid user supplied" /
  "Invalid username supplied") and `404` ("User not found"); no success status is documented. Both are
  described as "This can only be done by the logged in user."
- `POST /user` documents only `default` ("successful operation"). The spec does not say what happens when the
  username already exists.
- The spec does not define which usernames are invalid. The `400` datasets use this suite's own rule (a
  username with spaces).

**Behavior observed on 2026-11-29**

- Both full runs: US-020 CT-002 (`GET`, username with spaces) returned `404`, not `400`; US-021 CT-002
  (`PUT`, same username) returned `200`, not `400`; US-021 CT-003 (`PUT` on `nonexistent_user_999999999`)
  returned `200`, not `404`. US-021 CT-001 and US-022 CT-001 asserted the observed `200` of `PUT` and
  `DELETE`.
- `PUT` on the two fixed usernames above returned `200` with a new numeric `message` each time
  (`…758216`, `…758217` in the first run). `DELETE` on the same names returned `404` before the first `PUT`
  (13:54:22), `200` after it (13:55:11–12), `200` again after the next `PUT` (13:56:23), and `404` in the
  next run, which sent no `PUT` first (13:56:31–32). In these four runs, a `DELETE` on those names returned
  `200` only after a `PUT` from this suite.
- `POST /user`, `createWithArray` and `createWithList` returned `200` for usernames that probably already
  existed: in the second run `lkdf_user` had been written by the first, and within each run `createWithList`
  repeated the two names `createWithArray` had just written. No `GET` followed, so the effect (replace,
  duplicate or ignore) was not observed.
- `POST /user` returned `{"code":200,"type":"unknown","message":"<id>"}`, not the user. User ids were assigned
  near 2^63−1, and an id was given again after a deletion (`9223372036854758213` in the first run,
  `…758225` in the second). The operations under test use the username in the path, not the id.
- Text fields (`firstName`, `lastName`, `email`, `password`, `phone`) were returned by `GET` as sent. The
  values were fixed strings, not random markers.

**Hypothesis under monitoring (not observed directly)**

- `PUT /user/{username}` on a username with no record creates the user, as `PUT /pet` did for a Pet (O-5).
  The observations above are consistent with it, but no `GET` was sent between a `PUT` and the next
  `DELETE`, so the creation was not observed, and another client creating those names in the intervals is
  not excluded. A direct check (a `PUT` on an unused random username followed by a `GET`) has not been run.
  On the isolated Petstore server of the D12 run (2026-12-04), `PUT` requests created a user in two cases with
  different initial conditions: in US-021 CT-002 the username, which contains spaces, had no record on a new
  server; in US-021 CT-003 the user had just been deleted (see "Isolated Petstore server" below). This does
  not establish the behavior of the public server, where the hypothesis remains under monitoring.

**Suite expectation not met (not a documented-contract divergence)**

- **US-018 CT-002** (`Validate GET Login User - HTTP 400 BAD REQUEST`) sends `GET /user/login?username=&password=`
  and expects `400`. The spec declares `username` and `password` as required query parameters and documents
  `400` ("Invalid username/password supplied"), but it does not say that empty values are invalid: both
  parameters are present in this request. Expecting `400` for blank credentials is this suite's interpretation
  (comment of the dataset), not a documented rule, so this is not counted among the divergences under
  monitoring.
- **Observed**: `200`, body `{"code":200,"type":"unknown","message":"logged in user session:<number>"}`, in 4 of 4
  live suite runs, on 2 days (request times, local machine clock, UTC−03:00): 2026-11-29 at 13:54:27 and
  13:55:16; 2026-12-03 at 07:41:11 and 07:49:01.
- **Where it's asserted in this repo**: `src/flow/user/login_user/login_user_flow.resource`, keyword
  `GET Login User - Status Code 400`. The assertion was not changed.

**Impact on the tests**

- No assertion was changed to match the server. US-021 CT-002 and US-022 CT-002 write to a fixed username
  this suite did not create, and US-021 CT-003 and US-022 CT-003 write to a username their journey already
  deleted. These four cases run only when the run declares an isolated environment
  (`--variable ISOLATED_ENVIRONMENT:True`, with `HOST_URL` pointing to a server no other client uses) and are
  skipped otherwise. `ISOLATED_ENVIRONMENT` is a declaration by whoever runs the suite: nothing checks where
  `HOST_URL` points.
- The other user journeys create a user with a random username (`lkdf_` plus 12 hex digits) after
  confirming that the name is not in use, and, before a `PUT` or `DELETE`, run the marker-based ownership
  check (`lastName`, `GET Get User By Name - Confirm Ownership`). Neither check is atomic with the write that
  follows, and neither proves that the record is exclusive. The users created by US-020 CT-001 and
  US-021 CT-001 are left on the server; the suite has no general cleanup of its test data.
- US-015, US-016 and US-017 (creation) and US-018 CT-001 (login) take their users from TEST with a random
  username and marker, confirm that each name is not in use, create the users and read each one back. A
  complete run of these four `CT-001` cases leaves six more users on the server (one, two, two and one);
  a partial run leaves fewer. The records carry the `lkdf_` and `lkdf-owner-` prefixes, which show that they
  came from this suite but do not prove exclusive ownership. US-018 CT-001 checks the response of
  `GET /user/login` for the credentials of a user its journey created; it does not show that authentication
  works, because blank credentials also returned `200` (CT-002).
- **Live runs of the creation and login cases on 2026-12-03** (local time UTC−03:00; US-015 to US-019):
  - 07:41 (commit `0a66c72`): US-015, US-016 and US-017 stopped at "Variable ... not found" before sending any
    request: their test files did not import `src/resource/config/driven/data_driven.resource`. The dry-run does
    not resolve these variables, and the offline probe imported the aggregator itself, so neither had caught it.
    US-018 CT-001 created and kept `lkdf_212cbb1e2250`. The imports were added in `765dc02`; since then the real
    suites are also run offline under a network block before a live run, and every case that is not skipped must
    stop only at the blocked network.
  - 07:48 (commit `765dc02`): 4 passed, 2 failed. US-015, US-016 and US-017 passed: each name was free (`404`)
    before the `POST`, and each user was read back with the username and `lastName` marker it was sent
    (`lkdf_6a46ab344d2f`; `lkdf_b91cb4426c26` and `lkdf_88fa91167b6b` by `createWithArray`;
    `lkdf_e00d23276374` and `lkdf_a6a3e770ecfa` by `createWithList`; `lkdf_37ca2bdd42d4` by the login journey).
    `createWithArray` and `createWithList` answered only `{"message":"ok"}`; the reads confirmed the users.
    US-018 CT-001 failed on the login body (finding 1) and CT-002 on `200 != 400`, as before. US-019 passed.
  - No request went to a fixed username, and nothing was deleted: the seven users above remain on the server.
    This is one run of the corrected cases, not evidence of stability across runs.
- **Controlled run of 2026-12-03** (07:06 local time, UTC−03:00; US-020, US-021 and US-022, with
  `ISOLATED_ENVIRONMENT=False`): 4 passed, 1 failed, 4 skipped. The comparison with the 2026-11-29 runs did
  not identify any new failure attributable to the user migration.
  - The failure is the one of both runs of 2026-11-29: US-020 CT-002 (`GET` on a username with spaces)
    returned `404`, not `400`. It is pre-existing, was reproduced in this run, concerns the endpoint's
    response to the negative case, and has no known relation to the migration.
  - US-021 and US-022 CT-002 and CT-003 were skipped on purpose (`ISOLATED_ENVIRONMENT` not enabled), so
    no request wrote to a fixed username; the only request to one was the read of US-020 CT-002.
  - Each username was free (`404`) before its `POST`. Each `lastName` marker sent was returned unchanged by
    `GET`. The `PUT` (US-021 CT-001) and both `DELETE`s (US-020 CT-003, US-022 CT-001) followed a passing
    ownership check.
  - The `PUT` returned `200`; its content was not read back, so the update itself was not verified. The
    keyword teardown of the removed-user journey did not run (that case was skipped): it has been exercised
    only with stubbed POM keywords.
    On 2026-12-04, the teardown ran once against the isolated server of the D12 run (US-021 CT-003): it confirmed
    the marker and deleted the user recreated by the `PUT` (see "Isolated Petstore server" below). This
    execution exercised only the teardown path where a record exists; the teardown path where no record exists
    has not been exercised against a server.
  - A user id was given again after a deletion: US-020 CT-003 deleted `lkdf_6e2b408ab5d4` (id
    `9223372036854757626`) at 07:07:12, and the user created by US-021 CT-001 at 07:07:16 received the same
    id. The operations use the username in the path.
  - `lkdf_3cba4c2dde89` (US-020 CT-001) and `lkdf_fad6afb75c51` (US-021 CT-001) remain on the server;
    `lkdf_6e2b408ab5d4` and `lkdf_9f2ef3c1e909` were deleted. This is one run, not evidence of stability
    across runs.

## Isolated Petstore server: D12 run of 2026-12-04 (not the public server)

This section, unlike the rest of this file, does not describe the public demo server. It records what three
cases that run only with `--variable ISOLATED_ENVIRONMENT:True` received from a local Petstore:

- **Image**: `swaggerapi/petstore:1.0.7@sha256:87d0270162a94dc0fcbd553549139b28a10ffede3f1b2a5a9de56ab11be8d38e`,
  platform `linux/amd64`, with `SWAGGER_BASE_PATH=/v2`.
- **Network**: a Docker network with no route out; the server published no port and had no volume.
- **Spec**: a recursive comparison of the `swagger.json` the server returned against the public spec, made the
  same day, found zero differences. The only fields excluded were the root-level `host` and `schemes`; list
  order was compared too.
- **State**: each case ran against a new container, so the server started with no user record.
- **Scope**: every result in this section applies only to that image and configuration. It is not evidence
  about the public server or about other versions of the image, and the entries below are not divergences
  under monitoring (O-n).
- **Records**: kept outside this repository under the run id `d12-20261204-054758` (cases D4, D5 and D6); they
  are not versioned here.
- **Times**: local machine clock, UTC−03:00.

### US-021 CT-003: `PUT /user/{username}` after the user was deleted returned `200` and recreated it, not the documented `404`

- **Suite**: `test/user/update_user/US-021.robot` (CT-003 — `Validate PUT Update User - HTTP 404 NOT FOUND`)
- **Classification**: a documented-contract divergence, observed on the isolated server only.
- **Spec** (`paths./user/{username}.put`): responses `400` ("Invalid user supplied") and `404` ("User not found").
- **Expected**: `404`.
- **Observed** (case D6, 2026-12-04 at 07:50:16–17):
  1. `GET` on `lkdf_9afc333ae98e` returned `404` (the name was free).
  2. `POST /user` returned `200` (`"message":"12"`).
  3. The ownership read returned `200` with the `lastName` marker that was sent.
  4. `DELETE` returned `200`.
  5. `PUT` with `firstName` `Jane` returned `200`, body `{"code":200,"type":"unknown","message":"12"}`.
  6. The keyword teardown then read the user: `200`, with `firstName` `Jane` and the marker, a record that existed
     only through the `PUT`. It deleted the user (`200`).
  7. A read outside the suite, after the run, returned `404`.
- **Test result**: FAIL — expected HTTP `404`, received HTTP `200` (`200 != 404`).
- **Runs**: 1 of 1, on the isolated server only.
- **Cause**: not determined.
- **Where it's asserted in this repo**: `src/flow/user/update_user/update_user_flow.resource`, keyword
  `PUT Update User - Status Code 404`. The assertion was not changed.

### US-021 CT-002: `PUT /user/{username}` with a username containing spaces returned `200` and created the user

- **Suite**: `test/user/update_user/US-021.robot` (CT-002 — `Validate PUT Update User - HTTP 400 BAD REQUEST`)
- **Classification**: a suite expectation not met, not a documented-contract divergence. The spec documents `400`
  ("Invalid user supplied") but does not define which usernames are invalid; treating spaces as invalid is this
  suite's rule (see "User operations" above).
- **Observed** (case D5, 2026-12-04 at 06:51:22):
  1. A read outside the suite before the case: `GET` on `invalid username with spaces!` returned `404`.
  2. `PUT` returned `200`, body `{"code":200,"type":"unknown","message":"12"}`.
  3. The same read after the case returned `200`, with the user (`id` 12) and the fields the `PUT` sent.
  No volatile field was excluded from the comparison.
- **Test result**: FAIL — expected HTTP `400`, received HTTP `200` (`200 != 400`).
- **Runs**: 1 of 1, on the isolated server only.
- **Cause**: not determined.
- **Where it's asserted in this repo**: `src/flow/user/update_user/update_user_flow.resource`, keyword
  `PUT Update User - Status Code 400`. The assertion was not changed.

### US-022 CT-002: `DELETE /user/{username}` with a username containing spaces returned `404`

- **Suite**: `test/user/delete_user/US-022.robot` (CT-002 — `Validate DELETE Delete User - HTTP 400 BAD REQUEST`)
- **Classification**: a suite expectation not met, for the same reason as US-021 CT-002 (spec `400`, "Invalid
  username supplied", with no definition of an invalid username). The `404` is also consistent with the
  documented response for a user that does not exist (`404`, "User not found"), and the name had no record.
  The suite's expectation that a username containing spaces must produce `400` is not defined by the spec.
- **Observed** (case D4, 2026-12-04 at 06:42:35): `404`, empty body. The server was new, so the name had no
  record.
- **Test result**: FAIL — expected HTTP `400`, received HTTP `404` (`404 != 400`).
- **Runs**: 1 of 1, on the isolated server only.
- **Cause**: not determined.
- **Where it's asserted in this repo**: `src/flow/user/delete_user/delete_user_flow.resource`, keyword
  `DELETE Delete User - Status Code 400`. The assertion was not changed.

## Records this suite wrote or deleted on the shared server (incidents)

Unlike the rest of this file, this section records effects of this test suite, not divergences of the server.

- **What happened**: three cases used the fixed id `999999999` as an id presumed not to exist: `GET` (US-008 CT-003) and `DELETE` (US-010 CT-003) on `/pet/{petId}`, and `PUT /pet` (US-003 CT-003). On the shared server that id could be written by anyone, including this suite.
- **2026-11-29** (two suite runs, local time UTC−03:00):
  - 13:53:51 `DELETE /pet/999999999` returned `404` and 13:54:02 `GET /pet/999999999` returned `404` (Pet not found).
  - 13:54:04 `PUT /pet` with `"id": "999999999"` returned `200` and the server created a Pet with that id (`"name": "doggie"`).
  - 13:54:41, second run: `DELETE /pet/999999999` returned `200`, removing the Pet the first run had created. This is why US-010 CT-003 differed between the two runs.
  - 13:54:54 the second run's `PUT` created the Pet again; it was not deleted.
- **2026-12-02** (regression runs of the pet migration): at 13:51:00 `GET /pet/999999999` returned `200` with a Pet named `"Pet Fantasma"`, a record this suite did not write. At 13:51:10 US-010 CT-003 sent `DELETE /pet/999999999`, received `200`, and **deleted that record**. The next run's `GET` and `DELETE` on the id returned `404`.
- **2026-12-04** (17:18, local time UTC−03:00, one run of US-003): US-003 CT-001 and CT-004 wrote to the same
  id, `9223372036854775807`; the `PUT` of CT-004 overwrote the content CT-001 had created and updated (see
  "Server-assigned ids on 2026-12-04"). If that id held another client's record before the `POST` of CT-001,
  the `POST` replaced it; this was not checked. The record left under that id was not deleted.
- **2026-12-05** (07:41, local time UTC−03:00, one run of US-003 on the code later committed as `bcc4daa`):
  US-003 CT-001 and CT-004 each created a Pet with its own marker and received distinct ids,
  `9223372000001083638` and `9223372000001083640`; neither was 2^63−1. Each case confirmed its marker before its
  `PUT` and sent the `PUT` only to that id. Both records were left on the server with their markers. Whether
  either id held another client's record before the `POST` was not checked.
- **2026-12-05** (stage 0, server `Date` 11:28 GMT, direct reproduction): one Pet created under id
  `3320580728386068` with marker `lkdf-owner-91bd22acada9`, after a `GET` on the id returned `404`; it was not
  deleted.
- **2026-12-05** (08:42, local time UTC−03:00, one run of US-003, US-007, US-008, US-009 and US-010 on the code
  later committed as `ac1c197`): eight journeys each created a Pet under an id its dataset chose. Six records
  were left on the server: US-003 CT-001 (`3852554637215763`) and CT-004 (`2279791997555340`), US-007 CT-001
  (`1233209088569374`), US-008 CT-001 (`3904967162443275`), US-009 CT-001 (`6859623477743374`) and CT-002
  (`2173690242296670`). US-008 CT-003 and US-010 CT-001 deleted the Pet they had created. Whether any of these
  ids held another client's record before the `POST` was not checked.
- **What it shows**: a fixed id does not represent a missing resource on a shared server. A `DELETE` or a `PUT` on such an id can delete or overwrite another client's data, and on this server `PUT /pet` on an id with no record created one.
- **Fixed usernames written by the user creation cases**: until this change, every run of US-015 sent `POST /user` with the username `lkdf_user`, and every run of US-016 and US-017 sent `lkdf_user_one` and `lkdf_user_two` (on 2026-11-29, at 13:54:18–20 and 13:55:07–09; earlier runs are not recorded). The server answered `200` each time; what it did with an existing username is not known. If another client had a user with one of these names, this suite may have changed it. The records that may remain under these names are not deleted: nothing shows that they are this suite's.
- **Change**: US-008 CT-003 and US-010 CT-003 now create a Pet, delete it, and act on that id (`PET - GET BY ID - GET - REMOVED PET`, `PET - DELETE - DELETE - REMOVED PET`). Before deleting a Pet it created, each of these journeys, and US-010 CT-001, reads it back and requires the marker tag the case sent (`GET Get Pet By Id - Confirm Ownership`); if the record does not match, nothing is deleted. US-009 runs the same check before its form update. US-003 CT-001 and, since commit `bcc4daa`, US-003 CT-004 run the same check before their `PUT`. Since commit `ac1c197`, the ten Pet-creating journeys of US-003, US-007, US-008, US-009 and US-010 create their Pets under ids chosen by their datasets, rather than ids assigned by the server; US-004 CT-001 still sends id `"0"` (see "Client-chosen ids on 2026-12-05"). Neither the ownership check nor client-side id selection proves that the id is exclusive. US-003 CT-003 (`PUT`) was skipped with the `robot:skip` tag from 2026-12-02 until commit `4310c26`; it now creates a Pet, confirms its marker, deletes it and sends the `PUT` under that id, and it runs only when the run declares an isolated environment (O-5). No dataset holds `999999999` any more. The store `404` cases no longer use a fixed id: US-013 CT-003 places an order, confirms it, deletes it and reads that id; US-014 CT-003, which would repeat the DELETE, is skipped unless the run declares an isolated environment. US-010 CT-003 (`PET - DELETE - DELETE - REMOVED PET`) also repeats a DELETE on the id it deleted; a reused id (observed for Pets on 2026-12-02) would make it delete another client's Pet. It now runs under the same condition as US-014 CT-003 and is skipped otherwise; before this change it ran on the shared server without that restriction, last on 2026-12-02. On 2026-11-29 the user cases also wrote to two fixed usernames, `nonexistent_user_999999999` and `invalid username with spaces!`: `PUT` (US-021 CT-002 and CT-003) returned `200` on both, and a later `DELETE` (US-022 CT-002 and CT-003) on each returned `200` (user operations section). Records with these names may have belonged to another client; no `GET` was sent to check. The user `404` cases no longer use a fixed username: US-020 CT-003 creates a user, checks its marker, deletes it and reads the name; the four user cases that write to a fixed username or to a username their journey already deleted run only when the run declares an isolated environment. In the run of 2026-12-02 at 16:18 (local clock), no request was sent to `999999999` and all five ownership checks passed.

---

## Reporting upstream

Findings 1 and 2 are reproducible against the public demo and are reasonable
candidates to report to the maintainers of the hosted Swagger Petstore
instance (`swagger-api/swagger-petstore` on GitHub). Ready-to-submit issue
drafts (title + body, and the exact `gh issue create` command) live in
`github_issues/swagger-api_swagger-petstore/` — they haven't been filed yet
because `gh` wasn't available in the environment that authored them. See
`github_issues/README.md` for the submission steps. Findings 3 and 4 have no upstream draft yet. The divergences
under monitoring (O-1 to O-10) should not be reported upstream while they are not classified as confirmed findings.
