*** Comments ***
    ViaCEP datasets selected by the TEST layer (ADR-004: TEST selects and provides the data; FLOW only uses
    what it receives). Every variable is prefixed with its exact operation name to stay unique inside the
    shared config/driven/data_driven.resource aggregator namespace.

    Dataset contracts
    - get_cep_by_code_*: a CEP string (str). found = an existing CEP; not_found = 8 digits, well-formed but
      unassigned; invalid_format = not 8 digits (ViaCEP answers 400 with an HTML body).
    - search_address_*: dictionary with uf (str, 2-letter state code), city (str) and street (str).
      found = a combination with matches; no_results = a street with no matches (200 + empty array);
      invalid_format = city or street shorter than 3 characters (400, HTML body).
*** Variables ***
# get_cep_by_code (GET /ws/{cep}/json/)
${get_cep_by_code_found}              01001000
${get_cep_by_code_not_found}          99999999
${get_cep_by_code_invalid_format}     123

# search_address_by_query (GET /ws/{uf}/{cidade}/{logradouro}/json/)
&{search_address_found}               uf=SP    city=São Paulo    street=Paulista
&{search_address_no_results}          uf=SP    city=Sao Paulo    street=RuaQueNaoExisteXyzabc
&{search_address_invalid_format}      uf=SP    city=Sa    street=Paulista
