*** Comments ***
    B3 pipeline v1 - LCI response schemas, taken from the definitions of exemples/openFinance/pipelineb3v1lci.json,
    in the shape `Validate Object Schema` uses: 'required' lists the fields the definition marks as required;
    'types' gives the Python type of each field checked (optional fields appear only here, and are checked only
    when present); 'enums' is empty because no response field checked here declares one. An OpenAPI number is
    (int, float). Nested objects are validated level by level, one schema per level.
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
