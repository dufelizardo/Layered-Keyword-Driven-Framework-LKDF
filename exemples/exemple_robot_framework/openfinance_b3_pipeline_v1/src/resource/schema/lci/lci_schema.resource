*** Comments ***
    B3 pipeline v1 - LCI response schemas, taken from the definitions of exemples/openFinance/pipelineb3v1lci.json,
    in the shape `Validate Object Schema` uses: 'required' lists the fields the definition marks as required;
    'types' gives the Python type of each field checked (optional fields appear only here, and are checked only
    when present); 'enums' is empty in the response schemas because no response field checked here declares one.
    An OpenAPI number is (int, float). Nested response objects are validated level by level, one schema per level.
    Request schemas (end of the file) are generated from the request definitions (LciReqPost, BallastReqPost,
    BallastReqPut and the objects they contain) and also carry 'max_lengths' and 'objects'. They encode only what
    the contract declares: required, type, enum (including the literal "0'" of Ballast.creditTypeCode) and
    maxLength. Ballast.otcIssuerAccountCode keeps the contract's maxLength 10; the 8-character limit of the
    DELETE path parameter is a rule of that operation, documented in the README, not of the payload.
    Response types that differ from the request types are kept as the contract declares them (for example
    Ballasts.otcIssuerAccountCode, creditTypeCode and scrIndexCode are integers in BallastRspGet).
*** Variables ***
# POST /instruments — LciRspPost {status, data*}; LciRsp {tickerSymbol*, operationCode}
${LCI_RSP_POST_SCHEMA}                ${{ {'required': ['data'], 'types': {'status': int, 'data': dict}, 'enums': {}} }}
${LCI_RSP_SCHEMA}                     ${{ {'required': ['tickerSymbol'], 'types': {'tickerSymbol': str, 'operationCode': str}, 'enums': {}} }}

# GET /instruments/{tickerSymbol} — LciStatusRspGet {data*, meta, links*}; DataLciStatusRsp {lci*}; LciStatus (required: tickerSymbol, lciStatusName, issuer)
${LCI_STATUS_RSP_GET_SCHEMA}          ${{ {'required': ['data', 'links'], 'types': {'data': dict, 'meta': dict, 'links': dict}, 'enums': {}} }}
${DATA_LCI_STATUS_RSP_SCHEMA}         ${{ {'required': ['lci'], 'types': {'lci': dict}, 'enums': {}} }}
${LCI_STATUS_SCHEMA}                  ${{ {'required': ['tickerSymbol', 'lciStatusName', 'issuer'], 'types': {'tickerSymbol': str, 'lciStatusName': str, 'issuer': dict}, 'enums': {}} }}

# Link {self*, first*, prev*, next*, last*}
${LINK_SCHEMA}                        ${{ {'required': ['self', 'first', 'prev', 'next', 'last'], 'types': {'self': str, 'first': str, 'prev': str, 'next': str, 'last': str}, 'enums': {}} }}

# GET /instruments/{tickerSymbol}/operations — OperationRspGet {data*, links*, meta}; DataOperationRsp {operations*}; Operation
${OPERATION_RSP_GET_SCHEMA}           ${{ {'required': ['data', 'links'], 'types': {'data': dict, 'meta': dict, 'links': dict}, 'enums': {}} }}
${DATA_OPERATION_RSP_SCHEMA}          ${{ {'required': ['operations'], 'types': {'operations': list}, 'enums': {}} }}
${OPERATION_SCHEMA}                   ${{ {'required': ['operationTypeCode', 'operationTypeName', 'otcPartyAccountCode', 'otcPartyShortName', 'selfNumber', 'otcCounterpartyAccountCode', 'otcCounterpartyShortName', 'operationQuantity', 'operationValue', 'unitPriceValue', 'settlementModalityTypeCode', 'tradeDate', 'settlementDate', 'operationStatusName', 'operationCode'], 'types': {'operationTypeCode': str, 'operationTypeName': str, 'otcPartyAccountCode': str, 'otcPartyShortName': str, 'selfNumber': int, 'linkNumber': int, 'otcCounterpartyAccountCode': str, 'otcCounterpartyShortName': str, 'operationQuantity': int, 'operationValue': (int, float), 'unitPriceValue': (int, float), 'settlementModalityTypeCode': str, 'tradeDate': str, 'settlementDate': str, 'operationStatusName': str, 'operationCode': str}, 'enums': {}} }}

# PUT /instruments/{tickerSymbol}/{lotNumber} — InstrumentsRspPut {status*, data*}; DataInstrumentsRspPut {operationCode}
${INSTRUMENTS_RSP_PUT_SCHEMA}         ${{ {'required': ['status', 'data'], 'types': {'status': int, 'data': dict}, 'enums': {}} }}
${DATA_INSTRUMENTS_RSP_PUT_SCHEMA}    ${{ {'required': [], 'types': {'operationCode': str}, 'enums': {}} }}

