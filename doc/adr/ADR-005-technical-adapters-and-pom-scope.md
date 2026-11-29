# ADR-005 — Escopo do POM e adaptadores técnicos

- **Status:** Accepted
- **Data:** 2026-11-24
- **Decisores:** Mantenedor do LKDF
- **Relacionado:** ADR-001, ADR-002

## Contexto

A documentação usa POM (Page Object Model) como nome da camada técnica, mas atribui a ela interações de UI, API, gRPC e banco de dados. POM é um padrão normalmente associado à encapsulação de páginas/elementos de interface. Aplicá-lo como nome genérico para qualquer integração técnica pode gerar confusão conceitual.

## Decisão proposta

Manter **POM** como nome arquitetural atual da quarta camada do LKDF. Reconhecer que Page Object Model é um termo historicamente associado à UI, mas não impor a renomeação da camada para Adapters/Technical Adapters. Em implementações não-UI, a camada POM pode encapsular clientes e operações técnicas específicas do protocolo.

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

Diagramas, exemplos e glossário devem explicar que POM é o nome atual da quarta camada e que suas especializações podem variar: Page/Component Objects para UI, API Clients para APIs, e abstrações técnicas apropriadas para banco de dados ou outros protocolos. Não criar uma quinta camada nem renomear código automaticamente.

## Critérios de conformidade

- POM permanece como nome da quarta camada no modelo de quatro camadas.
- Implementações de UI podem usar Page Objects/Component Objects.
- Implementações de API, banco e outros protocolos podem usar nomes técnicos específicos internamente, sem criar outra camada arquitetural.
- A documentação não exige renomeação de módulos ou diretórios.
