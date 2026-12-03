*** Settings ***
Resource    ../../../pom/store/delete_order/delete_order_pom.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Data (ADR-004): TEST selects every value. The order this operation deletes is created by its SCENARIO,
    which calls `POST Place Order - Create For Precondition` with the payload TEST provided, confirms that the
    record is still that order, and forwards the id here (ADR-009). This FLOW does not create the order and
    does not choose its data. The spec documents only 400 and 404 for DELETE /store/order/{orderId}; the 200
    case asserts the status the server returns (see KNOWN_ISSUES.md).
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
DELETE Delete Order - Status Code 200
    [Arguments]    ${order_id}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call DELETE Delete Order    ${order_id}
    Should Be Equal As Integers    ${response.status_code}    200

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

DELETE Delete Order - Status Code 400
    [Arguments]    ${order_id}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call DELETE Delete Order    ${order_id}
    Should Be Equal As Integers    ${response.status_code}    400

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

DELETE Delete Order - Status Code 404
    [Arguments]    ${order_id}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    Call DELETE Delete Order    ${order_id}
    Should Be Equal As Integers    ${response.status_code}    404

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Call DELETE Delete Order
    [Documentation]    Calls the DELETE Delete Order keyword from the POM.
    [Arguments]    ${order_id}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${response}=    DELETE Delete Order    ${order_id}

    RETURN    ${response}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Store - Delete Order - DELETE - By HTTP Status Code
    [Documentation]    This keyword executes the appropriate Delete Order test scenario based on the provided HTTP
    ...    status code. ${meuOrderId} is the id of the order to delete: for 200, the id returned by the
    ...    precondition the SCENARIO composed; for 404, the id of an order the SCENARIO placed and deleted; for
    ...    400, the id TEST provided.
    [Arguments]    ${meuOrderId}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    IF    '${meuHTTP}' == '200'
        DELETE Delete Order - Status Code 200    ${meuOrderId}
    ELSE IF    '${meuHTTP}' == '400'
        DELETE Delete Order - Status Code 400    ${meuOrderId}
    ELSE IF    '${meuHTTP}' == '404'
        DELETE Delete Order - Status Code 404    ${meuOrderId}
    ELSE
        Fail    HTTP status code '${meuHTTP}' is not supported for Delete Order test scenario.
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
