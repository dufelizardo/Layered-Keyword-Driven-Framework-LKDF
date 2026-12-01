import type { APIRequestContext, APIResponse } from '@playwright/test';
import { searchAddressByScenario, SearchAddressScenario } from '../../flow/cep/searchAddressByQuery.flow';

/**
 * Test scenario for searching addresses by UF/city/street
 * (GET /ws/{uf}/{cidade}/{logradouro}/json/) on the ViaCEP API.
 * SCENARIO layer: composes the (one-step) journey and forwards the data TEST selected. No business
 * decision, no POM call, no assertion; `session` is passed through unchanged (README 4.1, prohibition 3).
 */
export async function cepSearchAddress(
    session: APIRequestContext,
    scenario: SearchAddressScenario,
    uf: string,
    city: string,
    street: string,
): Promise<APIResponse> {
    return searchAddressByScenario(session, scenario, uf, city, street);
}
