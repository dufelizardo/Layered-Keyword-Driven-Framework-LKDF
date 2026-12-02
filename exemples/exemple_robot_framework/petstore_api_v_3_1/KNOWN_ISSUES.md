# Known issues found against the live Petstore OpenAPI 3.1 demo server

This file documents real discrepancies between the official OpenAPI 3.1 spec
(`https://petstore31.swagger.io/api/v31/openapi.json`) and the actual behavior
of the public demo server (`https://petstore31.swagger.io`), discovered while
building and running this example. The findings below were identified
through this example's test results and, where applicable, direct HTTP
reproduction. The assertions follow the contract documented when this example's tests were authored. These are not
defects in this suite.

**About the spec references below:** the OpenAPI details quoted in each entry (documented responses, the
`petId` range) were recorded when this file was first written. They have not been re-checked against the current
`openapi.json`, so they are marked "not re-verified" until they are.

---

## V31-F-1. `PUT /pet` accepts a payload containing an empty `name` and an out-of-enum `status`; a type mismatch on `POST /pet` returns `400`, not `405`

- **Suites**: `test/pet/update_pet/US-002.robot` (CT-004), `test/pet/add_pet/US-023.robot` (CT-002)
- **Spec** (not re-verified): `updatePet` documents 405 "Validation exception"; `addPet` documents 405 "Invalid input".
- **`PUT /pet`, US-002 CT-004**: the payload FLOW builds, with `"name": ""` and `"status": "invalid_status_value"`
  merged in from `${update_pet_invalid_data_405}`.
  - Expected: `405`.
  - Actual: `200`. The server echoes back `"name":""` and `"status":"invalid_status_value"`.
- **`POST /pet` with a type mismatch, US-023 CT-002**: the payload FLOW builds, with `"name": ""` and
  `"photoUrls": ""` (a string instead of an array) merged in from `${add_pet_invalid_data_405}`.
  - Expected: `405`.
  - Actual: `400`, with a deserialization error in the body:
    ```
    Cannot coerce empty String ("") to element of `java.util.ArrayList` (but could if coercion was enabled using `CoercionConfig`)
    ```
- **Not covered by the recorded runs**: `POST /pet` with correctly typed but invalid values (an empty `name` with
  `photoUrls` as an array, or an out-of-enum `status`). An earlier version of this file stated that it is also
  accepted with `200`; no recorded execution supports or contradicts that.
- **Verified**: suite runs only, on 2026-11-29 (test start times, local machine clock, UTC−03:00).
  - US-002 CT-004: `200 != 405` in 2 of 2 runs (13:55:32, 13:55:41).
  - US-023 CT-002: `400 != 405` in 2 of 2 runs (13:55:27, 13:55:36).
  - No direct reproduction was recorded.
- **Impact**: for these inputs the documented `405` is not returned. The content violations on `PUT` are accepted,
  and the type mismatch on `POST` comes back as `400`.
- **Where it's asserted in this repo**: `src/flow/pet/update_pet/update_pet_flow.resource`, keyword
  `PUT Update Pet - Status Code 405`; `src/flow/pet/add_pet/add_pet_flow.resource`, keyword
  `POST Add Pet - Status Code 405`. The assertions follow the contract documented when this example's tests were authored.

## V31-F-2. `GET /pet/{petId}` does not return the documented status for `petId=1` and `petId=999999999`

- **Suite**: `test/pet/get_pet_by_id/US-024.robot` (CT-002, CT-003)
- **Spec** (not re-verified): the `petId` path parameter is documented with `exclusiveMinimum: 1,
  exclusiveMaximum: 10` (only 2-9 valid), with `400` "Invalid ID supplied" and `404` "Pet not found".
- **`petId=1`, CT-002** (`${get_pet_by_id_invalid_id_400}`):
  - Expected: `400`.
  - Actual: `200`, with a Pet body (`"id":1`, `"name":"Cat 1"`).
- **`petId=999999999`, CT-003** (`${get_pet_by_id_nonexistent_id_404}`):
  - Expected: `404`.
  - Actual: `400`, body `Bad Request: Invalid ID supplied`.
- **Verified**: suite runs only, on 2026-11-29 (test start times, local machine clock, UTC−03:00).
  - CT-002: `200 != 400` in 2 of 2 runs (13:55:28, 13:55:37).
  - CT-003: `400 != 404` in 2 of 2 runs (13:55:29, 13:55:38).
  - No direct reproduction was recorded.
