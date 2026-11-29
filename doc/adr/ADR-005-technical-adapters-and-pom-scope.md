# ADR-005 — Escopo do POM e adaptadores técnicos

- **Status:** Accepted
- **Data:** 2026-11-24
- **Decisores:** Mantenedor do LKDF
- **Relacionado:** ADR-001, ADR-002

## Contexto

A documentação usa POM (Page Object Model) como nome da camada técnica, mas atribui a ela interações de UI, API, gRPC e banco de dados. POM é um padrão normalmente associado à encapsulação de páginas/elementos de interface. Aplicá-lo como nome genérico para qualquer integração técnica pode gerar confusão conceitual.

## Decisão

Manter **POM** como nome arquitetural atual da quarta camada do LKDF. Reconhecer que Page Object Model é um termo historicamente associado à UI, mas não impor a renomeação da camada para Adapters/Technical Adapters. Em implementações não-UI, a camada POM pode encapsular clientes e operações técnicas específicas do protocolo. Em implementações de UI, LOCATORS é uma estrutura subordinada ao POM: POM consome os localizadores, enquanto FLOW, SCENARIO e TEST não os acessam diretamente. LOCATORS não constitui uma quinta camada e não é exigido em implementações não-UI. Os limites e critérios dessa estrutura estão formalizados no [ADR-008](ADR-008-locators-as-pom-substructure.md).

Exemplos de especializações possíveis:
- UI: Page Objects / Component Objects.
- API: API Clients ou API Adapters.
- Banco de dados: Repositories/Gateways de acesso técnico, quando necessários ao teste.
- Mensageria e outros protocolos: adapters específicos do protocolo.

A nomenclatura concreta de pacotes deve refletir a implementação existente e evitar renomeações amplas sem benefício. A nomenclatura atual deve permanecer consistente com o LKDF. Uma eventual evolução terminológica exige decisão arquitetural explícita e análise de impacto; esta decisão não autoriza renomeação automática de diretórios, módulos ou código.

## Alternativas consideradas

1. Manter POM como nome atual da quarta camada e esclarecer seu escopo ampliado — decisão adotada para preservar a arquitetura e a implementação existentes.
2. Renomear imediatamente todos os módulos — rejeitada por exigir uma evolução explícita e análise de impacto.
3. Introduzir uma camada adicional de Adapters — rejeitada por criar uma quinta camada, incompatível com o modelo atual de quatro camadas.

## Consequências

Diagramas, exemplos e glossário devem explicar que POM é o nome atual da quarta camada, que LOCATORS pode existir como estrutura subordinada ao POM em implementações de UI, e que as especializações técnicas podem variar: Page/Component Objects para UI, API Clients para APIs, e abstrações técnicas apropriadas para banco de dados ou outros protocolos. Não criar uma quinta camada nem renomear código automaticamente.

## Critérios de conformidade

- POM permanece como nome da quarta camada no modelo de quatro camadas.
- Implementações de UI podem usar Page Objects/Component Objects.
- Implementações de API, banco e outros protocolos podem usar nomes técnicos específicos internamente, sem criar outra camada arquitetural.
- A documentação não exige renomeação de módulos ou diretórios.


## Glossário

- **POM (Page Object Model):** nome mantido para a quarta camada arquitetural do LKDF, responsável por encapsular a interação técnica com o SUT.
- **LOCATORS:** estrutura subordinada ao POM que organiza localizadores de elementos de UI. Não é uma camada arquitetural independente.
- **Page Object / Component Object:** especializações de organização de páginas ou componentes de interface dentro do escopo do POM.
- **API Client / API Adapter:** abstração técnica utilizada pelo POM para interações com APIs.
- **Repository / Gateway:** abstração técnica que pode ser utilizada pelo POM para acesso a banco de dados.

Para a decisão específica de LOCATORS, seus limites de acesso e sua aplicabilidade, consultar o ADR-008.
