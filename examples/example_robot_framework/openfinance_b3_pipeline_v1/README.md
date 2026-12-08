# Open Finance B3 pipeline v1 (LCI) — LKDF Robot Framework Example

An example of the Layered Keyword-Driven Framework (functional execution order TEST → SCENARIO → FLOW → POM;
implementation order POM → FLOW → SCENARIO → TEST) applied to the documentation of a real corporate API: the
Swagger 2.0 specifications of the B3 pipeline v1, stored in `examples/openFinance/`.

**Purpose.** This example does not test a B3 implementation and does not claim that any B3 system behaves as
described. It shows how LKDF turns real OpenAPI documentation into an organized, traceable test structure: reading
the contract, organizing operations and journeys, separating the responsibilities of TEST, SCENARIO, FLOW and
POM, documenting the datasets, composing distinct operations, and deriving the assertions from the contract.

- Contract: `examples/openFinance/pipelineb3v1lci.json` (LCI, `info.version` 1.2.1-rc23), referenced, not copied.
- basePath: `/pipeline/b3/v1/lci`. The spec's `host` is the placeholder `Caminho_backend`, not a destination.

## Verification states

Every expectation in this example carries one of these states:

| State | Meaning | Applies here |
|---|---|---|
| spec-derived | The expectation was extracted from the specification. | Every assertion |
| stub-verified | The structure, the composition and the assertions were exercised with simulated POM keywords. The simulated responses are built by this example from the spec; they are not responses of any server. | The 8 journeys (see "Offline verification record") |
| integration-verified | Observed against a real implementation. | Not applicable. This example has no reachable implementation, and that is not one of its acceptance criteria |

What each offline check can and cannot show:

| Check | Shows | Does not show |
|---|---|---|
| Dry-run | Syntax, resource loading and keyword/argument resolution of the 8 suites | Functional execution and assertions |
| Probe to the HTTP boundary (real POM, unreachable `HOST_URL`, network blocked) | That each case reaches its expected first request keyword, with no request sent | Responses, assertions, and the journey after the first call |
| Probe with stubbed POM keywords | The SCENARIO composition, the data forwarded between operations, the bodies sent, the FLOWs and their assertions against simulated responses | The real POM (it is replaced) and any behavior of the real API |

### Offline verification record (2026-12-05)

