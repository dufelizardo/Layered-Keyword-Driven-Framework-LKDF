*** Settings ***
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Comments ***
    Shared validation keywords for this example, based on the other examples' flow/common (no cross-example
    imports — every example is self-contained). Here they validate dataset contracts (ADR-004) at the start of
    every FLOW keyword that consumes a dataset, so a malformed dataset fails early with a useful message.
    These schemas declare no nullable fields, so a field that is present with the value None fails its type
    check (unlike the API examples' copy, which skips None values in responses).
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Keywords ***
Validate Object Schema
    [Documentation]    Validates that ${data} is a dictionary satisfying ${schema}: every key listed in
    ...    schema['required'] is present, every key present in schema['types'] has the expected Python type,
    ...    and every key present in schema['enums'] has a value inside its allowed list.
    [Arguments]    ${data}    ${schema}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Should Be True    isinstance($data, dict)    msg=Value is not a dictionary: ${data}

    ${errors}=    Evaluate
    ...    [m for m in (['missing required field: ' + f for f in $schema['required'] if f not in $data] + ['field ' + f + ' expected type ' + t.__name__ + ' but got ' + type($data.get(f)).__name__ for f, t in $schema['types'].items() if f in $data and not isinstance($data[f], t)] + ['field ' + f + ' value ' + repr($data[f]) + ' not in allowed values ' + repr(v) for f, v in $schema['enums'].items() if f in $data and $data[f] not in v])]

    Should Be Empty    ${errors}    msg=Schema validation failed: ${errors}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════

Validate Mapping Schema
    [Documentation]    Validates that ${data} is a non-empty dictionary whose keys all have type
    ...    schema['key_type'] and whose values all have type schema['value_type'] (no None allowed).
    [Arguments]    ${data}    ${schema}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Should Be True    isinstance($data, dict) and len($data) > 0    msg=Value is not a non-empty dictionary: ${data}

    ${errors}=    Evaluate
    ...    ['key ' + repr(k) + ' expected type ' + $schema['key_type'].__name__ for k in $data if not isinstance(k, $schema['key_type'])] + ['value of ' + repr(k) + ' expected type ' + $schema['value_type'].__name__ + ' but got ' + type(v).__name__ for k, v in $data.items() if not isinstance(v, $schema['value_type'])]

    Should Be Empty    ${errors}    msg=Schema validation failed: ${errors}
    # ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
