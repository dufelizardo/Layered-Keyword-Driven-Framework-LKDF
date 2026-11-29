# ADR-006 — Verificação automatizada das regras arquiteturais

- **Status:** Accepted
- **Data:** 2026-11-24
- **Decisores:** Mantenedor do LKDF
- **Relacionado:** ADR-001, ADR-002, ADR-003

## Contexto

A documentação descreve regras estritas entre camadas e menciona ferramentas de verificação arquitetural e bloqueio de mudanças na CI. Uma regra arquitetural só é efetiva se estiver representada em configuração válida, executada automaticamente e integrada aos critérios de aprovação.

## Decisão proposta

1. As regras arquiteturais devem ser descritas de forma independente da ferramenta usada para verificá-las.
2. A verificação pode ser manual, automatizada ou combinada, conforme linguagem, estrutura e maturidade do projeto.
3. A automação é recomendada quando oferece benefício proporcional, mas não é requisito para que a arquitetura LKDF exista ou seja aplicada.
4. Quando houver verificação automatizada, documentar ferramenta, versão, configuração, regras cobertas, comando e integração efetiva com CI.
5. Não afirmar que a arquitetura é “enforced”, que verificações são executadas ou que PRs são bloqueados sem evidência de configuração e execução reais.

## Alternativas consideradas

- Revisão manual apenas — insuficiente para garantir consistência contínua.
- Verificação automatizada em CI — recomendada quando viável e proporcional, mas não obrigatória.
- Ferramenta sem integração à CI — útil localmente, mas não garante aplicação no fluxo colaborativo.

## Consequências

A adoção exige manutenção de regras e pipeline. Falsos positivos e exceções devem ser tratados explicitamente, sem desabilitar contratos amplos para contornar falhas.

## Critérios de conformidade

- Quando houver automação, o arquivo de configuração existe e é válido para a versão utilizada.
- Quando integrada à CI, o workflow executa a verificação e o comportamento diante de violações é reproduzível.
- A documentação distingue revisão manual, verificação local e execução automatizada em CI.
