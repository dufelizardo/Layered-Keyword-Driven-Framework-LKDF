*** Settings ***
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Reusable schema validation keywords, derived from the petstore_api_v_2 example (no cross-example imports) and
    adapted here only. A schema is a dict with:
    - required: fields that must be present and not null;
    - types: the Python type of each field checked (an OpenAPI number is (int, float)); optional fields appear only
      here and are checked when present;
    - enums: allowed values of a field, when the contract declares them;
    - max_lengths (optional): maximum length of a string field, when the contract declares maxLength;
    - objects (optional): nested object fields validated with their own schema, when present;
    - items (optional): array fields whose every element is validated with its own schema, when present.
    The contract is Swagger 2.0, which has no "nullable": a field present with null fails, required or not. A JSON
    boolean is not accepted where the contract declares an integer or a number (in Python, bool is a subclass of
    int). Only rules the contract declares are encoded in the schemas: required, type, enum and maxLength.
    Patterns and formats (for example dates) are not checked.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
Validate Object Schema
    [Documentation]    Validates that ${data} is a JSON object satisfying ${schema} (see the rules in *** Comments ***), then
    ...    validates each nested object listed in schema['objects'] that is present, and each element of each array
    ...    listed in schema['items'] that is present.
    [Arguments]    ${data}    ${schema}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Should Be True    isinstance($data, dict)    msg=Not a JSON object: ${data}

    ${missing}=    Evaluate    ['missing required field: ' + f for f in $schema['required'] if f not in $data]
    ${nulls}=    Evaluate
    ...    ['field ' + f + ' is null' for f in sorted(set($schema['required']) | set($schema['types'])) if f in $data and $data[f] is None]
    ${types}=    Evaluate
    ...    ['field ' + f + ' expected type ' + getattr(t, '__name__', str(t)) + ' but got ' + type($data[f]).__name__ for f, t in $schema['types'].items() if f in $data and $data[f] is not None and (not isinstance($data[f], t) or (isinstance($data[f], bool) and bool not in (t if isinstance(t, tuple) else (t,))))]
    ${enums}=    Evaluate
    ...    ['field ' + f + ' value ' + repr($data[f]) + ' not in allowed values ' + repr(v) for f, v in $schema['enums'].items() if f in $data and $data[f] is not None and $data[f] not in v]
    ${lengths}=    Evaluate
    ...    ['field ' + f + ' longer than ' + str(n) + ' characters: ' + repr($data[f]) for f, n in $schema.get('max_lengths', {}).items() if f in $data and isinstance($data[f], str) and len($data[f]) > n]
    ${errors}=    Evaluate    $missing + $nulls + $types + $enums + $lengths

    Should Be Empty    ${errors}    msg=Schema validation failed: ${errors}

    ${objects}=    Evaluate    $schema.get('objects', {})
    FOR    ${field}    ${sub_schema}    IN    &{objects}
        IF    $field in $data
            Validate Object Schema    ${data}[${field}]    ${sub_schema}
        END
    END

    ${items}=    Evaluate    $schema.get('items', {})
    FOR    ${field}    ${item_schema}    IN    &{items}
        IF    $field in $data and isinstance($data[$field], list)
            ${elements}=    Set Variable    ${data}[${field}]
            FOR    ${element}    IN    @{elements}
                Validate Object Schema    ${element}    ${item_schema}
            END
        END
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Validate Request Payload
    [Documentation]    Checks the payload TEST provided against the request contract before anything is sent (ADR-004:
    ...    schema errors are detected before the request, with a useful message). Fails with "Request data error"
    ...    and the schema errors; the caller then sends nothing.
    [Arguments]    ${payload}    ${schema}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    ${status}    ${message}=    Run Keyword And Ignore Error    Validate Object Schema    ${payload}    ${schema}
    IF    $status == 'FAIL'
        Fail    Request data error: the payload does not match the request contract; nothing was sent. ${message}
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Validate Array Schema
    [Documentation]    Validates that ${data} is a JSON array and, when non-empty, that every item satisfies ${item_schema}.
    [Arguments]    ${data}    ${item_schema}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Should Be True    isinstance($data, list)    msg=Not a JSON array: ${data}

    FOR    ${item}    IN    @{data}
        Validate Object Schema    ${item}    ${item_schema}
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