# POST /ballasts — BallastRspPost {data*}; DataBallastRsp {ballastCreditCode*}
${BALLAST_RSP_POST_SCHEMA}            ${{ {'required': ['data'], 'types': {'data': dict}, 'enums': {}} }}
${DATA_BALLAST_RSP_SCHEMA}            ${{ {'required': ['ballastCreditCode'], 'types': {'ballastCreditCode': str}, 'enums': {}} }}

# GET /ballasts — BallastRspGet {data*, links*, meta}; DataBallastsRsp {ballasts*}; Ballasts (every field required)
${BALLAST_RSP_GET_SCHEMA}             ${{ {'required': ['data', 'links'], 'types': {'data': dict, 'meta': dict, 'links': dict}, 'enums': {}} }}
${DATA_BALLASTS_RSP_SCHEMA}           ${{ {'required': ['ballasts'], 'types': {'ballasts': list}, 'enums': {}} }}
${BALLASTS_SCHEMA}                    ${{ {'required': ['ballastCreditCode', 'otcIssuerAccountCode', 'tickerSymbol', 'financialInstrumentTypeName', 'residualValue', 'residualValueReferenceDate', 'lotNumber', 'tickerSymbolQuantity', 'insertDateTime', 'creditTypeCode', 'updateDateTime', 'scrContractValue', 'scrOperationContractDate', 'maturityDate', 'personTypeAcronym', 'documentNumber', 'scrContractCode', 'operationModalityTypeCode', 'scrIndexCode', 'indexPercentage', 'interestAnnualPercentage', 'ipocCode', 'ipocMultiplesIndicator'], 'types': {'ballastCreditCode': str, 'otcIssuerAccountCode': int, 'tickerSymbol': str, 'financialInstrumentTypeName': str, 'residualValue': (int, float), 'residualValueReferenceDate': str, 'lotNumber': str, 'tickerSymbolQuantity': int, 'insertDateTime': str, 'creditTypeCode': int, 'updateDateTime': str, 'scrContractValue': (int, float), 'scrOperationContractDate': str, 'maturityDate': str, 'personTypeAcronym': str, 'documentNumber': str, 'scrContractCode': str, 'operationModalityTypeCode': str, 'scrIndexCode': int, 'indexPercentage': (int, float), 'interestAnnualPercentage': (int, float), 'ipocCode': str, 'ipocMultiplesIndicator': str}, 'enums': {}} }}

