# AdoPet landing page — LKDF Robot Framework UI Example

The LKDF four-layer pattern (functional execution order TEST → SCENARIO → FLOW → POM; implementation order POM → FLOW → SCENARIO → TEST) applied to a **UI** story, using Robot Framework with the [Browser library](https://robotframework-browser.org/) (Playwright-based). It targets the public AdoPet demo front-end:

- Host: `https://adopet-frontend-cypress.vercel.app/`
- No published spec. Every text, link, and destination asserted here was confirmed against the live page on 2026-11-29: `Ver pets disponíveis para adoção` → `/home`, `Cadastrar` → `/cadastro`, `Fazer login` → `/login`.

## Why this example matters

It is the repository's UI counterpart to the API examples. The four responsibilities stay the same; only the content changes:

| Layer | Here | Decision |
|---|---|---|
| TEST | `test/landing_page/access_landing_page/US-001.robot`: declares each case and selects its dataset | ADR-003, ADR-004 |
| SCENARIO | Multi-step journeys (Given/When/Then) composed of FLOW keywords, forwarding the datasets | ADR-003 |
| FLOW | Every functional assertion (texts, links, destination path), using only the data it receives; it calls POM keywords only | ADR-003, ADR-004, README §4.1 (3) |
| POM | Page interaction and observed state only (visibility, texts, links, current path), with no assertions | ADR-003, ADR-005 |
| LOCATORS | `access_landing_page_locators.resource`, inside the POM folder and imported only by the POM resource | ADR-008 |

**Composition mechanism (ADR-001):** the suite's `Suite Setup`/`Suite Teardown` call `Open Adopet Browser`/`Close Adopet Browser` from `src/pom/common/adopet_common.resource`. This provisions the browser, the Robot equivalent of a runner fixture. It does not bypass the journey: every test case still runs TEST → SCENARIO → FLOW → POM. Each journey starts by navigating to the landing page, so cases don't depend on where the previous case left the browser.

**Dataset contracts (ADR-004):** documented in `src/resource/data_driven/landing_page/landing_page_driven.resource` and validated against `src/resource/schema/landing_page/landing_page_schema.resource` by every FLOW keyword that consumes a dataset, before using it (`Validate Object Schema` for records, `Validate Mapping Schema` for the label → path mapping).

## Coverage

| Story | Suite | Cases |
|---|---|---|
| Access the landing page | US-001 (`test/landing_page/access_landing_page`) | CT-001 welcome content and links · CT-002 → `/home` · CT-003 → `/login` · CT-004 → `/cadastro` |

## Structure

```
src/
├── pom/
│   ├── common/adopet_common.resource                  # browser session + base URL
│   └── landing_page/access_landing_page/
│       ├── access_landing_page_pom.resource           # page interaction + observed state, no assertions
│       └── access_landing_page_locators.resource      # LOCATORS (ADR-008), consumed only by the POM above
├── flow/
│   ├── common/schema_validation_flow.resource         # dataset-contract validation
│   └── landing_page/access_landing_page/              # functional assertions
├── scenario/landing_page/access_landing_page/         # journeys composed of FLOW keywords
└── resource/
    ├── config/{driven,schema}/                        # single aggregators (Robot flat namespace)
    ├── data_driven/landing_page/                      # datasets TEST selects, with their contracts
    └── schema/landing_page/                           # dataset contracts
test/landing_page/access_landing_page/US-001.robot
```

## Running

Requires `robotframework-browser` with its browsers initialized (`rfbrowser init`).

```bash
./run_tests.sh                             # headless by default; or run_tests.ps1 on Windows
./run_tests.sh --variable HEADLESS:False   # watch the browser
./run_tests.sh --dryrun                    # syntax/import check only
```

Reports go to `./results/`.

## Status

All 4 test cases pass against the live page (last verified 2026-11-30, headless Chromium). The page is a third-party demo, so its texts or routes may change.
