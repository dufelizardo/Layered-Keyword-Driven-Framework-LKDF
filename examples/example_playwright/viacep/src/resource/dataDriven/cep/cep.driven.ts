// ViaCEP datasets selected by the TEST layer (ADR-004: TEST selects and provides the data; FLOW only
// uses what it receives - it has no default values of its own).
//
// Dataset contracts
// - GET_CEP_BY_CODE_*: a CEP string. FOUND = an existing CEP; NOT_FOUND = 8 digits, well-formed but
//   unassigned (200 + {"erro": "true"}); INVALID_FORMAT = not 8 digits (400, HTML body).
// - SEARCH_ADDRESS_*: AddressQuery. FOUND = a combination with matches; NO_RESULTS = a street with no
//   matches (200 + empty array); INVALID_FORMAT = city or street shorter than 3 characters (400, HTML body).

export interface AddressQuery {
    uf: string; // 2-letter state code
    city: string;
    street: string;
}

export const GET_CEP_BY_CODE_FOUND = '01001000';
export const GET_CEP_BY_CODE_NOT_FOUND = '99999999';
export const GET_CEP_BY_CODE_INVALID_FORMAT = '123';

export const SEARCH_ADDRESS_FOUND: AddressQuery = {
    uf: 'SP',
    city: 'São Paulo',
    street: 'Paulista',
};

export const SEARCH_ADDRESS_NO_RESULTS: AddressQuery = {
    uf: 'SP',
    city: 'Sao Paulo',
    street: 'RuaQueNaoExisteXyzabc',
};

export const SEARCH_ADDRESS_INVALID_FORMAT: AddressQuery = {
    uf: 'SP',
    city: 'Sa',
    street: 'Paulista',
};
