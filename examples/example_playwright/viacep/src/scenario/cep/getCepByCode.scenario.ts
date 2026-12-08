import type { APIRequestContext, APIResponse } from '@playwright/test';
import { getCepByCodeByScenario, GetCepByCodeScenario } from '../../flow/cep/getCepByCode.flow';

/**
 * Test scenario for looking up an address by CEP (GET /ws/{cep}/json/) on the ViaCEP API.
 * SCENARIO layer: composes the (one-step) journey and forwards the data TEST selected. No business
 * decision, no POM call, no assertion; `session` is passed through unchanged (README 4.1, prohibition 3).
 */
export async function cepGetByCode(
    session: APIRequestContext,
    scenario: GetCepByCodeScenario,
    cep: string,
): Promise<APIResponse> {
    return getCepByCodeByScenario(session, scenario, cep);
}
