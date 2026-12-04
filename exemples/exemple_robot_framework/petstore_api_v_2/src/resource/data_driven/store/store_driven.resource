*** Comments ***
    Swagger Petstore v2 - Store data-driven dictionaries.
    Every variable is prefixed with its exact operation name to stay unique inside the shared
    config/driven/data_driven.resource aggregator namespace.

    Dataset contract — Order payload (Swagger Petstore v2 `Order` schema): id (int64), petId (int64),
    quantity (int32), shipDate (date-time), status (placed|approved|delivered), complete (bool). Every dataset
    below is a complete Order with the six fields in this order; id, petId and quantity are integers, as the
    schema declares. The place_order FLOW sends the payload it receives and does not build or default any
    field. These payloads are only sent to place an order (POST /store/order): id is 0 there and the server
    assigns the real id.

    Creation datasets (place_order_new_order_200, place_order_invalid_data_400): the payload of the operation
    under test itself, passed by US-011. place_order_new_order_200 is a valid order. place_order_invalid_data_400
    carries a status outside the enum and a negative quantity; that a negative quantity is invalid is this
    suite's own rule, since the spec documents no minimum. Neither carries an ownership marker: no case
    reads, changes or deletes the orders they place, which are left on the server.

    Precondition datasets (*_seed_order, *_removed_order_404): TEST passes the payload to the operation's
    SCENARIO, which sends it to `POST Place Order - Create For Precondition` (place_order FLOW: asserts 200,
    the Order schema and a positive integer id, returns the id) and forwards that id to the operation's FLOW
    (ADR-009). The payload is never sent by the operation's FLOW.

    Dataset contract — ownership marker: `Order` has no tags, so each precondition dataset carries its marker
    in petId: a random positive integer of at most 48 bits (the pet it names does not need to exist).
    - Each of these datasets is referenced by exactly one test case and generates its own random marker
      when a suite imports this resource.
    - Different datasets are intended to have different markers, but a random collision remains possible.
    - The value is generated per suite import, not per execution of a case: a retry of the same case in
      the same suite run reuses it.
    - Before deleting an order it placed, the journey reads it back and requires the same id and petId
      (`GET Get Order By Id - Confirm Ownership`). The check does not prove that the id is exclusive and is
      not atomic with the deletion.
    - That the server keeps a petId of this size has not been observed yet. If it does not, the ownership
      check fails and nothing is deleted.
    - The one-case rule is verified by review, counting the references in test/: no dataset with a marker
      may be referenced by zero cases or by more than one. Nothing in the framework enforces it.
*** Variables ***
# place_order (POST /store/order) — 200: a valid order (the payload of the operation under test)
&{place_order_new_order_200}            id=${0}    petId=${0}    quantity=${1}    shipDate=2026-09-06T00:00:00.000Z    status=placed    complete=${FALSE}
# place_order — 400=Invalid Order (status outside enum + business rule: negative quantity is invalid)
&{place_order_invalid_data_400}         id=${0}    petId=${0}    quantity=${-1}    shipDate=2026-09-06T00:00:00.000Z    status=invalid_status_value    complete=${FALSE}

# get_order_by_id (GET /store/order/{orderId}) — 200: the order to place before the lookup (precondition data)
${get_order_by_id_seed_order}           ${{ {'id': 0, 'petId': uuid.uuid4().int >> 80 or 1, 'quantity': 1, 'shipDate': '2026-09-06T00:00:00.000Z', 'status': 'placed', 'complete': False} }}
# get_order_by_id — 400=Invalid ID supplied
${get_order_by_id_invalid_id_400}       not-a-numeric-id
# get_order_by_id — 404=Order not found: the order the case places and deletes before the lookup
${get_order_by_id_removed_order_404}    ${{ {'id': 0, 'petId': uuid.uuid4().int >> 80 or 1, 'quantity': 1, 'shipDate': '2026-09-06T00:00:00.000Z', 'status': 'placed', 'complete': False} }}

# delete_order (DELETE /store/order/{orderId}) — 200: the order to place before deleting it (precondition data)
${delete_order_seed_order}              ${{ {'id': 0, 'petId': uuid.uuid4().int >> 80 or 1, 'quantity': 1, 'shipDate': '2026-09-06T00:00:00.000Z', 'status': 'placed', 'complete': False} }}
# delete_order — 400=Invalid ID supplied
${delete_order_invalid_id_400}          not-a-numeric-id
# delete_order — 404=Order not found: the order the case places and deletes before deleting it again
${delete_order_removed_order_404}       ${{ {'id': 0, 'petId': uuid.uuid4().int >> 80 or 1, 'quantity': 1, 'shipDate': '2026-09-06T00:00:00.000Z', 'status': 'placed', 'complete': False} }}