These three checks were first run on the code of commit `0411abd` (PR #42), and run again, all met, on the
post-merge revision (see "Post-merge revision", which lists what that second run added).

All three checks ran in-process with every network connection blocked; no request left the machine.

- **Dry-run:** 8 of 8 suites passed; 0 network attempts.
- **Probe to the HTTP boundary** (real POM, `HOST_URL:http://127.0.0.1:9`): each of the 8 cases reached exactly
  one request keyword, `POST On Session`, the first call of its journey, and failed there on the blocked
  connection. Every attempt was blocked and aimed at `127.0.0.1:9`.
- **Probe with stubbed POM keywords** (simulated responses built from the spec's response definitions):
  - With conformant responses, the 8 journeys passed.
  - Each journey made exactly its planned calls, in order.
  - `tickerSymbol`, `ballastCreditCode`, the US-029 query, the US-030 lot and the seed's issuer account (US-034)
    were forwarded unchanged.
  - The bodies sent equal the datasets. The four ballast payloads carry distinct `scrContractCode` values. The
    US-033 body is the seed's ballast with `residualValue` changed, with `data.scr` and the top-level `scr`
    identical to the seed's.
  - With altered responses, the assertions rejected:
    - a wrong status, in all 8 cases;
    - a missing required field, in the 6 operations whose body is validated (US-033 and US-034 assert only the
      status, by decision);
    - a missing body `status` in US-030;
    - a different ticker in US-028;
    - a different `scrContractCode`. US-033 and US-034 stopped at the ownership check, with no `PUT` or `DELETE`
      sent.
  - No RequestsLibrary keyword ran.

This shows the layers above the POM. It does not verify the real POM (replaced in the stub probe) or any behavior
of the real API.

### Post-merge revision

A static review after PR #42 led to three corrections, limited to this example:

- **Schema validator** (`src/flow/common/schema_validation_flow.resource`):
  - a field present with `null` now fails, required or not, because Swagger 2.0 has no `nullable`;
  - a JSON boolean now fails where the contract declares an integer or a number;
  - a required field must be present and not null;
  - string `maxLength` and nested objects are validated when a schema declares them.
- **Request payloads:** `POST /instruments`, `POST /ballasts` and `PUT /ballasts/{ballastCreditCode}` check the
  payload TEST provided against `LciReqPost`, `BallastReqPost` and `BallastReqPut` before anything is sent, and
  fail with "Request data error" otherwise (ADR-004). The request schemas are generated from the spec's
  definitions and encode only what the contract declares: required, type, enum and maxLength.
- **Session lifecycle:** the session is created once per suite and reused (`Session Exists`), and each TEST suite
  closes it in its `Suite Teardown`, a documented technical fixture (ADR-001).

The revision was verified offline on 2026-12-05, with the network blocked:
- the dry-run, the probe to the HTTP boundary and the earlier stub criteria were all met again;
- the eight creation payloads pass the request validation;
- a required field that is `null`, and `true` in an integer field, are rejected;
- a payload outside the request contract fails with "Request data error" and is never sent;
- with the real POM and only the `* On Session` keywords simulated, each suite creates its session once, reuses it
  before every request and closes it in the `Suite Teardown`.

### Second revision: recursive request validation

In the first revision, the request validation of `LciReqPost` reached only `lot` inside `Lci`. The other
definitions that `Lci` references were checked only as "an object" or "a list", without their content:
`paymentMethod`, `deposit`, `interestPaymentFlows`, `amortizationPaymentFlows`, `amortizationEvents`,
`postFixedNoConstantEvents` and `earlyRedemptionConditions`. The ballast schemas were already complete.

Now:
- the validator also accepts `items`, which validates each element of an array with its own schema;
- the request schemas are generated by walking every `$ref` reachable from `LciReqPost`, `BallastReqPost` and
  `BallastReqPut`, 15 definitions in all, and every reference is linked through `objects` or `items`;
- the generated schemas encode only what the contract declares: required, type, enum and maxLength.

The current datasets do not use these optional groups, so they were not changed.

Verified offline on 2026-12-07, with the network blocked:
- the dry-run, the probe to the HTTP boundary and every earlier stub criterion were met again, including the
  session lifecycle;
- every definition reachable from `LciReqPost` has a request schema, and every reference inside `Lci` is linked;
- an enum value outside `PaymentMethod.paymentMethodCode` fails with "Request data error" and is never sent;
- a string in the integer `interestMonthsQuantity` of an `interestPaymentFlows` element also fails with "Request
  data error" and is never sent;
- valid nested groups are accepted.

**Exception to "no assertion in POM".** The two checks in the POM `common/` session keyword (`Variable Should
Exist` and `Should Not Be Empty` on `HOST_URL`) are a technical configuration precondition. They check how the run
was configured, never the behavior of the API. Every functional assertion stays in FLOW (ADR-003).

## Coverage

First slice: 8 LCI operations, covering 7 of the 8 request shapes found across the six specifications (the
remaining shape, `PUT` with a body only, exists only in LCA and adds no new pattern). One suite per operation,
one success case each (`CT-001`).

| Suite | operationId | Operation | Shape | Documented success | Path |
|---|---|---|---|---|---|
| US-027 | InstrumentPost | `POST /instruments` | body | `201` | `test/lci/post_instrument` |
| US-028 | AnalyticalInstrumentGet | `GET /instruments/{tickerSymbol}` | path | `200` | `test/lci/get_instrument` |
| US-029 | OperationGet | `GET /instruments/{tickerSymbol}/operations` | path + query | `200` | `test/lci/get_instrument_operations` |
| US-030 | InstrumentLotPut | `PUT /instruments/{tickerSymbol}/{lotNumber}` | path only | `200` | `test/lci/put_instrument_lot` |
| US-031 | BallastPost | `POST /ballasts` | body | `201` | `test/lci/post_ballast` |
| US-032 | BallastsGet | `GET /ballasts` | query only | `200` | `test/lci/get_ballasts` |
| US-033 | InstrumentBallastPut | `PUT /ballasts/{ballastCreditCode}` | body + path | `204` | `test/lci/put_ballast` |
| US-034 | InstrumentBallastDelete | `DELETE /ballasts/{ballastCreditCode}/{otcIssuerAccountCode}` | path | `200` | `test/lci/delete_ballast` |

Journeys (ADR-009, composed in SCENARIO):

- US-028, US-029, US-030 register an LCI first (`POST Instrument - Create For Precondition`) and act on the
  `tickerSymbol` it returns. US-029 adds the `tradeDate` query TEST provides; it does not use `operationCode`,
  which the registration response does not require.
- US-032, US-033, US-034 register a ballast first (`POST Ballast - Create For Precondition`) and act on the
  `ballastCreditCode` it returns. Before the `PUT` and the `DELETE`, the journey reads the ballast back and
  requires the `scrContractCode` of the payload it registered (`GET Ballasts - Confirm Ownership`); if it does
  not match, nothing is changed or deleted. US-034 deletes with the `otcIssuerAccountCode` of that same payload.

**Out of scope, by decision of scope.** Negative cases (`400`, `401`, `404`, `422` and the others the contract
documents) are not part of this first slice. This is a scoping decision, not a limitation of the contract: they
can be modeled, and verified with simulated responses, where their conditions are specified well enough. The
other 42 operations of the six specifications are also outside this slice.

## Structure

```
src/
├── pom/                        # raw HTTP calls only, no assertions
│   ├── common/                     session (HOST_URL required, no default; reused per suite; no authentication assumed)
│   └── lci/<operation>/            one *_pom.resource per operation
├── flow/                       # one FLOW per operation: status, schema and functional assertions
│   ├── common/                     schema and request-payload validation (derived from petstore_api_v_2)
│   └── lci/<operation>/
├── scenario/                   # journeys: preconditions and data forwarding (ADR-009)
│   └── lci/<operation>/
└── resource/
    ├── config/{driven,schema}/     aggregators the tests import
    ├── data_driven/lci/            synthetic datasets with their documented contracts (ADR-004)
    └── schema/lci/                 response and request schemas taken from the spec definitions
test/
└── lci/<operation>/US-0NN.robot
```

## Running

`HOST_URL` has no default. There is no reachable implementation of this API for this example, so the useful
commands are the syntax check and the offline probes.

```bash
./run_tests.sh --dryrun                                  # syntax/import check only, no HTTP
./run_tests.sh --variable HOST_URL:<url>                 # only against an implementation you are allowed to use
```

On Windows: `./run_tests.ps1 -RobotArgs '--dryrun'`. Without `HOST_URL`, or with it empty, each case fails in the
session keyword with an explicit configuration message, before any connection is attempted.

## Data

All data is synthetic (`src/resource/data_driven/lci/lci_driven.resource`, whose comments document every
dataset: fields, types, formats, requiredness and purpose). No value represents a real person, company,
participant account, lot, contract or instrument. No credential is stored.

## Spec observations

Observations about the specification itself, found while reading it; they are not observations of any server.

- `PUT /ballasts/{ballastCreditCode}` documents `204` and also a response schema (`BallastRspPut`); a `204`
  carries no body. The suite asserts only the status.
- `DELETE /ballasts/{ballastCreditCode}/{otcIssuerAccountCode}` documents `200` described as "No Content", with a
  response schema (`InstrumentBallastDeleteRspDelete`). The suite asserts only the status.
- `BallastReqPut` has `scr` at the top level and again inside `data` (`DataBallastReq` requires `ballast` and
  `scr`). The spec does not say which prevails; the US-033 payload sends identical copies.
- `Ballast.creditTypeCode` lists the enum value `"0'"`, with an apostrophe; the datasets use `'1'`.
- `otcIssuerAccountCode` is a string of up to 10 characters in `Ballast`, a string of up to 8 in the `DELETE` path,
  and an integer in `BallastRspGet` and in the `GET /ballasts` query. `creditTypeCode` and `scrIndexCode` are
  strings in the request and integers in `BallastRspGet`.
- `Ballasts` (in `BallastRspGet`) requires `tickerSymbol`, `ipocCode` and `ipocMultiplesIndicator`, which are
  optional when the ballast is registered.
- `GET /ballasts` repeats the `summary` of `POST /ballasts` ("registro da condição de lastro").
- The descriptions contain spelling errors (for example "Claúsula", "CPNJ", "Bad Reques") and a misspelled field
  name in LCA (`creditRigthCode`); they were kept as published.
- The spec declares no `securityDefinitions`, although its operations document `401`. No authentication
  mechanism is assumed.

## Hypotheses

- The specification does not require `tickerSymbol` when a ballast is registered. The functional independence of
  a ballast from an LCI is not defined in the contract and remains a modeling hypothesis of this example: the
  ballast journeys register the ballast without an LCI.
