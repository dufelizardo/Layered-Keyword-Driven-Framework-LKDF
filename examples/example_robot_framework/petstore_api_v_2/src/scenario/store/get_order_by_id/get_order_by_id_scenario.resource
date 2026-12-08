*** Settings ***
Resource    ../../../flow/store/place_order/place_order_flow.resource
Resource    ../../../flow/store/delete_order/delete_order_flow.resource
Resource    ../../../flow/store/get_order_by_id/get_order_by_id_flow.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    ADR-009: the journeys below compose distinct operations here. The "existing order" journey places the
    order TEST provided and reads it. The "removed order" journey places it, confirms that the record is
    still that order (`GET Get Order By Id - Confirm Ownership`), deletes it (delete_order FLOW, asserting
    200) and reads its id. The operation's FLOW receives the id; it does not place or delete the order.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
STORE - GET ORDER BY ID - GET
    [Documentation]    Test scenario for fetching an order by id (GET /store/order/{orderId}) on the Swagger
    ...    Petstore v2 API. Used with the id TEST provides (400).
    [Arguments]    ${meuOrderId}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Store - Get Order By Id - GET - By HTTP Status Code    ${meuOrderId}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

STORE - GET ORDER BY ID - GET - EXISTING ORDER
    [Documentation]    Existing-order journey: places the order TEST provided, then fetches it by id
    ...    (GET /store/order/{orderId}) with the expected status TEST provided.
    [Arguments]    ${meuSeedOrder}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${order_id}=    POST Place Order - Create For Precondition    ${meuSeedOrder}
    Store - Get Order By Id - GET - By HTTP Status Code    ${order_id}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

STORE - GET ORDER BY ID - GET - REMOVED ORDER
    [Documentation]    Removed-order journey: places the order TEST provided, confirms that the record is still that
    ...    order, deletes it, then fetches it by id with the expected status TEST provided.
    [Arguments]    ${meuSeedOrder}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${order_id}=    POST Place Order - Create For Precondition    ${meuSeedOrder}
    GET Get Order By Id - Confirm Ownership    ${order_id}    ${meuSeedOrder}
    DELETE Delete Order - Status Code 200    ${order_id}
    Store - Get Order By Id - GET - By HTTP Status Code    ${order_id}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
