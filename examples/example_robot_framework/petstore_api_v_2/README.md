# Petstore API v2 — LKDF Robot Framework Example

A full-surface example of the Layered Keyword-Driven Framework (functional execution order TEST → SCENARIO → FLOW → POM; implementation order POM → FLOW → SCENARIO → TEST), targeting the classic **Swagger Petstore v2** public demo:

- Docs: https://petstore.swagger.io/#/
- Spec: https://petstore.swagger.io/v2/swagger.json
- Host: `https://petstore.swagger.io/v2`

## Coverage

All 20 documented operations across the three tags, one Robot Framework test suite (`US-0NN`) each:

| Tag | Operation | Suite | Path |
|---|---|---|---|
| pet | updatePet | US-003 | `test/pet/update_pet` |
| pet | addPet | US-004 | `test/pet/add_pet` |
| pet | uploadFile | US-005 | `test/pet/upload_file` |
| pet | findPetsByStatus | US-006 | `test/pet/find_by_status` |
| pet | findPetsByTags (deprecated) | US-007 | `test/pet/find_by_tags` |
| pet | getPetById | US-008 | `test/pet/get_pet_by_id` |
| pet | updatePetWithForm | US-009 | `test/pet/update_pet_with_form` |
| pet | deletePet | US-010 | `test/pet/delete_pet` |
| store | placeOrder | US-011 | `test/store/place_order` |
| store | getInventory | US-012 | `test/store/get_inventory` |
| store | getOrderById | US-013 | `test/store/get_order_by_id` |
| store | deleteOrder | US-014 | `test/store/delete_order` |
| user | createUser | US-015 | `test/user/create_user` |
| user | createUsersWithArrayInput | US-016 | `test/user/create_users_with_array_input` |
| user | createUsersWithListInput | US-017 | `test/user/create_users_with_list_input` |
| user | loginUser | US-018 | `test/user/login_user` |
| user | logoutUser | US-019 | `test/user/logout_user` |
| user | getUserByName | US-020 | `test/user/get_user_by_name` |
| user | updateUser | US-021 | `test/user/update_user` |
| user | deleteUser | US-022 | `test/user/delete_user` |

`findPetsByTags` is marked `deprecated: true` in the spec (read on 2026-12-01), and it is the only deprecated operation of the 20. It is covered because it is still documented, not because it is a recommended operation.

Each suite has one `CT-00N` test case per HTTP status code the operation actually documents (a `200` happy path is always included even where the spec omits it, matching observed live-server behavior).

## Structure

```
src/
├── pom/                      # raw HTTP calls only, zero assertions
│   ├── common/                   shared session bootstrap (Get Petstore V2 Session)
│   └── {pet,store,user}/<op>/    one *_pom.resource per operation
├── flow/                      # dispatch by status code, functional assertions, schema checks; some FLOWs still build request data (see below)
│   ├── common/                   shared schema_validation_flow.resource (4 generic Validate* keywords)
│   └── {pet,store,user}/<op>/
├── scenario/                  # composes the journey and forwards the data to FLOW
│   └── {pet,store,user}/<op>/
└── resource/
    ├── config/{driven,schema}/   single aggregators every test imports
    ├── data_driven/{pet,store,user}/   datasets selected by TEST (pet: valid, seed and negative cases; store: seed and negative cases; user: seed, update and negative cases), grounded in the OpenAPI spec
    └── schema/{pet,store,user}/        response schemas (Pet/Order/User/ApiResponse) for Validate Object/Array Schema
test/
└── {pet,store,user}/<op>/US-0NN.robot
```

Endpoints that need an existing resource (a pet, order, or user) create a fresh one first, so the `200` case always has something real to act on rather than a hardcoded id that may no longer exist on the shared public server. ADR-009 (Accepted) places this cross-operation composition in SCENARIO. The pet, store and user operations follow it (see `doc/05_patterns.md`, "Seed-data pattern").

