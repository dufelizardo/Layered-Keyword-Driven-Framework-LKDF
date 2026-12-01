# LKDF — Architecture Decision Records (ADRs)

Este diretório registra decisões arquiteturais e orientações para implementação do **Layered Keyword-Driven Framework (LKDF)**.

Os ADRs documentam decisões, contexto, alternativas, consequências e critérios de validação. **Accepted** significa que a decisão foi aprovada para orientar a implementação; não significa que ela já esteja implementada. **Implemented** só deve ser usado após verificação do código, das configurações e dos pipelines relevantes.

## Convenções

- **Proposed**: decisão proposta, ainda sujeita à validação.
- **Accepted**: decisão aprovada para orientar a implementação.
- **Implemented**: implementação verificada no repositório.
- **Superseded**: substituída por outro ADR.
- **Rejected**: avaliada e não adotada.

Cada ADR deve conter contexto, decisão, consequências e critérios de conformidade.

## Índice

| ADR | Decisão | Situação |
| --- | --- | --- |
| [ADR-001](adr/ADR-001-layer-boundaries.md) | Responsabilidades e limites das quatro camadas | Accepted |
| [ADR-002](adr/ADR-002-dependency-direction-and-abstractions.md) | Direção das dependências e uso de abstrações | Accepted |
| [ADR-003](adr/ADR-003-assertion-ownership.md) | Responsabilidade pelas asserções | Accepted |
| [ADR-004](adr/ADR-004-test-data-and-parameterization.md) | Dados de teste e parametrização | Accepted |
| [ADR-005](adr/ADR-005-technical-adapters-and-pom-scope.md) | Escopo do POM e adaptadores técnicos | Accepted |
| [ADR-006](adr/ADR-006-architecture-enforcement.md) | Verificação automatizada das regras arquiteturais | Accepted |
| [ADR-007](adr/ADR-007-claims-and-measurement.md) | Evidências para alegações de escalabilidade e confiabilidade | Accepted |
| [ADR-008](adr/ADR-008-locators-as-pom-substructure.md) | LOCATORS como estrutura subordinada ao POM | Accepted |
| [ADR-009](adr/ADR-009-cross-operation-composition-in-scenario.md) | Dependência entre FLOWs de operações distintas | Accepted |

## Observação sobre o estado atual

Os ADRs foram revisados e aprovados como decisões para orientar a implementação. A aprovação não certifica que todos os pontos já estejam implementados. Antes de marcar qualquer decisão como **Implemented**, confronte-a com o código, dependências, fixtures, configuração do runner e workflows de CI. Onde a implementação ainda não foi verificada, este diretório não presume sua existência.
