*** Comments ***
    Swagger Petstore v2 - User data-driven dictionaries.
    Every variable is prefixed with its exact operation name to stay unique inside the shared
    config/driven/data_driven.resource aggregator namespace.

    Dataset contract — User payload (Swagger Petstore v2 `User` schema): id (int64), username, firstName,
    lastName, email, password, phone (strings), userStatus (int32). id and userStatus are sent as the JSON
    integers 0 and 1, as the schema declares; the server assigns the real id. The password is a placeholder.

    Precondition datasets (*_seed_user, *_removed_user_404): TEST passes the payload to the operation's
    SCENARIO, which confirms that the username is not in use, sends the payload to
    `POST Create User - Create For Precondition` (create_user FLOW) and forwards the username to the
    operation's FLOW (ADR-009). The payload is never sent by the operation's FLOW.

    Dataset contract — identification, uniqueness and the ownership marker:
    - username identifies the record: `lkdf_` plus 12 random hex digits (48 bits). It is chosen by the
      client, so it does not prove who created the record; another client may use the same name.
    - lastName carries the marker, independent of the username: `lkdf-owner-` plus 12 random hex digits.
      Before a PUT or DELETE, the journey reads the user and requires the same username and lastName
      (`GET Get User By Name - Confirm Ownership`). This marker-based check does not prove that the record
      is exclusive, is not atomic with the write, and a random collision remains possible.
    - Each of these datasets is referenced by exactly one test case and generates its values when a suite
      imports this resource, not per execution of a case: a retry in the same suite run reuses them.
    - That the server keeps a random lastName has not been observed yet. If it does not, the ownership
      check fails and nothing is written.
    - Update datasets (*_update_200, *_removed_update_404) are derived from the dataset of the same case:
      the same username and marker, with firstName changed, so the path and the body name the same user.
    - The one-case rule is verified by review, counting the references in test/. Nothing in the framework
      enforces it.
*** Variables ***
# login_user (GET /user/login) — 400: no documented rule; business rule: blank credentials are invalid
${login_user_invalid_username_400}            ${EMPTY}
${login_user_invalid_password_400}            ${EMPTY}

# get_user_by_name (GET /user/{username}) — 400: business rule (username with invalid characters), 404=User not found
${get_user_by_name_invalid_username_400}      invalid username with spaces!
${get_user_by_name_seed_user}                 ${{ {'id': 0, 'username': 'lkdf_' + uuid.uuid4().hex[:12], 'firstName': 'John', 'lastName': 'lkdf-owner-' + uuid.uuid4().hex[:12], 'email': 'john.doe@example.com', 'password': 'Password123', 'phone': '+55 11 90000-0000', 'userStatus': 1} }}
${get_user_by_name_removed_user_404}          ${{ {'id': 0, 'username': 'lkdf_' + uuid.uuid4().hex[:12], 'firstName': 'John', 'lastName': 'lkdf-owner-' + uuid.uuid4().hex[:12], 'email': 'john.doe@example.com', 'password': 'Password123', 'phone': '+55 11 90000-0000', 'userStatus': 1} }}

# update_user (PUT /user/{username}) — same business rule above, applied to the path identifier
${update_user_invalid_username_400}           invalid username with spaces!
${update_user_invalid_payload_400}            ${{ {'id': 0, 'username': 'invalid username with spaces!', 'firstName': 'John', 'lastName': 'Doe', 'email': 'john.doe@example.com', 'password': 'Password123', 'phone': '+55 11 90000-0000', 'userStatus': 1} }}
${update_user_seed_user}                      ${{ {'id': 0, 'username': 'lkdf_' + uuid.uuid4().hex[:12], 'firstName': 'John', 'lastName': 'lkdf-owner-' + uuid.uuid4().hex[:12], 'email': 'john.doe@example.com', 'password': 'Password123', 'phone': '+55 11 90000-0000', 'userStatus': 1} }}
${update_user_update_200}                     ${{ dict($update_user_seed_user, firstName='Jane') }}
${update_user_removed_user_404}               ${{ {'id': 0, 'username': 'lkdf_' + uuid.uuid4().hex[:12], 'firstName': 'John', 'lastName': 'lkdf-owner-' + uuid.uuid4().hex[:12], 'email': 'john.doe@example.com', 'password': 'Password123', 'phone': '+55 11 90000-0000', 'userStatus': 1} }}
${update_user_removed_update_404}             ${{ dict($update_user_removed_user_404, firstName='Jane') }}

# delete_user (DELETE /user/{username}) — same as above
${delete_user_invalid_username_400}           invalid username with spaces!
${delete_user_seed_user}                      ${{ {'id': 0, 'username': 'lkdf_' + uuid.uuid4().hex[:12], 'firstName': 'John', 'lastName': 'lkdf-owner-' + uuid.uuid4().hex[:12], 'email': 'john.doe@example.com', 'password': 'Password123', 'phone': '+55 11 90000-0000', 'userStatus': 1} }}
${delete_user_removed_user_404}               ${{ {'id': 0, 'username': 'lkdf_' + uuid.uuid4().hex[:12], 'firstName': 'John', 'lastName': 'lkdf-owner-' + uuid.uuid4().hex[:12], 'email': 'john.doe@example.com', 'password': 'Password123', 'phone': '+55 11 90000-0000', 'userStatus': 1} }}