- **Pet operations (`add_pet`, `get_pet_by_id`, `delete_pet`, `update_pet_with_form`)** follow ADR-004: TEST selects every dataset from `src/resource/data_driven/pet/pet_driven.resource`, including the payload of the pet to seed (`*_seed_pet`) and the form fields. Their FLOWs use only the data they receive and do not build pet data themselves. `get_pet_by_id`, `delete_pet` and `update_pet_with_form` follow ADR-009: their SCENARIOs create the pet through `POST Add Pet - Create For Precondition` (the `add_pet` FLOW, which asserts the creation and returns the id) and forward the id to the operation's FLOW. No regressions attributable to the migration were observed in the post-migration execution of 2026-12-02, assessed against the historical baseline. `update_pet` (US-003) also follows ADR-004 and ADR-009: TEST passes the complete Pet in each of its cases, derived from `add_pet_valid_payload`, and its FLOW sends it under the id it receives, since `PUT /pet` carries the id in the body. CT-001 updates a Pet its journey created, after the marker-based ownership check. CT-003 creates a Pet, deletes it and sends the `PUT` under the deleted id; it runs only with `--variable ISOLATED_ENVIRONMENT:True`, because on a shared server that id can be given to another client's Pet and `PUT /pet` on an id with no record created the Pet (`KNOWN_ISSUES.md`, O-5). Its journey ends with a conditional teardown that deletes the Pet only if a new read confirms the case's marker. CT-002 passes its id from TEST. CT-004 follows the existing-pet journey of CT-001 and sends its invalid Pet (empty `name`, `status` outside the enum, the same marker) under the id its journey created. Before this change it sent id `"0"` (O-4), and in the live run of 2026-12-04 that `PUT` received the id CT-001 had just updated and overwrote its content (`KNOWN_ISSUES.md`, "Server-assigned ids on 2026-12-04"). Every Pet a journey creates (US-003, US-007, US-008, US-009, US-010) carries an integer id its dataset chose at random, and the precondition FLOW requires the server to create the Pet under that id, so the journeys no longer depend on the ids the server assigns (`KNOWN_ISSUES.md`, "Server-assigned ids"). A random id makes a collision with another record unlikely, not impossible, and the ownership check confirms the record before the `PUT`, not afterwards. US-004 CT-001 still sends id `"0"` and receives the id the server assigns.
- **Store operations (`get_order_by_id`, `delete_order`)** follow ADR-004 and ADR-009: TEST selects the order to place (`*_seed_order`, `*_removed_order_404` in `src/resource/data_driven/store/store_driven.resource`), and their SCENARIOs place it through `POST Place Order - Create For Precondition` and forward the id. Before deleting an order it placed, a journey confirms that the record still carries the `petId` marker its dataset generated. The `404` case of `delete_order` (US-014 CT-003) repeats a DELETE on an id it already deleted, so it runs only with `--variable ISOLATED_ENVIRONMENT:True` and `--variable HOST_URL:<url>` pointing to a server no other client uses; otherwise it is skipped. Pet US-010 CT-003 repeats a DELETE in the same way and runs under the same condition. The variable is a declaration by whoever runs the suite: nothing checks where `HOST_URL` points. The live run of 2026-12-03 found no new failure attributable to this change: the three `CT-002` failures of US-011, US-013 and US-014 are the same as on 2026-11-29 and remain pending, and US-014 CT-003 was skipped on purpose (`KNOWN_ISSUES.md`, store operations). `place_order` (US-011) also follows ADR-004: TEST passes the complete order in both of its cases (`place_order_new_order_200`, `place_order_invalid_data_400`), and its FLOW sends it without building or defaulting any field.
- **User operations (`get_user_by_name`, `update_user`, `delete_user`)** follow ADR-004 and ADR-009: TEST selects the user to create and, for `update_user`, the payload of the `PUT` (`src/resource/data_driven/user/user_driven.resource`). Their SCENARIOs confirm that the username is not in use, create the user through `POST Create User - Create For Precondition` and forward the username. Before a `PUT` or `DELETE`, a journey runs the marker-based ownership check (`lastName`). The cases that write to a fixed username or to a username their journey already deleted (US-021 and US-022, CT-002 and CT-003) run only with `--variable ISOLATED_ENVIRONMENT:True`; the variable is a declaration by whoever runs the suite. The removed-user journey of `update_user` ends with a keyword teardown whose cleanup is armed only after this execution completed the POST and confirmed the expected username and ownership marker (which does not prove that it created the record), and which then deletes the user only if a new read confirms the case's marker. The controlled run of 2026-12-03 found no new failure attributable to this change: the `CT-002` failure of US-020 is the same as on 2026-11-29, and the four protected cases were skipped on purpose. The `PUT` of US-021 CT-001 returned `200` without its content being read back, and the teardown has been exercised only with stubbed POM keywords (`KNOWN_ISSUES.md`, user operations). The creation cases (US-015, US-016, US-017) and the login case (US-018 CT-001) also take their users from TEST, with a random username and marker: each journey confirms that the names are not in use, creates the users and reads each one back, because a `200` alone does not show that a user was stored. The name-in-use check reduces the risk of a collision but does not guarantee that a `POST` overwrites nothing. US-018 CT-001 logs in with the credentials of the user its journey created; it checks the endpoint's response, not authentication, since the server also answered `200` to blank credentials (CT-002). Created users are left on the server: a complete run of the `CT-001` cases of US-015 to US-018 leaves six, in addition to the two of US-020 CT-001 and US-021 CT-001, and they accumulate from run to run; the suite has no general cleanup. In the live run of 2026-12-03 at 07:48, US-015, US-016 and US-017 passed: each of the six users was created under a free random name and read back with its marker. US-018 CT-001 and CT-002 still fail for the reasons recorded in `KNOWN_ISSUES.md` (the login body, finding 1; `200` for blank credentials). An earlier run that day, at 07:41, stopped US-015 to US-017 at "Variable not found" before any request: their test files did not import the data aggregator, which the dry-run and the offline probe had not caught. This is one run, not evidence of stability across runs (`KNOWN_ISSUES.md`, user operations).
- **Pilot: `find_by_tags` (US-007 CT-001)** composes its precondition in SCENARIO instead: `PET - FIND BY TAGS - GET - EXISTING PET` calls `POST Add Pet - Create For Precondition` (the `add_pet` FLOW, which asserts the creation and returns the id) and then `GET Find Pets By Tags - Status Code 200` with the tag TEST selected and that id. TEST provides the Pet and a tag generated for the suite with a random suffix, to avoid collisions (`find_by_tags_*` in `pet_driven.resource`). This follows ADR-009 (Accepted), like the pet operations above. It was initially blocked by an endpoint-variable collision between imported POMs; after the endpoint variables were renamed, the first subsequent live execution passed. The Pet it creates is not deleted afterwards.
- **Other operations whose FLOW still builds or defaults request data itself** (`find_by_status`, `upload_file`) are outside this change.

