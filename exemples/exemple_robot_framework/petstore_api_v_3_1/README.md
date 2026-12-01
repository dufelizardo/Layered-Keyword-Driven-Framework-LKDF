# Petstore API v3.1 — LKDF Robot Framework Example

Same Layered Keyword-Driven Framework pattern as [`petstore_api_v_2`](../petstore_api_v_2), targeting the real **Swagger Petstore OpenAPI 3.1** reference server:

- Docs: https://petstore31.swagger.io/#/
- Spec: https://petstore31.swagger.io/api/v31/openapi.json
- Host: `https://petstore31.swagger.io/api/v31`

## Coverage

Unlike the v2 demo, this OpenAPI 3.1 reference server only documents **3 operations, all under the `pet` tag** — there is no `store` or `user` here:

| Operation | Suite | Path |
|---|---|---|
| updatePet (PUT /pet) | US-002 | `test/pet/update_pet` |
| addPet (POST /pet) | US-023 | `test/pet/add_pet` |
| getPetById (GET /pet/{petId}) | US-024 | `test/pet/get_pet_by_id` |

`US-002` predates this repo's v2 example and was migrated here (host + structure corrected, `addPet`/`getPetById` added new); `US-023`/`US-024` continue the global suite numbering used across every Robot Framework example in this repo.

The `Pet` schema in this version genuinely includes `availableInstances`, `petDetailsId` and `petDetails` (a nested `PetDetails{id, category, tag}` object) on top of the classic fields — these are real fields in the OpenAPI 3.1 spec, not present in the v2 example.

## Structure

Same layering as `petstore_api_v_2` (see that README for the general shape), scoped down to a single `pet/` resource group since that's all this server has:

```
src/
├── pom/{common, pet/<op>/}
├── flow/{common, pet/<op>/}
├── scenario/pet/<op>/
└── resource/{config, data_driven/pet, schema/pet}
test/pet/<op>/US-0NN.robot
```

## Test data: current implementation (divergence from ADR-004)

Under ADR-004, TEST selects and provides every value a case uses, and FLOW only uses what it receives. This example has not been migrated to that yet: its FLOWs still build or default request data themselves.

- `add_pet_flow.resource` builds the Pet payload (`Build Add Pet Payload`); `US-023` CT-001 passes `${EMPTY}`.
- `update_pet_flow.resource` builds the Pet payload (`Build Flexible Update Pet PUT Payload`) and generates a random `id` on every call (`Generate Fresh Pet Id`); `US-002` CT-001 passes `${EMPTY}`.
- `get_pet_by_id_flow.resource` defaults the pet id to `5` when TEST passes `${EMPTY}`, as `US-024` CT-001 does.

The negative cases already pass datasets from `src/resource/data_driven/pet/`, but the payload ones are merged by FLOW into the payload it builds. This is the current implementation, not the intended architecture; compare `petstore_api_v_2`, where the pet operations that seed data were migrated so that TEST selects every dataset.

## Running

```bash
./run_tests.sh            # or run_tests.ps1 on Windows — writes to ./results/, forwards extra robot args
./run_tests.sh --dryrun   # syntax/import check only, no real HTTP calls
```

## Known limitations — read this before trusting a red/green result

The live server's observed behavior shapes how the tests are written. Full detail, with the recorded evidence, in `KNOWN_ISSUES.md`; short version:

1. **`PUT /pet` accepts a payload containing an empty required `name` and an out-of-enum `status` with `200`, and a JSON *type* mismatch on `POST /pet` (`photoUrls` as a string) returns `400`, not the documented `405` (`KNOWN_ISSUES.md`, V31-F-1).** `POST /pet` with correctly typed but invalid values is not covered by the recorded runs.
2. **`GET /pet/{petId}` returns `200` for `petId=1` instead of `400`, and `400` for a nonexistent id instead of the documented `404` (`KNOWN_ISSUES.md`, V31-F-2).** The documented `petId` range (`exclusiveMinimum: 1, exclusiveMaximum: 10`) has not been re-checked against the current spec.
3. **Under monitoring, not a confirmed issue: `PUT /pet` was reported to return HTTP 500 when the same `id` is updated again (`KNOWN_ISSUES.md`, V31-O-1).** The recorded runs of 2026-11-29 contradict it: id `999999999` returned `200` in both recorded executions. `update_pet_flow.resource` still generates a fresh random id on every call because of that report (data generated inside FLOW; see "Test data" above).

None of the above are defects in this suite: the assertions follow the contract documented when this example's tests were authored and have not been changed to match the server's observed behavior. The tests that exercise V31-F-1 and V31-F-2 failed in the live runs recorded so far (2026-11-29). Upstream issue drafts are in `github_issues/swagger-api_swagger-petstore/` (not yet filed); the one for V31-O-1 is suspended while it is under monitoring — see that folder's `README.md`.

## Status

Live evidence for this example is limited to two suite runs on 2026-11-29 (all 9 test cases, around 13:55 local machine time, UTC−03:00). Both runs had the same result: 4 cases passed and 5 failed.

| Suite | Passed | Failed (actual != expected) |
|---|---|---|
| US-002 | CT-001, CT-002 | CT-003 (`200 != 404`), CT-004 (`200 != 405`) |
| US-023 | CT-001 | CT-002 (`400 != 405`) |
| US-024 | CT-001 | CT-002 (`200 != 400`), CT-003 (`400 != 404`) |

The failures are described in `KNOWN_ISSUES.md`: V31-F-1 (US-002 CT-004, US-023 CT-002), V31-F-2 (US-024 CT-002, CT-003), and the recorded evidence of V31-O-1 (US-002 CT-003). These results describe those two runs only, not the server's current behavior. The suite has not been run against the live server since; after those runs, the FLOW dispatchers were converted from `Run Keyword If` to native `IF` (commit `5840787`, 2026-11-30), and the current code passes a dry-run (syntax and imports only, no HTTP calls).
