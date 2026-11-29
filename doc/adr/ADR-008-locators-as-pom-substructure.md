# ADR-008 — LOCATORS como estrutura subordinada ao POM

- **Status:** Accepted
- **Data:** 2026-11-29
- **Decisores:** Mantenedor do LKDF
- **Relacionado:** ADR-001, ADR-002, ADR-005

## Contexto

Implementações de automação de interface precisam organizar os localizadores (locators/selectors) usados para identificar elementos da UI. Quando esses arquivos ficam fora do escopo do POM, ou são consumidos diretamente por FLOW, SCENARIO ou TEST, a responsabilidade pela interação técnica deixa de estar claramente encapsulada.

O LKDF mantém quatro camadas arquiteturais. A organização de localizadores deve esclarecer o escopo técnico do POM sem introduzir uma camada adicional.

## Decisão

LOCATORS é uma estrutura subordinada ao POM, utilizada principalmente em implementações de automação de UI. Não constitui uma quinta camada arquitetural.

A relação é:

```text
TEST
  ↓
SCENARIO
  ↓
FLOW
  ↓
POM
  └── LOCATORS
```

Responsabilidades e limites:

1. LOCATORS organiza as referências usadas para localizar elementos da interface, como seletores CSS, XPath, IDs, roles ou mecanismos equivalentes do adaptador.
2. POM é responsável por consumir LOCATORS e encapsular a interação técnica com a interface.
3. TEST, SCENARIO e FLOW não devem importar, consultar ou acessar LOCATORS diretamente.
4. A organização física dos arquivos de LOCATORS deve permanecer dentro do escopo estrutural do POM, respeitando as convenções e capacidades da ferramenta utilizada.
5. LOCATORS é aplicável quando a implementação exige localização de elementos de UI. Não é requisito para implementações de API, banco de dados, mensageria ou outros protocolos que não utilizem esse mecanismo.
6. A decisão não exige uma estrutura de diretórios universal nem um formato único de arquivo; esses detalhes podem variar conforme o adaptador, desde que os limites de responsabilidade sejam preservados.

## Alternativas consideradas

1. **Manter LOCATORS fora do POM:** rejeitada porque enfraquece o encapsulamento da interação de UI e pode permitir acesso por camadas superiores.
2. **Criar LOCATORS como quinta camada:** rejeitada porque contraria o modelo arquitetural de quatro camadas.
3. **Tratar LOCATORS como estrutura subordinada ao POM:** adotada por preservar o modelo atual e tornar explícita a responsabilidade técnica.

## Consequências

- Documentação, templates e exemplos de UI devem refletir LOCATORS dentro do escopo do POM.
- POM permanece responsável pela interação técnica e pelo consumo dos localizadores.
- FLOW, SCENARIO e TEST permanecem independentes da organização concreta dos localizadores.
- Exemplos existentes que mantenham LOCATORS fora do POM devem ser avaliados e corrigidos conforme esta decisão.
- A ausência de LOCATORS em exemplos não-UI é válida e não representa não conformidade.

## Critérios de conformidade

- LOCATORS não aparece como quinta camada nos diagramas do LKDF.
- Em implementações de UI, LOCATORS está organizado dentro do escopo do POM.
- Apenas componentes do POM consomem diretamente LOCATORS.
- Nenhum requisito de LOCATORS é imposto a implementações que não dependem de localização de elementos de UI.
- A documentação e os exemplos não contradizem esses limites.
