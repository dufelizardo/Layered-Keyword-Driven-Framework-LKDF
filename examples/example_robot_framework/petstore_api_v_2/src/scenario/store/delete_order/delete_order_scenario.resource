*** Settings ***
Resource    ../../../flow/store/place_order/place_order_flow.resource
Resource    ../../../flow/store/get_order_by_id/get_order_by_id_flow.resource
Resource    ../../../flow/store/delete_order/delete_order_flow.resource
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    ADR-009: the journeys below compose distinct operations here. Before any DELETE of an order it placed,
    a journey confirms that the record is still that order (`GET Get Order By Id - Confirm Ownership`).
    The operation's FLOW receives the id; it does not place the order. The removed-order journey repeats
    a DELETE on an id it already deleted; no check can make that safe on a shared server, so the case
    that uses it runs only when the run declares an isolated environment.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
STORE - DELETE ORDER - DELETE
    [Documentation]    Test scenario for deleting an order (DELETE /store/order/{orderId}) on the Swagger
    ...    Petstore v2 API. Used with the id TEST provides (400).
    [Arguments]    ${meuOrderId}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Store - Delete Order - DELETE - By HTTP Status Code    ${meuOrderId}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

STORE - DELETE ORDER - DELETE - EXISTING ORDER
    [Documentation]    Existing-order journey: places the order TEST provided, confirms that the record is still that
    ...    order, then deletes it (DELETE /store/order/{orderId}) with the expected status TEST provided.
    [Arguments]    ${meuSeedOrder}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${order_id}=    POST Place Order - Create For Precondition    ${meuSeedOrder}
    GET Get Order By Id - Confirm Ownership    ${order_id}    ${meuSeedOrder}
    Store - Delete Order - DELETE - By HTTP Status Code    ${order_id}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

STORE - DELETE ORDER - DELETE - REMOVED ORDER
    [Documentation]    Removed-order journey: places the order TEST provided, confirms that the record is still that
    ...    order, deletes it, then deletes it again with the expected status TEST provided. Only for an
    ...    isolated environment: on a shared server another client's order can receive the deleted id before
    ...    the second DELETE.
    [Arguments]    ${meuSeedOrder}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${order_id}=    POST Place Order - Create For Precondition    ${meuSeedOrder}
    GET Get Order By Id - Confirm Ownership    ${order_id}    ${meuSeedOrder}
    DELETE Delete Order - Status Code 200    ${order_id}
    Store - Delete Order - DELETE - By HTTP Status Code    ${order_id}    ${meuHTTP}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
