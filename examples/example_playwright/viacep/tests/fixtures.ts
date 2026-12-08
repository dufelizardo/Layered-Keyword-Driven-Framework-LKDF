import { test as base, APIRequestContext } from '@playwright/test';
import { getViaCepSession } from '../src/pom/common/viacepSession';

// Composition mechanism (ADR-001), documented in this example's README: this runner fixture creates and
// disposes the ViaCEP session (provided by POM's common module) around every test - the idiomatic
// Playwright equivalent of calling "Get ViaCEP Session" at the start of each POM keyword in the Robot
// Framework version. It provisions a technical resource only; it does not bypass the functional journey,
// which still runs TEST -> SCENARIO -> FLOW -> POM.
type ViaCepFixtures = {
    viacepSession: APIRequestContext;
};

export const test = base.extend<ViaCepFixtures>({
    viacepSession: async ({}, use) => {
        const session = await getViaCepSession();
        await use(session);
        await session.dispose();
    },
});

export { expect } from '@playwright/test';