# ── Request schemas ──────────────────────────────────────────────────────────────────────────────────────────────
# Generated from the request definitions of the spec (required, type, enum, maxLength only), validated by
# `Validate Request Payload` before anything is sent. Nested objects are listed under objects, inner first.
# Lot
${LOT_REQ_SCHEMA}                     ${{ {'required': [], 'types': {'lotNumber': str}, 'enums': {}, 'max_lengths': {'lotNumber': 11}} }}
# Lci
${LCI_REQ_LCI_SCHEMA}                 ${{ {'required': ['otcIssuerAccountCode', 'issueDate', 'maturityDate', 'issueDeadlineQuantity', 'issueQuantity', 'issueFinancialValue', 'issueValue'], 'types': {'otcIssuerAccountCode': int, 'isinCode': str, 'issueDate': str, 'maturityDate': str, 'issueDeadlineQuantity': int, 'issueQuantity': int, 'issueFinancialValue': (int, float), 'unitValue': (int, float), 'issueValue': (int, float), 'referenceDate': str, 'regimeTypeCode': str, 'issuerRedemptionClauseCode': str, 'earlyRedemptionConditionCode': str, 'internalControlNumber': int, 'additionalText': str, 'issueTypeCode': str, 'paymentMethod': dict, 'interestPaymentFlows': list, 'amortizationPaymentFlows': list, 'deposit': dict, 'lot': dict, 'amortizationEvents': list, 'postFixedNoConstantEvents': list, 'earlyRedemptionConditions': list}, 'enums': {'regimeTypeCode': ['1', '2'], 'issuerRedemptionClauseCode': ['S', 'N', 'M'], 'earlyRedemptionConditionCode': ['S', 'N', 'M'], 'issueTypeCode': ['E', 'C']}, 'max_lengths': {'isinCode': 12, 'regimeTypeCode': 1, 'issuerRedemptionClauseCode': 1, 'earlyRedemptionConditionCode': 1, 'additionalText': 200, 'issueTypeCode': 1}, 'objects': {'lot': $LOT_REQ_SCHEMA}} }}
# LciReq
${LCI_REQ_SCHEMA}                     ${{ {'required': ['lci'], 'types': {'lci': dict}, 'enums': {}, 'max_lengths': {}, 'objects': {'lci': $LCI_REQ_LCI_SCHEMA}} }}
# LciReqPost
${LCI_REQ_POST_SCHEMA}                ${{ {'required': [], 'types': {'data': dict}, 'enums': {}, 'max_lengths': {}, 'objects': {'data': $LCI_REQ_SCHEMA}} }}
# Ballast
${BALLAST_REQ_BALLAST_SCHEMA}         ${{ {'required': ['otcIssuerAccountCode', 'residualValue', 'residualValueReferenceDate', 'lotNumber', 'tickerSymbolQuantity', 'creditTypeCode'], 'types': {'otcIssuerAccountCode': str, 'residualValue': (int, float), 'residualValueReferenceDate': str, 'lotNumber': str, 'tickerSymbol': str, 'tickerSymbolQuantity': int, 'creditTypeCode': str}, 'enums': {'creditTypeCode': ["0'", '1', '2', '3', '4', '5', '6', '7', '8', '9']}, 'max_lengths': {'otcIssuerAccountCode': 10, 'lotNumber': 11, 'tickerSymbol': 14, 'creditTypeCode': 1}} }}
# Scr
${BALLAST_REQ_SCR_SCHEMA}             ${{ {'required': ['scrContractValue', 'scrOperationContractDate', 'maturityDate', 'personTypeAcronym', 'documentNumber', 'scrContractCode', 'operationModalityTypeCode', 'scrIndexCode', 'indexPercentage', 'interestAnnualPercentage'], 'types': {'scrContractValue': (int, float), 'scrOperationContractDate': str, 'maturityDate': str, 'personTypeAcronym': str, 'documentNumber': str, 'scrContractCode': str, 'operationModalityTypeCode': str, 'scrIndexCode': str, 'indexPercentage': (int, float), 'interestAnnualPercentage': (int, float), 'ipocCode': str, 'ipocMultiplesIndicator': str}, 'enums': {'personTypeAcronym': ['PF', 'PJ'], 'operationModalityTypeCode': ['0201', '0202', '0203', '0204', '0205', '0206', '0207', '0208', '0209', '0210', '0211', '0212', '0214', '0215', '0216', '0213', '0217', '0218', '0250', '0290', '0299', '0301', '0302', '0303', '0398', '0399', '0401', '0402', '0403', '0404', '0405', '0406', '0440', '0450', '0490', '0499', '0501', '0502', '0503', '0504', '0590', '0599', '0601', '0690', '0701', '0702', '0790', '0799', '0801', '0802', '0803', '0804', '0890', '0901', '0902', '0903', '0990', '1001', '1101', '1190', '1201', '1202', '1203', '1205', '1206', '1290', '1301', '1302', '1303', '1304', '1350', '1390', '1399', '1401', '1402', '1403', '1501', '1502', '1503', '1504', '1505', '1511', '1512', '1513', '1590', '1599', '1801', '1802', '1803', '1899', '1901', '2001', '2002'], 'scrIndexCode': ['11', '21', '22', '23', '29', '31', '32', '39', '41', '42', '43', '49', '91', '99'], 'ipocMultiplesIndicator': ['S', 'N']}, 'max_lengths': {'personTypeAcronym': 2, 'documentNumber': 14, 'scrContractCode': 40, 'operationModalityTypeCode': 4, 'scrIndexCode': 2, 'ipocCode': 100, 'ipocMultiplesIndicator': 1}} }}
# DataBallastReq
${DATA_BALLAST_REQ_SCHEMA}            ${{ {'required': ['ballast', 'scr'], 'types': {'ballast': dict, 'scr': dict}, 'enums': {}, 'max_lengths': {}, 'objects': {'ballast': $BALLAST_REQ_BALLAST_SCHEMA, 'scr': $BALLAST_REQ_SCR_SCHEMA}} }}
# BallastReqPost
${BALLAST_REQ_POST_SCHEMA}            ${{ {'required': [], 'types': {'data': dict}, 'enums': {}, 'max_lengths': {}, 'objects': {'data': $DATA_BALLAST_REQ_SCHEMA}} }}
# BallastReqPut
${BALLAST_REQ_PUT_SCHEMA}             ${{ {'required': [], 'types': {'scr': dict, 'data': dict}, 'enums': {}, 'max_lengths': {}, 'objects': {'scr': $BALLAST_REQ_SCR_SCHEMA, 'data': $DATA_BALLAST_REQ_SCHEMA}} }}
