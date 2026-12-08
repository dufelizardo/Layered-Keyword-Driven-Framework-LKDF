*** Comments ***
    B3 pipeline v1 - LCI datasets selected by the TEST layer (ADR-004: TEST selects and provides every value,
    including the payloads that seed preconditions; FLOW only uses what it receives; SCENARIO forwards it).
    Contract source: examples/openFinance/pipelineb3v1lci.json (Swagger 2.0, LCI v1.2.1-rc23). Every variable
    is prefixed with lci_ to stay unique in the config/driven/data_driven.resource aggregator namespace.

    All values are synthetic. No value represents a real person, company, participant account, lot, contract
    or instrument. They were written for this example, within the types, formats, lengths and enums the
    contract declares, and are not taken from any record.
    - documentNumber 11222333000181 is a CNPJ whose check digits are valid; it is the number commonly used to
      illustrate the CNPJ format. Valid check digits do not make it a real company's number here, and nothing in
      this example treats it as one.
    - otcIssuerAccountCode is 12345600: an integer in Lci (int32) and an 8-character string in Ballast. Ballast
      accepts up to 10 characters, but the DELETE path parameter accepts up to 8, so 8 is used.
    - lotNumber values have 11 characters (maxLength 11 in Lot, Ballast and the PUT path).

    Dataset contract — LCI registration (LciReqPost): {"data": {"lci": Lci}}. data.lci carries the fields the
    contract requires: otcIssuerAccountCode (integer, int32), issueDate and maturityDate (string, date,
    YYYY-MM-DD), issueDeadlineQuantity (integer, days), issueQuantity (integer), issueFinancialValue (number,
    up to 2 decimals) and issueValue (number, up to 8 decimals). It also carries lot.lotNumber (string, up to
    11 characters, optional in the contract). Optional groups (payment method, flows, deposit, events) are
    omitted.
    - lci_instrument_new_201: the LCI US-027 registers.
    - lci_instrument_seed_200, lci_operations_seed_200, lci_lot_seed_200: the LCI each journey registers as its
      precondition (US-028, US-029, US-030). Each is a deep copy of lci_instrument_new_201 and is referenced by
      exactly one test case.
    - lci_operations_query_200: the query of GET /instruments/{tickerSymbol}/operations (US-029): tradeDate
      (string, date). The contract does not relate this date to the registration; no case asserts that it does.
    - lci_lot_number_200: the lotNumber linked by PUT /instruments/{tickerSymbol}/{lotNumber} (US-030).

    Dataset contract — ballast registration (BallastReqPost): {"data": {"ballast": Ballast, "scr": Scr}}.
    data.ballast carries every field the contract requires: otcIssuerAccountCode (string, 8 characters here),
    residualValue (number, 2 decimals), residualValueReferenceDate (string, date), lotNumber (string, 11),
    tickerSymbolQuantity (integer), creditTypeCode (string, enum; '1' is used). tickerSymbol is optional and is
    omitted (modeling hypothesis: see the README). data.scr carries every field the contract requires:
    scrContractValue (number), scrOperationContractDate and maturityDate (string, date), personTypeAcronym
    (PF|PJ; PJ), documentNumber (string, up to 14), scrContractCode (string, up to 40), operationModalityTypeCode
    (enum; '0201'), scrIndexCode (enum; '11'), indexPercentage and interestAnnualPercentage (number). ipocCode
    and ipocMultiplesIndicator are optional and omitted.
    - scrContractCode is "LKDF-SCR-" plus 12 random hex characters, generated when a suite imports this
      resource: a business identifier of the contract, synthetic and different for each dataset. The journeys
      that update or delete a ballast read it back by ballastCreditCode and require this scrContractCode
      (`GET Ballasts - Confirm Ownership`). A random collision remains possible; the value is reused by a retry
      within the same suite run.
    - lci_ballast_new_201: the ballast US-031 registers.
    - lci_ballast_seed_200, lci_ballast_seed_204, lci_ballast_seed_delete_200: the ballast each journey registers
      as its precondition (US-032, US-033, US-034), each with its own scrContractCode and referenced by exactly
      one test case. US-034 deletes with the otcIssuerAccountCode of lci_ballast_seed_delete_200 itself, so
      registration and deletion use the same account.

    Dataset contract — ballast update (BallastReqPut, US-033): the contract defines {"scr": Scr, "data":
    DataBallastReq} with nothing required at the top level, and DataBallastReq requires ballast and scr. The
    payload sends data.ballast (the seed's ballast with residualValue changed), data.scr (the seed's scr,
    unchanged, so scrContractCode still identifies the ballast) and a top-level scr identical to data.scr. The
    contract does not say which scr prevails; sending identical copies makes the result independent of that.
