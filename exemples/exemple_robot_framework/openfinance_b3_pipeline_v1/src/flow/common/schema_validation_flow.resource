*** Settings ***
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Reusable response-schema validation keywords, copied from the petstore_api_v_2 example (no cross-example
    imports). One change: a type in schema['types'] may be a tuple of types (for example (int, float) for an
    OpenAPI number), and the failure message names it either way.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
Validate Object Schema
    [Documentation]    Validates that ${data} is a JSON object satisfying ${schema}: every key listed in schema['required'] is
    ...    present, every key present in schema['types'] has the expected Python type, and every key present in
    ...    schema['enums'] has a value inside its allowed list. Optional fields appear only in 'types'.
    [Arguments]    ${data}    ${schema}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Should Be True    isinstance($data, dict)    msg=Response body is not a JSON object: ${data}

    ${errors}=    Evaluate
    ...    [m for m in (['missing required field: ' + f for f in $schema['required'] if f not in $data] + ['field ' + f + ' expected type ' + getattr(t, '__name__', str(t)) + ' but got ' + type($data.get(f)).__name__ for f, t in $schema['types'].items() if f in $data and $data.get(f) is not None and not isinstance($data[f], t)] + ['field ' + f + ' value ' + repr($data[f]) + ' not in allowed values ' + repr(v) for f, v in $schema['enums'].items() if f in $data and $data[f] not in v])]

    Should Be Empty    ${errors}    msg=Schema validation failed: ${errors}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Validate Array Schema
    [Documentation]    Validates that ${data} is a JSON array and, when non-empty, that every item satisfies ${item_schema}.
    [Arguments]    ${data}    ${item_schema}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Should Be True    isinstance($data, list)    msg=Response body is not a JSON array: ${data}

    FOR    ${item}    IN    @{data}
        Validate Object Schema    ${item}    ${item_schema}
    END
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
