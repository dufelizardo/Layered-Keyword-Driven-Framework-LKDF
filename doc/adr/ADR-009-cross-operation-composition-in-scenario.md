# ADR-009 — Dependência entre FLOWs de operações distintas

- **Status:** Proposed
- **Data:** 2026-11-30
- **Decisores:** Mantenedor do LKDF
- **Relacionado:** ADR-001, ADR-003, ADR-004

## Contexto

Pelo ADR-001, TEST seleciona e fornece os dados, SCENARIO compõe a jornada, FLOW executa e valida o comportamento funcional e POM realiza as interações técnicas.

Os ADRs aceitos não dizem se o FLOW de uma operação pode depender do FLOW de outra operação. O caso aparece quando um teste precisa de uma precondição criada por outra operação, por exemplo ler por id um recurso que precisa ser criado antes. Hoje, oito FLOWs do `petstore_api_v_2` chamam o FLOW da operação de criação:

- `get_pet_by_id`, `delete_pet` e `update_pet_with_form` chamam `add_pet`;
- `get_order_by_id` e `delete_order` chamam `place_order`;
- `get_user_by_name`, `update_user` e `delete_user` chamam `create_user`.

Os templates em `agent/templates/api/` fazem essa composição no SCENARIO. A orientação do repositório é, portanto, inconsistente.

## Decisão proposta

Esta decisão trata da composição de operações distintas.

Um FLOW não deve depender diretamente do FLOW de outra operação distinta. Quando uma jornada precisa compor operações distintas, a composição fica no SCENARIO: ele chama o FLOW de cada operação e encaminha os dados necessários de uma etapa para a seguinte, como o identificador devolvido pela criação.

As responsabilidades das camadas não mudam:

- **TEST** fornece os dados, inclusive os da precondição (ADR-004).
- **SCENARIO** compõe a jornada.
- **FLOW** de cada operação executa e valida o comportamento funcional dessa operação, inclusive o sucesso da precondição que ela produz (ADR-003).
- **POM** realiza as interações técnicas.

## Exceções

- FLOWs comuns, que não pertencem a uma operação específica (por exemplo, a validação de schema em `flow/common/`), podem ser reutilizados por qualquer FLOW.

## Alternativas consideradas

1. **Manter o FLOW chamando o FLOW de outra operação** (implementação atual do `petstore_api_v_2`). Rejeitada: a jornada fica escondida no FLOW, e uma mudança na operação de criação passa a afetar o FLOW de outra operação.
2. **Compor no SCENARIO.** Alternativa proposta, por manter a composição na camada que o ADR-001 já define para isso.

## Consequências

- Os oito FLOWs listados no Contexto não seguem esta decisão. A migração deles não faz parte deste ADR: será proposta e revisada separadamente. Até lá, a documentação deve registrá-los como implementação existente.
- O FLOW da operação de criação pode precisar de um keyword ou função que devolva o identificador criado para o SCENARIO.
- A documentação que descreve a composição de precondições deve ser alinhada a esta decisão.

## Critérios de conformidade

- Nenhum FLOW importa ou chama diretamente o FLOW de outra operação distinta.
- FLOWs comuns, que não pertencem a uma operação específica, continuam podendo ser reutilizados por qualquer FLOW.
- Quando uma jornada compõe operações distintas, essa composição aparece como etapas do SCENARIO.