*** Variables ***
# LCI registration (POST /instruments) — the complete LciReqPost
${lci_instrument_new_201}          ${{ {'data': {'lci': {'otcIssuerAccountCode': 12345600, 'issueDate': '2026-12-07', 'maturityDate': '2027-12-07', 'issueDeadlineQuantity': 365, 'issueQuantity': 100, 'issueFinancialValue': 100000.00, 'issueValue': 1000.00, 'lot': {'lotNumber': 'LKDF0000001'}}}} }}
# Preconditions: one LCI per journey (US-028, US-029, US-030)
${lci_instrument_seed_200}         ${{ copy.deepcopy($lci_instrument_new_201) }}
${lci_operations_seed_200}         ${{ copy.deepcopy($lci_instrument_new_201) }}
${lci_lot_seed_200}                ${{ copy.deepcopy($lci_instrument_new_201) }}
# GET /instruments/{tickerSymbol}/operations — the query (US-029)
${lci_operations_query_200}        ${{ {'tradeDate': '2026-12-07'} }}
# PUT /instruments/{tickerSymbol}/{lotNumber} — the lot to link (US-030)
${lci_lot_number_200}              LKDF0000002

# Ballast registration (POST /ballasts) — the complete BallastReqPost, one per case, each with its own scrContractCode
${lci_ballast_new_201}             ${{ {'data': {'ballast': {'otcIssuerAccountCode': '12345600', 'residualValue': 50000.00, 'residualValueReferenceDate': '2026-11-30', 'lotNumber': 'LKDF0000003', 'tickerSymbolQuantity': 1, 'creditTypeCode': '1'}, 'scr': {'scrContractValue': 80000.00, 'scrOperationContractDate': '2026-01-15', 'maturityDate': '2030-01-15', 'personTypeAcronym': 'PJ', 'documentNumber': '11222333000181', 'scrContractCode': 'LKDF-SCR-' + uuid.uuid4().hex[:12], 'operationModalityTypeCode': '0201', 'scrIndexCode': '11', 'indexPercentage': 100.0, 'interestAnnualPercentage': 12.5}}} }}
${lci_ballast_seed_200}            ${{ {'data': {'ballast': copy.deepcopy($lci_ballast_new_201['data']['ballast']), 'scr': dict(copy.deepcopy($lci_ballast_new_201['data']['scr']), scrContractCode='LKDF-SCR-' + uuid.uuid4().hex[:12])}} }}
${lci_ballast_seed_204}            ${{ {'data': {'ballast': copy.deepcopy($lci_ballast_new_201['data']['ballast']), 'scr': dict(copy.deepcopy($lci_ballast_new_201['data']['scr']), scrContractCode='LKDF-SCR-' + uuid.uuid4().hex[:12])}} }}
${lci_ballast_seed_delete_200}     ${{ {'data': {'ballast': copy.deepcopy($lci_ballast_new_201['data']['ballast']), 'scr': dict(copy.deepcopy($lci_ballast_new_201['data']['scr']), scrContractCode='LKDF-SCR-' + uuid.uuid4().hex[:12])}} }}
# Ballast update (PUT /ballasts/{ballastCreditCode}, US-033) — derived from lci_ballast_seed_204: residualValue changed, scr unchanged, top-level scr identical to data.scr
${lci_ballast_update_204}          ${{ {'data': {'ballast': dict(copy.deepcopy($lci_ballast_seed_204['data']['ballast']), residualValue=45000.00), 'scr': copy.deepcopy($lci_ballast_seed_204['data']['scr'])}, 'scr': copy.deepcopy($lci_ballast_seed_204['data']['scr'])} }}
