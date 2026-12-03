# Layered Keyword-Driven Framework (LKDF)

[![Architecture Style: Layered](https://img.shields.io/badge/Architecture-Layered-blue.svg)](doc/adr/ADR-002-dependency-direction-and-abstractions.md)
[![Domain](https://img.shields.io/badge/Domain-Test%20Automation%20Architecture-purple.svg)]()
[![Framework](https://img.shields.io/badge/Framework-LKDF-black.svg)]()
[![Tests](https://img.shields.io/badge/Test%20Model-Data%20Driven%20%2F%20Keyword%20Driven-blueviolet.svg)]()
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

---

## Repository Activity

[![Visitors](https://visitor-badge.laobi.icu/badge?page_id=LKDF.framework)]()
[![GitHub stars](https://img.shields.io/github/stars/dufelizardo/Layered-Keyword-Driven-Framework-LKDF?style=social)](https://github.com/dufelizardo/Layered-Keyword-Driven-Framework-LKDF)
[![GitHub forks](https://img.shields.io/github/forks/dufelizardo/Layered-Keyword-Driven-Framework-LKDF?style=social)](https://github.com/dufelizardo/Layered-Keyword-Driven-Framework-LKDF)
[![GitHub watchers](https://img.shields.io/github/watchers/dufelizardo/Layered-Keyword-Driven-Framework-LKDF?style=social)](https://github.com/dufelizardo/Layered-Keyword-Driven-Framework-LKDF)

O **LKDF (Layered Keyword-Driven Framework)** é uma arquitetura de referência para automação de testes, projetada para enfrentar os problemas de manutenção e o crescimento descontrolado de código comuns em suítes de teste de grande porte.

O LKDF combina padrões consolidados de teste (*Page Object Model*, *Keyword-Driven* e *Data-Driven*) com princípios de separação de responsabilidades da arquitetura em camadas. Ele organiza cada verificação automatizada em quatro camadas com responsabilidades distintas e direção de dependência descendente entre as camadas. A arquitetura foi projetada para reduzir o acoplamento, limitar o impacto das mudanças e tornar a manutenção mais previsível. Por si só, ela não garante ausência de *flakiness* nem uma curva específica de custo de manutenção (ver [ADR-007](doc/adr/ADR-007-claims-and-measurement.md)).

O LKDF é uma arquitetura em camadas com dependência descendente. Ele se inspira na separação de responsabilidades da Clean Architecture, mas não declara conformidade plena com a *Dependency Rule* da Clean Architecture nem com a Inversão de Dependência (ver [ADR-002](doc/adr/ADR-002-dependency-direction-and-abstractions.md)).

---

## 1.0 Visão Geral da Arquitetura

Diferente das abordagens em que dados, regras de negócio e seletores técnicos de tela convivem no mesmo arquivo, o LKDF organiza o sistema de testes em quatro camadas: `TEST`, `SCENARIO`, `FLOW` e `POM`.

Três conceitos relacionados, porém distintos, regem a relação entre as camadas ([ADR-001](doc/adr/ADR-001-layer-boundaries.md)):

* **Ordem funcional de execução:** `TEST → SCENARIO → FLOW → POM`. É o fluxo de controle de um teste em tempo de execução.
* **Ordem de implementação:** `POM → FLOW → SCENARIO → TEST`. Cada camada é construída sobre a camada abaixo.
* **Dependências de código (imports):** uma camada pode depender da camada imediatamente inferior e, quando previsto pela arquitetura, de módulos comuns da própria camada ou de recursos de apoio dentro das responsabilidades que lhe foram atribuídas (§2.0). Ela não pode pular camadas nem depender de uma camada superior. O `FLOW` de uma operação não pode depender do `FLOW` de outra operação distinta ([ADR-009](doc/adr/ADR-009-cross-operation-composition-in-scenario.md)). A ordem de chamadas em runtime não define, sozinha, as regras de import; os imports reais precisam ser verificados no código.

Nenhuma camada pode realizar *bypass* (pular) de uma camada intermediária. Mecanismos de composição e infraestrutura, como *fixtures* do runner ou injeção de dependência, podem provisionar recursos técnicos (por exemplo, uma sessão de navegador ou HTTP), desde que sejam documentados e não contornem as responsabilidades funcionais das camadas.

O diagrama abaixo representa a **ordem funcional de execução**:

```mermaid
graph TD
    Runner_Engine[Test Runner Engine]

    subgraph Test_Runner_Container [Camadas do LKDF]

        subgraph L1 [TEST LAYER]
            D_Ingestion["Declaração do Teste & Seleção de Dados<br>(Datasets, Parâmetros & Configuração)"]
        end

        subgraph L2 [SCENARIO LAYER]
            S_Grammar["Composição da Jornada<br>(Sequência Declarativa de Keywords)"]
        end

        subgraph L3 [FLOW LAYER]
            B_Logic["Orquestração Funcional<br>(Decisões de Negócio & Asserções Funcionais)"]
        end

        subgraph L4 [POM LAYER]
            UI_Adapter["Page Objects<br>(Elementos & Locators de UI)"]
            API_Adapter["API Clients<br>(Payloads & Protocolos HTTP)"]
        end
    end

    SUT[(Sistema Sob Teste<br>não é uma camada do LKDF)]

    %% Ordem funcional de execução (top-down)
    Runner_Engine -->|Inicia o Teste| D_Ingestion
    D_Ingestion -->|Repassa os Dados Selecionados| S_Grammar
    S_Grammar -->|Invoca Keywords| B_Logic
    B_Logic -->|Delega Ações Técnicas| UI_Adapter
    B_Logic -->|Delega Ações Técnicas| API_Adapter
    UI_Adapter --> SUT
    API_Adapter --> SUT

    style D_Ingestion fill:#228b22,stroke:#006400,color:#fff
    style S_Grammar fill:#b8860b,stroke:#8b6508,color:#fff
    style B_Logic fill:#cd5c5c,stroke:#8b2500,color:#fff
    style UI_Adapter fill:#4682b4,stroke:#27408b,color:#fff
    style API_Adapter fill:#4682b4,stroke:#27408b,color:#fff
```

As **dependências de código** formam um grafo separado. Nele, cada seta significa *depende de (importa)*. Não é uma ordem de execução: por exemplo, `FLOW → resources de schema` significa que o FLOW importa definições de schema, e não que um schema é executado depois do FLOW. O diagrama apresenta as relações de dependência permitidas pela arquitetura LKDF. Ele inclui a dependência direta de FLOW para recursos e módulos concretos de POM, conforme documentado no item 4 do ADR-002. Uma dependência que não estava em conformidade com essas regras, e que a implementação teve até a migração de user, é registrada separadamente na §1.0.1:

```mermaid
graph TD
    TEST[TEST] -->|importa| SCENARIO[SCENARIO]
    TEST -.->|importa dados de teste| DATA[Resources de dados]
    SCENARIO -->|importa| FLOW[FLOW]
    FLOW -->|importa| POM[POM]
    FLOW -->|importa| FLOW_COMMON["FLOW comum<br>(ex.: validação de schema; exceção do ADR-009)"]
    FLOW -.->|importa schemas| SCHEMAS[Resources de schema]
    POM -->|importa| POM_COMMON["POM common<br>(sessões)"]
    POM -->|importa| LOCATORS["LOCATORS<br>(apenas UI, subordinado ao POM — ADR-008)"]
    FIXTURE["Fixture do runner<br>(mecanismo de composição documentado:<br>provisiona a sessão para o teste)"] -.->|importa| POM_COMMON
```

### 1.0.1 Dependência não conforme histórica (removida; verificação contra o servidor pendente)

O diagrama abaixo **não** representa uma dependência permitida. Ele registra o que existiu no código de um exemplo até a migração de user, para que não seja confundido com a arquitetura:

```mermaid
graph LR
    FLOW_A["FLOW de uma operação<br>(ex.: get_user_by_name)"] -.->|importa, não permitido pelo ADR-009| FLOW_B["FLOW de outra operação<br>(ex.: create_user)"]
    linkStyle 0 stroke:#b22222,stroke-width:2px,stroke-dasharray: 5 5
```

Até a migração de user, três `FLOW`s do `petstore_api_v_2` (as operações de user que precisam de um usuário existente) importavam o `FLOW` da operação que cria sua precondição. O ADR-009 (Accepted) não permite isso: quando uma jornada precisa de operações distintas, o `SCENARIO` as compõe. As operações de pet, store e user foram migradas; a migração de user foi verificada offline, mas ainda não contra o servidor (ver [`doc/05_patterns.md`](doc/05_patterns.md), "Seed-data pattern"). Esta subseção deverá ser removida após a migração da implementação e a verificação de sua conformidade com o ADR-009.

### 1.1 O Modelo Mental das Camadas

* **`TEST` = Variação:** Declara o caso de teste, seleciona ou fornece seus dados (*Data-Driven*) e inicia a execução por meio do `SCENARIO`. Adicionar uma variação de dados pode não exigir alteração de código, mas ainda tem custo: criação, revisão, validação e manutenção dos dados ([ADR-004](doc/adr/ADR-004-test-data-and-parameterization.md)).
* **`SCENARIO` = Estrutura:** Compõe a jornada funcional como uma sequência declarativa de keywords. Recebe os dados selecionados e os encaminha ao `FLOW`. Quando uma jornada precisa de operações distintas (por exemplo, criar um recurso e depois lê-lo pelo id devolvido na criação), o `SCENARIO` as compõe e encaminha os dados de que cada etapa precisa ([ADR-009](doc/adr/ADR-009-cross-operation-composition-in-scenario.md)). Não contém valores de negócio fixos (*hardcoded*), não toma decisões de negócio e não implementa asserções próprias.
* **`FLOW` = Lógica:** O núcleo funcional. Prepara e orquestra as operações com os dados recebidos, toma as decisões de negócio exigidas pelo caso e é dono das asserções funcionais, que ele mesmo executa.
* **`POM` = Execução Técnica:** Encapsula a interação técnica com o sistema sob teste (SUT), seja por UI, API, banco de dados ou outros protocolos. Pode expor o estado técnico observado, mas não decide se um comportamento atende ao requisito. O nome *POM* é mantido para esta camada, embora *Page Object Model* seja um termo de UI. As especializações variam: Page/Component Objects para UI, API clients para APIs e acesso técnico para bancos de dados ([ADR-005](doc/adr/ADR-005-technical-adapters-and-pom-scope.md)). Em implementações de UI, **LOCATORS** é uma estrutura subordinada ao POM, não uma quinta camada: somente o POM consome as definições de localizadores ([ADR-008](doc/adr/ADR-008-locators-as-pom-substructure.md)).

---

## 2.0 Matriz de Responsabilidades

Para garantir a integridade do design durante revisões de código (*Code Reviews*), cada alteração deve seguir estritamente o contrato abaixo:

| Camada | Responsabilidade Única | Gatilho Admissível de Mudança | O que NÃO pode conter (Restrição Rígida) |
| --- | --- | --- | --- |
| **TEST** | Declarar e parametrizar os casos de teste e suas variações de dados. | Inclusão de novas massas de dados, perfis ou chaves de ambiente. | Lógica de decisão funcional, asserções de aceitação/negócio ou seletores técnicos. Verificações técnicas do runner (por exemplo, falha de setup) são admitidas quando claramente identificadas como tal ([ADR-003](doc/adr/ADR-003-assertion-ownership.md)). |
| **SCENARIO** | Compor a jornada funcional macro. | Alteração no fluxo e processo macro de uso da aplicação. | Dados de negócio fixos (*hardcoded*), decisões de negócio, asserções implementadas no próprio SCENARIO, tratamento de exceções que altere o resultado funcional ou contorne o FLOW, ou chamadas diretas ao POM. O SCENARIO pode invocar keywords de validação do FLOW no ponto adequado da jornada. A propagação normal de erros e o tratamento técnico do runner (por exemplo, setup/teardown) não são restringidos. |
| **FLOW** | Processar a lógica de negócio e ser dono das asserções funcionais. | Mudança em regras de negócio, cálculos ou critérios funcionais. | Seletores de tela (XPath/CSS), URLs brutas ou interação direta com engines de driver e clientes de rede/banco de dados. |
| **POM** | Abstrair e isolar a infraestrutura técnica. | Refatoração de layout do SUT, mudança de IDs ou locators, de endpoints ou de protocolo, ou o lado técnico de mudanças em contratos de API (construção da requisição, transporte). Mudanças de schema também chegam aos resources de schema e aos módulos `FLOW` que os validam (ver §6.0). | Regras de negócio transversais, asserções funcionais/de aceitação, validações de domínio ou roteamento lógico baseado em significado de negócio. |

A composição de operações distintas pertence ao `SCENARIO`: o `FLOW` de uma operação não importa nem chama o `FLOW` de outra operação distinta. FLOWs comuns, que não pertencem a uma operação específica, como a validação de schema, podem ser reutilizados por qualquer `FLOW` ([ADR-009](doc/adr/ADR-009-cross-operation-composition-in-scenario.md)).

---

## 3.0 Exemplo Ilustrativo de Implementação (pseudocódigo Python)

> **Apenas ilustrativo.** Este repositório não contém implementação em Python. O trecho abaixo mostra o formato das quatro camadas, mas não é um exemplo executável do repositório. Para exemplos executáveis (Robot Framework e Playwright/TypeScript), consulte [`doc/06_exemples.md`](doc/06_exemples.md).

Abaixo está um fluxo de login organizado segundo as camadas do LKDF:

### 1. POM Layer (`src/pom/login_page.py`)

```python
class LoginPagePOM:
    """
    Responsabilidade: encapsular a interação técnica e os seletores de baixo nível.
    Restrições: sem lógica de negócio e sem asserções funcionais. Pode expor estado técnico observado.
    """
    def __init__(self, driver):
        self.driver = driver
        self.username_field = "css=input[name='username']"
        self.password_field = "css=input[name='password']"
        self.submit_button  = "id=btn-login"

    def preencher_campo_usuario(self, usuario: str):
        self.driver.clear_and_type(self.username_field, usuario)

    def preencher_campo_senha(self, senha: str):
        self.driver.clear_and_type(self.password_field, senha)

    def disparar_clique_autenticacao(self):
        self.driver.click(self.submit_button)

    def obter_url_atual(self) -> str:
        return self.driver.get_current_url()

```

### 2. Flow Layer (`src/flows/login_flow.py`)

```python
class LoginFlow:
    """
    Responsabilidade: orquestrar as ações do POM e ser dono das asserções funcionais.
    Restrições: sem seletores e sem acesso direto ao driver.
    """
    def __init__(self, login_pom: LoginPagePOM):
        self.login_pom = login_pom

    def executar_fluxo_autenticacao(self, usuario: str, senha: str, url_esperada: str):
        self.login_pom.preencher_campo_usuario(usuario)
        self.login_pom.preencher_campo_senha(senha)
        self.login_pom.disparar_clique_autenticacao()
        assert self.login_pom.obter_url_atual() == url_esperada

```

### 3. Scenario Layer (`src/scenarios/autenticacao_scenario.py`)

```python
class AutenticacaoScenario:
    """
    Responsabilidade: compor a jornada funcional e encaminhar os dados selecionados.
    Restrições: sem decisões de negócio, sem valores de negócio fixos e sem asserções próprias.
    """
    def __init__(self, login_flow: LoginFlow):
        self.login_flow = login_flow

    def login_standard_flow(self, dataset: dict):
        self.login_flow.executar_fluxo_autenticacao(
            usuario=dataset["username_input"],
            senha=dataset["password_input"],
            url_esperada=dataset["expected_landing_url"],
        )

```

### 4. Test Layer (`tests/test_login.py`)

```python
def test_autenticacao_sucesso_corporativo(driver_instance):
    """
    Responsabilidade: declarar o caso, selecionar seus dados e iniciar a execução pelo SCENARIO.
    """
    # Contrato do dataset: username_input (str), password_input (str), expected_landing_url (str).
    # Apenas valores sintéticos; nunca versionar credenciais reais (ADR-004).
    dataset_sucesso = {
        "username_input": "user.enterprise@example.com",
        "password_input": "<senha-sintetica>",
        "expected_landing_url": "https://example.com/dashboard",
    }

    # Ponto de composição: em uma suíte real, normalmente fica em uma fixture do runner (ADR-001, ADR-002).
    pom_layer      = LoginPagePOM(driver_instance)
    flow_layer     = LoginFlow(pom_layer)
    scenario_layer = AutenticacaoScenario(flow_layer)

    # Execução: a asserção funcional roda dentro do FLOW, não aqui.
    scenario_layer.login_standard_flow(dataset_sucesso)

```

---
## 4.0 Restrições Arquiteturais e Verificação

As restrições estruturais do LKDF são definidas independentemente da ferramenta usada para verificá-las ([ADR-006](doc/adr/ADR-006-architecture-enforcement.md)). As regras a seguir são absolutas:

```text
       [ TEST ] ──────────────┐
          │ (Permitido)       │
          ▼                   │
      [ SCENARIO ]            │
          │ (Permitido)       │ PROIBIDO (Bypass de Camada)
          ▼                   │
       [ FLOW ]               │
          │ (Permitido)       │
          ▼                   │
       [ POM ] ◄──────────────┘

```

### 4.1 As Quatro Proibições Absolutas:

1. **Nenhuma camada pode depender de uma camada superior nem pular uma camada intermediária:** As dependências entre camadas apontam para baixo, uma camada por vez (`TEST` $\rightarrow$ `SCENARIO` $\rightarrow$ `FLOW` $\rightarrow$ `POM`). Dentro de `FLOW` e `POM`, os módulos podem depender de módulos comuns da mesma camada. Entretanto, o `FLOW` de uma operação não pode depender do `FLOW` de outra operação distinta ([ADR-009](doc/adr/ADR-009-cross-operation-composition-in-scenario.md)). Mecanismos de composição documentados, como *fixtures* do runner, podem provisionar recursos técnicos, mas não podem contornar as responsabilidades funcionais das camadas ([ADR-001](doc/adr/ADR-001-layer-boundaries.md)).
2. **A camada `SCENARIO` está terminantemente proibida de chamar a camada `POM`:** Cenários compõem a jornada funcional. Pular a orquestração do `FLOW` para disparar ações técnicas diretamente quebra o encapsulamento e pode deixar uma resposta sem validação funcional.
3. **A camada `FLOW` não pode operar diretamente engines de driver nem clientes de baixo nível:** O fluxo processa a lógica de negócio e as asserções funcionais e delega a interação técnica ao `POM`. O limite está entre *repassar* um contexto técnico e *utilizá-lo*:
   * **Permitido — repassar o contexto:** quando a implementação do adaptador exigir, o `FLOW` pode receber um contexto técnico (por exemplo, um `APIRequestContext` do Playwright ou um handle de navegador/página) e repassá-lo sem alteração ao `POM`. Isso deve ser documentado no exemplo ou projeto em que ocorre. Repassar um contexto **não** torna o `FLOW` independente da ferramenta: em uma linguagem tipada, o `FLOW` continua referenciando os tipos da ferramenta (por exemplo, o `APIRequestContext` do Playwright), o que é uma dependência de compilação. A permissão é um limite sobre *operações*, e não uma afirmação de independência tecnológica.
   * **Proibido — operar o contexto:** o `FLOW` não pode chamar operações do driver, da `Browser` library, do `APIRequestContext`, de um cliente HTTP ou de uma conexão de banco (navegar, clicar, ler a URL, enviar uma requisição, executar uma consulta). Essas operações pertencem exclusivamente ao `POM`, que as expõe ao `FLOW` como keywords/funções do POM.
4. **A camada `TEST` não pode conter lógica de decisão funcional nem asserções de aceitação:** Arquivos de teste declaram os casos, selecionam e fornecem os dados e iniciam a execução pelo `SCENARIO`.
   * **Permitido — parametrização e iteração sobre os dados:** um teste pode ser executado uma vez para cada variação de dados, por exemplo com um template data-driven, um teste parametrizado ou um laço sobre um dataset, desde que cada iteração apenas selecione os dados e delegue ao `SCENARIO`.
   * **Proibido — decisões funcionais e asserções de aceitação:** decidir o que o sistema deve fazer ou se um resultado está correto (decisões de negócio, ramificações que orquestram a jornada, validações funcionais/de aceitação) pertence ao `FLOW`, acionado por meio do `SCENARIO` ([ADR-003](doc/adr/ADR-003-assertion-ownership.md), [ADR-004](doc/adr/ADR-004-test-data-and-parameterization.md)).

### 4.2 Verificação das Regras

As regras podem ser verificadas manualmente, de forma automatizada ou combinando as duas, conforme a linguagem, a estrutura e a maturidade do projeto. A automação é recomendada quando traz benefício proporcional, mas o LKDF não a exige para ser aplicado ([ADR-006](doc/adr/ADR-006-architecture-enforcement.md)).

**Estado atual deste repositório:** as regras são verificadas **por revisão de código** contra a §2.0 e a §4.1. Não há verificação estática de dependências nem workflow de CI configurado. A organização de pastas e o grafo de `Resource`/`import` tornam as dependências erradas difíceis de escrever, mas não as bloqueiam automaticamente.

Quando um projeto adotar verificação automatizada, deve documentar a ferramenta, a versão, o arquivo de configuração, as regras cobertas, o comando executado e a integração efetiva com a CI.

**Ilustração de uma possível estratégia de enforcement (opcional / futura, não configurada na CI do LKDF):** em uma implementação Python, um contrato estático de dependências com o `import-linter` poderia ter o formato abaixo. Este repositório não tem código Python, nem arquivo `.importlinter`, nem workflow de CI que o execute. O trecho mostra uma forma pela qual um projeto *poderia* automatizar a primeira proibição da §4.1; não descreve uma verificação que rode hoje.

```ini
[importlinter]
root_package = src

[contracts]
name = LKDF Layered Architecture
type = layers
layers =
    src.tests
    src.scenarios
    src.flows
    src.pom
containers =
    src

```

---

## 5.0 Runtime Execution Model (O Motor de Execução do Sistema)

Em tempo de execução, um teste passa por cinco etapas. Elas descrevem responsabilidades e não prescrevem o comportamento de memória de nenhum runner específico.

```text
+---------------------------------------------------------------------------------------+
|  [1. Declaração & Dados]  ==>  [2. Composição da Jornada]  ==>  [3. Orquestração &    |
|       TEST LAYER                    SCENARIO LAYER                  Validação] FLOW   |
+---------------------------------------------------------------------------------------+
                                                                         │
                                                                         ▼
+---------------------------------------------------------------------------------------+
|  [5. Resposta do SUT]  <==  [4. Comando UI / API / BD]  <==  [Interação Técnica]      |
|   SISTEMA SOB TESTE              PROTOCOLOS                        POM LAYER          |
+---------------------------------------------------------------------------------------+

```

### 5.1 O Ciclo de Vida em 5 Etapas:

1. **Declaração do teste e seleção de dados (`TEST`):** O TEST declara o caso, seleciona ou fornece o dataset e a configuração necessários e inicia a execução. O comportamento de runtime e de memória depende do test runner e não é prescrito pelo LKDF.
2. **Composição da jornada (`SCENARIO`):** O SCENARIO compõe a jornada funcional, recebe os dados selecionados e encaminha ao FLOW os valores necessários. Não toma decisões de negócio nem é dono de asserções funcionais.
3. **Orquestração e validação funcional (`FLOW`):** O FLOW prepara e orquestra a operação com os dados recebidos, toma as decisões funcionais exigidas pelo caso, invoca as operações do POM e avalia os critérios funcionais e de negócio. O FLOW não apenas prepara asserções: ele é dono das validações funcionais aplicáveis e as executa.
4. **Interação técnica (`POM`):** O POM encapsula a interação técnica com o SUT, seja por UI, API, banco de dados ou outro protocolo. Em implementações de UI, LOCATORS é uma estrutura organizacional subordinada ao POM, não uma quinta camada arquitetural. Somente o POM consome LOCATORS; TEST, SCENARIO e FLOW não devem acessar definições de localizadores diretamente. LOCATORS não é exigido em implementações não-UI ([ADR-008](doc/adr/ADR-008-locators-as-pom-substructure.md)).
5. **Resposta do SUT e propagação do resultado:** O SUT é o sistema externo afetado pela interação, não uma camada adicional do LKDF. Os resultados técnicos voltam pelo POM até o FLOW, que os interpreta e valida funcionalmente. O SCENARIO mantém a composição da jornada, e o TEST recebe o resultado final do runner.

---

## 6.0 Benefícios Pretendidos (Objetivos de Design)

Os benefícios abaixo são **objetivos arquiteturais e hipóteses**, não garantias medidas. O efeito real depende da implementação, do SUT, do ambiente, dos dados e da frequência das mudanças. O [ADR-007](doc/adr/ADR-007-claims-and-measurement.md) descreve as evidências e métricas que os sustentariam.

* **Impacto delimitado das mudanças:** as camadas foram projetadas para que cada tipo de mudança tenha um local principal conhecido, sem garantia de que fique restrita a ele:
  * mudanças de interação técnica, protocolo ou infraestrutura (locators, endpoints, sessões, drivers) normalmente se concentram no `POM`;
  * mudanças de regras funcionais ou critérios de aceitação normalmente se concentram no `FLOW`;
  * mudanças em um schema de resposta ou de dados afetam os resources de schema **e** os módulos `FLOW` que os consomem (nos exemplos deste repositório, os módulos `FLOW` que validam respostas importam definições de schema diretamente).
* **Crescimento mais previsível:** separar dados, estrutura, lógica e execução técnica busca limitar a duplicação à medida que a suíte cresce. Qualquer afirmação sobre custo assintótico de manutenção é um modelo conceitual, não uma propriedade comprovada.
* **Reuso:** as keywords do `FLOW` são pensadas para serem reaproveitadas por vários cenários, sem duplicar lógica entre arquivos de teste.
* **Portabilidade das responsabilidades entre ferramentas:** as quatro responsabilidades continuam reconhecíveis quando a ferramenta de automação muda. Implementações, interfaces e imports podem variar, e a mudança não fica necessariamente restrita ao `POM`. O exemplo `viacep` existe em Robot Framework e em Playwright para demonstrar isso.

---

## 7.0 Aprofundamento Técnico

Para a fundamentação arquitetural, as referências a normas (ISO/IEC/IEEE 29148, ISO/IEC 25010) e o modelo conceitual de custo, consulte o **[WHITEPAPER-pt.md](WHITEPAPER-pt.md)** ([versão em inglês](WHITEPAPER.md)). O whitepaper apresenta os benefícios arquiteturais como objetivos de design e hipóteses, não como resultados medidos ou garantias. As alegações e suas evidências devem ser interpretadas conforme o [ADR-007](doc/adr/ADR-007-claims-and-measurement.md).

---

## 8.0 Mapa da Documentação

| Necessidade | Fonte |
| --- | --- |
| Princípios fundamentais e o modelo de quatro camadas | Este README ([versão em inglês](README.md)) |
| Decisões arquiteturais aceitas e sua justificativa | [`doc/adr/`](doc/adr/) (índice: [`doc/README.md`](doc/README.md)) |
| Regras de operação para agentes de IA | [`AGENTS.md`](AGENTS.md) e [`agent/`](agent/) |
| Como os princípios aparecem neste repositório | [`doc/01_overview.md`](doc/01_overview.md) … [`doc/08_references.md`](doc/08_references.md) |
| Exemplos executáveis | [`doc/06_exemples.md`](doc/06_exemples.md) |

Quando houver conflito entre o README e um ADR aceito, prevalece o ADR aceito. A decisão arquitetural específica deve ser identificada; a idade do documento, por si só, não determina a precedência. O README continua sendo a apresentação consolidada dos princípios arquiteturais ([`doc/01_overview.md`](doc/01_overview.md)).

---
## 👤 Autor

**Eduardo Felizardo Cândido**  
Senior QA Automation Engineer | Software Architecture in Test Systems  
Designer do Framework LKDF

---