- **Hypothesis (not verified)**: the server may apply an upper-bound check that differs from the documented range.
  An earlier version of this file also stated that no value tried returned `404`; the values tried were not
  recorded.
- **Reproduction commands (not executed for this record)**:
  ```
  curl -i https://petstore31.swagger.io/api/v31/pet/1            # expected 400 per spec
  curl -i https://petstore31.swagger.io/api/v31/pet/999999999    # expected 404 per spec
  ```
- **Where it's asserted in this repo**: `src/flow/pet/get_pet_by_id/get_pet_by_id_flow.resource`, keywords
  `GET Get Pet By Id - Status Code 400` and `GET Get Pet By Id - Status Code 404`. The assertions follow the
  contract documented when this example's tests were authored.

---

## Under monitoring

The entry below was first recorded as a confirmed finding. The evidence recorded since contradicts its main
claims, so it is no longer classified as a confirmed issue. Both observations are kept until it can be checked
again.

### V31-O-1. `PUT /pet` was reported to return HTTP 500 when updating an existing pet id

- **Suite**: `test/pet/update_pet/US-002.robot` (CT-001 avoids it with a random id; CT-003 sends an existing id)
- **Spec** (not re-verified): `updatePet` documents 200/400/404/405; no 500.
- **Original observation**: A previous direct HTTP observation reportedly returned HTTP 500 when updating an
  existing pet ID. That reproduction was not retained with a date or response record. As originally written:
  the first `PUT` for a new `id` returned `200` (effectively a create), every later `PUT` for the same `id`
  returned `Internal Server Error: Unexpected error` with HTTP 500, and ids such as `0`, `1`, `10` and
  `999999999` were reported to fail immediately.
- **Recorded evidence**: In the two recorded suite executions on 2026-11-29, the same ID (`999999999`) returned
  HTTP 200 in both recorded executions (US-002 CT-003, test start times 13:55:31 and 13:55:40, about 9 seconds apart; the
  response echoed the Pet with `"id":999999999`). The test failed with `200 != 404`, not with the `500` an earlier
  version of this file reported for this case. Ids `0`, `1` and `10` were not exercised.
- **Attempt on 2026-12-01 (no new evidence)**: a direct reproduction with Python `requests` was prepared, using
  the original repro body with a random nine-digit id. Its pre-check, `GET /pet/<id>` to check whether the id was
  already in use, returned `400` with body `Bad Request: Invalid ID supplied` (server `Date: Tue, 01 Dec 2026
  21:42:56 GMT`), as `999999999` did in V31-F-2. That response shows neither that the id exists nor that it is
  absent, so the two `PUT` requests were not sent. This attempt produced no evidence about the reported `500`.
- **Status**: The original behavior has not been independently reproduced or verified since. This item remains
  under monitoring and is not classified as a confirmed issue.
- **Effect on this suite**: `src/flow/pet/update_pet/update_pet_flow.resource` generates a fresh random id on
  every call (`Generate Fresh Pet Id`) because of the original observation. That workaround is unchanged.
- **Repro** (as originally recorded, not re-run):
  ```
  curl -X PUT https://petstore31.swagger.io/api/v31/pet -H "Content-Type: application/json" \
    -d '{"name":"doggie","photoUrls":["string"],"id":555000111}'   # reported: 200, creates it
  curl -X PUT https://petstore31.swagger.io/api/v31/pet -H "Content-Type: application/json" \
    -d '{"name":"doggie","photoUrls":["string"],"id":555000111}'   # reported: 500, same id again
  ```

**About the times above:** suite start times come from Robot Framework's `output.xml` and use the local machine
clock (UTC−03:00). Both runs are from 2026-11-29; no other live suite execution of this example has been
recorded. The 2026-12-01 pre-check noted under V31-O-1 was a single direct request, not a suite run.

---

## Reporting upstream

Ready-to-submit issue drafts for `swagger-api/swagger-petstore` live in
`github_issues/swagger-api_swagger-petstore/` (same convention as `petstore_api_v_2`) - not yet filed, since `gh`
was not available when this was authored. See `github_issues/README.md` for the submission steps.

- The draft for V31-F-1 (`no_field_validation_enforced.body.md`) also says that `POST /pet` accepts invalid
  values with `200`, which the recorded runs do not cover; review it against V31-F-1 before filing.
- The draft for V31-O-1 (`put_pet_500_on_existing_id.body.md`) is kept but suspended: it should not be filed while
  V31-O-1 is under monitoring.