## Running

```bash
./run_tests.sh            # or run_tests.ps1 on Windows — writes to ./results/, forwards extra robot args
./run_tests.sh --dryrun   # syntax/import check only, no real HTTP calls
```

VSCode's "Run Test" CodeLens uses a different, repo-wide output path — see `.vscode/launch.json` at the repo root.

## Known limitations

`petstore.swagger.io` is a real, shared, public demo instance. `KNOWN_ISSUES.md` documents four confirmed discrepancies and ten additional divergences under monitoring (O-1 to O-10) between the live server and its own documented spec. These server-contract observations are not, by themselves, defects in the suite; O-3 also records the test-isolation concern US-007 CT-001 had in the runs of 2026-11-29, since addressed by the pilot redesign above. Negative test cases (400/404/405) are built from real spec rules. In the live runs recorded so far, several did not return the documented status: some returned `200`, malformed ids returned `404` instead of `400`, and some invalid payloads returned `500`. These observations are limited to the executions recorded so far; only the cases listed in `KNOWN_ISSUES.md` have been formally tracked. The assertions follow the documented contract and have not been changed to match the server's observed behavior.

Two findings from `KNOWN_ISSUES.md` have ready-to-submit upstream issue drafts in `github_issues/swagger-api_swagger-petstore/` (not yet filed — see that folder's `README.md`).
