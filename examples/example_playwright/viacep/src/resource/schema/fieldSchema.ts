/**
 * Shape of a response schema used by the FLOW-layer validators (src/flow/common/schemaValidation.flow.ts).
 * Lives with the schema definitions, not in FLOW, so resource files never import from a layer.
 */
export interface FieldSchema {
    required: string[];
    types: Record<string, 'string' | 'number' | 'boolean' | 'object'>;
}
