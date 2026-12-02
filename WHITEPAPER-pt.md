# Layered Keyword-Driven Framework (LKDF)
## An Architectural Reference Model for Scalable Enterprise Test Automation
**Versão 1.1**

**Data:** dezembro de 2026

> **Autoridade documental:** Este whitepaper aprofunda a arquitetura LKDF, mas não estabelece nem substitui decisões arquiteturais. Os [ADRs aceitos](doc/adr/) são os registros oficiais das decisões arquiteturais. O [README](README-pt.md) apresenta os princípios arquiteturais consolidados. Em caso de conflito, prevalecem os ADRs aceitos.

---
### Resumo
*Com a aceleração dos ciclos de entrega, as suítes de automação de testes costumam acumular dívida técnica, execuções intermitentes (flaky) e custos de manutenção crescentes. As ferramentas de automação oferecem primitivas operacionais, mas deixam o design arquitetural a cargo de cada time, o que frequentemente leva a código de teste fortemente acoplado. Este whitepaper apresenta o Layered Keyword-Driven Framework (LKDF), uma arquitetura de referência para automação de testes que separa responsabilidades em quatro camadas — Test, Scenario, Flow e POM — com direção de dependência descendente entre as camadas. POM é o nome mantido para a camada técnica, seja ela responsável por uma interface de usuário, uma API, um banco de dados ou outro protocolo. A arquitetura foi projetada para localizar o impacto das mudanças, apoiar a rastreabilidade entre requisitos e casos de teste e tornar a manutenção mais previsível. Esses são objetivos arquiteturais, não resultados medidos; este documento explica as condições de que eles dependem e as limitações da abordagem.*

---

## 1. Introdução e Resumo Executivo

### 1.1 O Desafio da Automação Moderna em Escala
Na engenharia de software contemporânea, as esteiras de Integração e Entrega Contínuas (CI/CD) exigem execuções de teste frequentes e confiáveis. À medida que o produto cresce, o código de automação construído sem uma abordagem estruturada tende a se degradar rapidamente. Em grandes organizações, o aumento do número de suítes de teste pode levar a um problema de manutenibilidade, em que o tempo gasto na triagem de falhas falsas e na correção de scripts quebrados pode superar o tempo dedicado à validação de novos incrementos do produto.

### 1.2 Limitações dos Frameworks Tradicionais
As ferramentas e frameworks de automação mais usados em garantia de qualidade atuam principalmente como motores de execução técnica. Ao fornecerem primitivas operacionais (como cliques, preenchimento de campos e requisições HTTP), deixam o design arquitetural a cargo do engenheiro. Sem diretrizes explícitas, um resultado frequente é um framework informal marcado por:
* **Acoplamento Forte:** lógica de validação de negócio misturada a seletores de interface de usuário (UI) ou a contratos de API.
* **Duplicação:** cenários que reescrevem passos idênticos com pequenas variações, replicando código em muitos arquivos.
* **Diluição de Domínio:** código excessivamente técnico que obscurece a intenção funcional do caso de uso, dificultando a revisão por stakeholders e analistas de negócio.

### 1.3 A Proposta do LKDF como Arquitetura em Camadas
Para enfrentar esse cenário, este documento apresenta o **Layered Keyword-Driven Framework (LKDF)**, uma arquitetura de referência para automação de testes baseada na separação de responsabilidades. Ele organiza cada verificação automatizada em quatro camadas com responsabilidades distintas e direção de dependência descendente entre as camadas.

Em vez de deixar a suíte crescer por meio de lógica e seletores duplicados, o LKDF atribui a cada tipo de mudança um local principal, para que o esforço de manutenção cresça de forma mais previsível. Esse é um objetivo arquitetural, não uma propriedade medida ou comprovada; a Seção 9 descreve o modelo conceitual de custo e as condições de que ele depende.

As quatro camadas são:

* **Variação (camada TEST):** declara o caso de teste, seleciona ou fornece seus dados (*Data-Driven*) e inicia a execução por meio do `SCENARIO`. Adicionar uma variação de dados pode não exigir alteração de código, mas ainda tem custo: criação, revisão, validação e manutenção dos dados (ADR-004).
* **Estrutura (camada SCENARIO):** compõe a jornada funcional como uma sequência declarativa de keywords e encaminha os dados selecionados ao `FLOW`. Quando uma jornada precisa de operações distintas, o `SCENARIO` as compõe (ADR-009). Não toma decisões de negócio nem implementa asserções próprias, mas pode invocar keywords de validação do `FLOW` no ponto adequado da jornada (ADR-003).
* **Lógica (camada FLOW):** o núcleo funcional. Orquestra a operação com os dados que recebe, toma as decisões funcionais exigidas pelo caso e é dono das asserções funcionais, que ele mesmo executa (ADR-003).
* **Execução Técnica (camada POM):** encapsula a interação técnica com o sistema sob teste (SUT), seja por UI, API, banco de dados ou outros protocolos. Pode expor o estado técnico observado, mas não decide se um comportamento atende ao requisito. POM é o nome mantido para esta camada além da UI (ADR-005); em implementações de UI, LOCATORS é uma estrutura subordinada ao POM, não uma quinta camada (ADR-008).

Dentro dessa direção descendente de dependências, a arquitetura também permite a reutilização de módulos comuns definidos nas camadas `FLOW` e `POM`. Um `FLOW` pertencente a uma operação distinta não deve depender do `FLOW` de outra operação distinta. O `SCENARIO` compõe operações distintas, enquanto FLOWs comuns, independentes de uma operação específica, podem ser reutilizados (ADR-009; README §1.0).

A ordem de execução das camadas, a ordem em que elas são implementadas e as dependências de código entre elas são conceitos distintos (ADR-001); a Seção 4 explica cada um.

### Objetivo Central
O objetivo principal do LKDF é **levar a automação de testes ao patamar de uma engenharia de software estruturada e governável**. Ao isolar os vetores de mudança do sistema sob teste, a arquitetura busca substituir o crescimento descontrolado do custo de manutenção por um modelo de expansão mais previsível. Se isso acontece em um projeto específico depende da implementação, do SUT, do ambiente, dos dados e da disciplina com que os limites das camadas são mantidos (Seção 12).

---

## 2. Contexto, Desafios da Indústria e Motivação

### 2.1 O Problema na Indústria de Engenharia de Qualidade
A aceleração do ciclo de vida de desenvolvimento de software (SDLC), impulsionada por metodologias ágeis e práticas de DevOps, tornou a automação de testes uma necessidade para a maioria dos produtos. No entanto, muitas organizações enfrentam um problema menos visível: a eficiência de suas suítes de testes automatizados. Um erro de origem comum é tratar o desenvolvimento de testes como uma atividade secundária de escrita de "scripts" procedurais, e não como o desenvolvimento de um sistema de software.

Isso costuma levar a:
* **Crescimento Descontrolado de Scripts de Teste:** à medida que novas funcionalidades são entregues, os arquivos de teste crescem sem um padrão de design claro. Cada novo caso de teste tende a ser escrito do zero, produzindo bases de código grandes e difíceis de auditar.
* **Baixa Reutilização de Código:** sem abstrações de negócio, blocos de código idênticos (como fluxos de autenticação, preenchimento de formulários e navegação em menus) são duplicados em muitos arquivos.
* **Alto Custo de Manutenção:** uma pequena mudança no software sob teste pode se propagar pela suíte de automação, obrigando os engenheiros a localizar e corrigir manualmente muitos trechos de código espalhados.
* **Acoplamento Prematuro com a Interface de Usuário (UI):** os scripts ligam a intenção do teste diretamente aos elementos e seletores de tela da aplicação, o que deixa o teste exposto à volatilidade do front-end.
* **Ausência de Arquitetura Formal em QA Automation:** enquanto os times de desenvolvimento aplicam padrões consolidados (como Clean Architecture, Arquitetura Hexagonal e DDD) ao software de produção, os projetos de automação de testes costumam ser construídos de forma empírica e sem governança estrutural.

### 2.2 Sintomas Comuns de Degradação (Dívida Técnica)
A falta de uma fundação arquitetural se manifesta em sintomas de dívida técnica que afetam a velocidade e o custo das entregas:
* **Testes Intermitentes (*Flaky Tests*):** testes cujos resultados variam entre execuções repetidas sem uma alteração correspondente no teste ou no sistema sob teste (SUT). A intermitência tem muitas causas, entre elas sincronização, ambiente, dados de teste, concorrência e a estabilidade do SUT e de suas integrações. Misturar asserções de negócio com o tempo das interações técnicas de UI é uma das causas que contribuem para isso, e um design em camadas pode ajudar a torná-la visível.
* **Duplicação Crônica de Lógica:** como as ferramentas de uso geral não impõem a separação de responsabilidades, a orquestração das jornadas e as regras de validação funcional acabam reescritas de formas diferentes, aumentando o custo total de propriedade (*Total Cost of Ownership - TCO*) do código.
* **Pipelines de CI/CD Instáveis:** a suíte de testes passa a ser um gargalo para os deploys. Quando os pipelines falham por instabilidade da automação, o time de desenvolvimento perde a confiança nos resultados reportados.
* **Dificuldade de Escalar Times de QA:** em estruturas desorganizadas, o *onboarding* de novos engenheiros se torna difícil, e os times podem passar a maior parte do tempo em manutenção corretiva de scripts existentes, em vez de criar nova cobertura.

### 2.3 A Lacuna Arquitetural do Mercado
O problema central não é a falta de ferramentas. Motores de execução e frameworks como Playwright, Selenium, Cypress e Robot Framework estão amplamente disponíveis e, dependendo da ferramenta e de suas integrações, podem controlar navegadores, enviar requisições HTTP e acessar bancos de dados.

A lacuna é que **essas ferramentas atuam no nível da execução técnica; elas não fornecem um modelo de design arquitetural**. Oferecem primitivas operacionais, mas não definem onde cada conceito deve residir.

Em muitas implementações, os conceitos se sobrepõem e não há separação formal entre:
* **Estrutura (SCENARIO):** a composição declarativa da jornada do usuário.
* **Lógica (FLOW):** o processamento das regras de negócio e das asserções funcionais.
* **Dados (TEST):** as variáveis, parâmetros e payloads que fazem o teste variar.
* **Execução Técnica (POM):** o isolamento de seletores, identificadores de elementos e da comunicação técnica com o SUT.

O LKDF foi projetado para preencher essa lacuna, estabelecendo uma separação explícita e documentada entre essas quatro dimensões, com decisões arquiteturais aceitas (ADRs) que definem seus limites.

---

## 3. Fundamentos Teóricos

O LKDF se apoia em princípios consolidados da engenharia de software, em normas internacionais de qualidade e em padrões de automação de testes. Esta seção explica quais ideias ele adota, como as adapta e em que pontos deliberadamente não as segue.

### 3.1 Engenharia de Software Base

#### Separation of Concerns (SoC) — Separação de Responsabilidades
Discutido por Edsger W. Dijkstra (1974), o princípio de *Separation of Concerns* é a pedra angular do LKDF. Ele estabelece que um sistema deve ser dividido em partes, cada uma tratando de uma responsabilidade distinta. Na automação de testes, isso significa que mudanças em elementos da interface de usuário (uma preocupação técnica) não devem afetar, por princípio, a definição dos fluxos de negócio (uma preocupação de negócio) nem os datasets (uma preocupação de parametrização).

#### Clean Architecture e a Regra de Dependência (Dependency Rule)
Na Clean Architecture, Robert C. Martin organiza o software em círculos concêntricos e enuncia a **Regra de Dependência** (*Dependency Rule*): as dependências de código apontam apenas para dentro, em direção às políticas de nível mais alto. Combinada com a inversão de dependência, essa regra mantém o núcleo de negócio independente dos detalhes de infraestrutura.

O LKDF se inspira na separação de responsabilidades que fundamenta a Clean Architecture, mas **não** declara conformidade com a Regra de Dependência (ADR-002). Suas dependências apontam para baixo entre as camadas (`TEST` → `SCENARIO` → `FLOW` → `POM`); assim, o `FLOW`, que contém a lógica funcional, depende diretamente do `POM`, que contém os detalhes técnicos. Essa é uma escolha deliberada, documentada no ADR-002 (item 4): uma arquitetura em camadas com direção de dependência descendente, simples e explícita, ao custo de acoplar o `FLOW` a implementações técnicas concretas. Um projeto pode introduzir abstrações entre `FLOW` e `POM`, mas somente por decisão explícita, quando houver necessidade concreta de desacoplamento, substituição, testabilidade ou fronteira de mudança (ADR-002, itens 2 e 5).

#### Princípios SOLID Aplicados à Automação
O LKDF adapta os princípios SOLID de forma seletiva:
* **Single Responsibility Principle (SRP):** cada camada, e cada arquivo dentro dela, tem um motivo principal para mudar. Um arquivo da camada `POM` normalmente muda quando a interface técnica da aplicação muda (layout, localizadores, endpoints, protocolo); um arquivo da camada `FLOW` normalmente muda quando as regras de negócio ou os critérios de aceitação mudam. Algumas mudanças atingem mais de uma camada: uma mudança no schema de uma resposta, por exemplo, afeta os resources de schema e os módulos `FLOW` que os validam.
* **Dependency Inversion Principle (DIP):** o LKDF não estabelece a inversão de dependência como requisito. Em sua forma padrão, o `FLOW` depende diretamente de módulos concretos do `POM` (ADR-002, item 4). Interfaces, protocolos ou ports podem ser introduzidos quando uma necessidade concreta os justificar; nesse caso, o ponto de composição e a relação entre contratos e implementações devem ser documentados (ADR-002, item 3).

### 3.2 Engenharia de Requisitos

#### ISO/IEC/IEEE 29148:2018
Esta norma internacional especifica os processos e o conteúdo da engenharia de requisitos de sistemas e software ao longo de todo o ciclo de vida. Ela descreve como estruturar requisitos funcionais e não funcionais para que o sistema construído reflita as necessidades das partes interessadas.

#### Rastreabilidade de Requisitos &rarr; Testes
Em auditorias de qualidade, uma dificuldade recorrente é demonstrar quais critérios de aceitação foram de fato validados. O LKDF foi projetado para apoiar a rastreabilidade entre requisitos e testes: cada camada tem um lugar definido na cadeia, de modo que um requisito pode ser acompanhado até o código.

$$\text{Requisito Funcional (ISO 29148)} \longrightarrow \text{Caso de Teste e Dataset (TEST)} \longrightarrow \text{Jornada Declarativa (SCENARIO)} \longrightarrow \text{Validação de Regra (FLOW)}$$

Essa rastreabilidade é uma capacidade apoiada pela arquitetura, não uma garantia automática. Ela depende de convenções que o projeto adota e mantém, como nomear cada caso de teste a partir do requisito que ele verifica (por exemplo, um identificador de requisito associado a um identificador de caso de teste) e documentar o contrato de cada dataset (ADR-004). Com essas convenções, uma mudança em um requisito pode ser rastreada até os casos de teste e os datasets que ela afeta, bem como às camadas arquiteturais que talvez precisem de atualização. O LKDF, por si só, não certifica conformidade regulatória.

### 3.3 Qualidade de Software

#### ISO/IEC 25010:2023 (Product Quality Model)
A norma ISO/IEC 25010 define um modelo de qualidade de produto: um conjunto de características e subcaracterísticas usado para especificar e avaliar a qualidade de software. Sua edição de 2023 substituiu a edição de 2011, que por sua vez havia substituído a ISO/IEC 9126. O LKDF busca contribuir para as seguintes características do próprio código de automação. Cada item lista as subcaracterísticas definidas no modelo de 2023 e indica aquelas de que o LKDF trata principalmente:

* **Manutenibilidade** (*maintainability*: modularidade, reusabilidade, analisabilidade, modificabilidade, testabilidade; principalmente modularidade, reusabilidade, analisabilidade e modificabilidade): decompor o código em quatro camadas com responsabilidades distintas busca facilitar a localização da causa de uma falha e o confinamento de uma mudança. O efeito sobre o tempo de reparo é uma hipótese a ser medida (ADR-007), não um resultado garantido.
* **Confiabilidade** (*reliability*: ausência de falhas — *faultlessness* —, disponibilidade, tolerância a falhas, recuperabilidade; principalmente ausência de falhas): manter as decisões de negócio fora do `POM` e do `SCENARIO`, e as asserções no `FLOW`, tem o objetivo de facilitar a classificação das falhas e reduzir algumas causas de instabilidade. Isso não elimina a intermitência (*flakiness*), que também depende de sincronização, ambiente, dados, concorrência e do SUT (ADR-007, item 2). O `POM` ainda pode conter sincronização técnica; o que ele não pode conter é lógica de negócio (ADR-003).
* **Flexibilidade** (*flexibility*: adaptabilidade, escalabilidade, instalabilidade, substituibilidade; principalmente substituibilidade): quando a ferramenta de automação subjacente muda (por exemplo, de Selenium para Playwright), as quatro responsabilidades devem permanecer reconhecíveis. Implementações, interfaces e imports ainda podem mudar em todas as camadas, e não há garantia de que a mudança fique restrita ao `POM`.

### 3.4 Padrões de Automação de Testes (Test Automation Patterns)
O LKDF combina quatro padrões consolidados de automação de testes, buscando preservar seus pontos fortes e mitigar as fraquezas que eles apresentam quando usados isoladamente:
* **Page Object Model (POM):** o padrão Page Object, descrito por Martin Fowler, encapsula as interações específicas de uma página atrás de uma interface orientada à aplicação. O LKDF mantém o nome POM para sua camada técnica e amplia seu escopo além das páginas: a camada também pode encapsular clientes de API, acesso a bancos de dados ou outros protocolos (ADR-005). Em implementações de UI, as definições de localizadores são organizadas como LOCATORS, uma estrutura subordinada ao POM (ADR-008). No LKDF, o POM não contém regras de negócio nem asserções funcionais; ele executa ações técnicas e pode expor o estado técnico observado (ADR-003).
* **Keyword-Driven Testing (KDT):** abordagem que separa a intenção do teste de sua implementação, usando keywords legíveis para representar ações do sistema. O LKDF usa keywords para compor as jornadas na camada `SCENARIO` e para nomear as operações de cada camada.
* **Data-Driven Testing (DDT):** padrão em que a lógica de teste é executada com dados fornecidos de fora do script (por exemplo, JSON, YAML, CSV ou os arquivos de variáveis da ferramenta). O LKDF coloca a seleção de dados na camada `TEST`, de modo que a mesma jornada e a mesma lógica possam ser executadas com muitas variações de dados. Cada variação ainda tem custo de criação, revisão, validação e manutenção (ADR-004, item 6).
* **Behavior-Driven Development (BDD / Gherkin) — parcial e adaptado:** o BDD promove a colaboração entre papéis de negócio e técnicos por meio de cenários escritos em linguagem natural estruturada (Dado/Quando/Então). O LKDF aproveita essa legibilidade na camada `SCENARIO`, mas, em vez de um interpretador Gherkin, mapeia a jornada declarativa diretamente para keywords ou funções da ferramenta escolhida.

---

## 4. Visão Geral da Arquitetura LKDF

A arquitetura do LKDF foi desenhada sob a premissa de que a manutenibilidade de uma suíte de automação depende da previsibilidade do seu fluxo de dados e de controle. Em vez de scripts lineares em que um único arquivo lida com dados, navegação e asserções, o LKDF divide o sistema de teste em quatro camadas com responsabilidades distintas, ordenadas da declaração do caso de teste até a interação técnica com o sistema sob teste.

### 4.1 Pipeline Conceitual e Topologia de Fluxo
Em tempo de execução, as chamadas descem pelas camadas, uma camada por vez, e os resultados retornam à camada que fez cada chamada. Nenhuma camada pula uma camada intermediária.

```mermaid
graph TD
    RUNNER[Test runner] -->|inicia o caso de teste| TEST["TEST<br>(declara o caso, seleciona os dados)"]
    TEST -->|1. invoca com os dados selecionados| SCENARIO["SCENARIO<br>(compõe a jornada)"]
    SCENARIO -->|2. invoca cada etapa| FLOW["FLOW<br>(orquestra e valida)"]
    FLOW -->|3. delega as ações técnicas| POM["POM<br>(interação técnica)"]
    POM -->|4. envia o comando| SUT[("Sistema sob teste<br>não é uma camada do LKDF")]
    SUT -.->|resposta técnica| POM
    POM -.->|resposta ou estado observado| FLOW
    FLOW -.->|resultado da etapa, ex.: um id criado| SCENARIO
    SCENARIO -.->|jornada concluída| TEST
```

As setas contínuas são chamadas; as tracejadas são resultados que retornam a quem chamou. O `TEST` invoca o `SCENARIO`; o `SCENARIO` invoca o `FLOW` de cada etapa da jornada, inclusive os `FLOW`s de operações distintas quando a jornada precisa deles, e encaminha o resultado de uma etapa para a seguinte (ADR-009); o `FLOW` usa o `POM` para interagir com o SUT e avalia o resultado em relação aos critérios funcionais (ADR-003). O test runner informa o resultado final.

Três conceitos relacionados, mas distintos, descrevem como as camadas se relacionam (ADR-001):

| Conceito | Significado |
| --- | --- |
| Ordem de execução | `TEST → SCENARIO → FLOW → POM`: a ordem em que um caso de teste chama as camadas em tempo de execução. |
| Ordem de implementação | `POM → FLOW → SCENARIO → TEST`: a ordem em que uma nova operação é construída, cada camada sobre a camada abaixo dela. |
| Dependências de código | Os imports entre módulos. Elas seguem as regras de dependência entre camadas e módulos, incluindo os limites do ADR-001 e a restrição do ADR-009 a dependências entre `FLOW`s de operações distintas. O [README](README-pt.md) (§1.0 e §1.0.1) apresenta o grafo de dependências permitidas e documenta as dependências não conformes conhecidas. |

Mecanismos de composição e de infraestrutura, como fixtures do runner ou um `Suite Setup` do Robot Framework, podem provisionar recursos técnicos (por exemplo, um navegador ou uma sessão HTTP) e preparar a execução. Eles não são uma camada adicional e não fazem parte da ordem de execução arquitetural; devem ser documentados e não podem contornar as responsabilidades funcionais das camadas (ADR-001). A arquitetura proíbe pular uma camada; se essa regra é verificada de forma manual, automatizada ou combinada depende do projeto (ADR-006).

### 4.2 Modelo Mental e Abstração Funcional

Para apoiar o design, a revisão e o desenvolvimento diário, o LKDF atribui a cada camada um papel semântico claro:

* **TEST = Variação:** a dimensão dos dados. Declara o caso de teste e seleciona ou fornece suas entradas, payloads e, quando os resultados esperados também variarem conforme a variante de dados, esses resultados.
* **SCENARIO = Estrutura:** a dimensão da jornada. Compõe a sequência de etapas funcionais do caso de uso, inclusive operações distintas, e encaminha os dados de que cada etapa precisa.
* **FLOW = Lógica:** a dimensão funcional. Toma as decisões funcionais do caso, avalia o estado do sistema e é dono das asserções funcionais, que ele mesmo executa.
* **POM = Execução Técnica:** a dimensão técnica. Traduz as operações solicitadas pelo `FLOW` em ações técnicas contra o sistema sob teste, seja interagindo com elementos de UI, enviando requisições REST ou gRPC ou consultando um banco de dados.

### 4.3 Objetivo de Design: Localização de Mudanças

Um objetivo central de design do LKDF é a **localização de mudanças** (*change localization*): cada camada tem um motivo principal para mudar, de modo que o impacto da maioria das mudanças fique concentrado em um lugar conhecido. Esse é um objetivo de design, não uma garantia. Algumas mudanças atingem mais de uma camada; uma mudança no schema de uma resposta ou de um dado, por exemplo, afeta os resources de schema e os módulos `FLOW` que os validam.

```text
  +----------------+-------------------------------+----------------------------------+
  |  CAMADA LKDF   |   RESPONSABILIDADE PRINCIPAL  |   GATILHO PRINCIPAL DE MUDANÇA   |
  +----------------+-------------------------------+----------------------------------+
  |  TEST          |  Declarar casos e selecionar  |  Novas variações de dados,       |
  |                |  seus dados                   |  perfis ou chaves de ambiente.   |
  +----------------+-------------------------------+----------------------------------+
  |  SCENARIO      |  Compor a jornada funcional   |  Mudanças na jornada macro do    |
  |                |                               |  caso de uso.                    |
  +----------------+-------------------------------+----------------------------------+
  |  FLOW          |  Lógica funcional e           |  Mudanças em regras de negócio,  |
  |                |  asserções funcionais         |  cálculos ou critérios.          |
  +----------------+-------------------------------+----------------------------------+
  |  POM           |  Interação técnica com        |  Mudanças de layout,             |
  |                |  o SUT                        |  localizadores, endpoints ou     |
  |                |                               |  protocolo.                      |
  +----------------+-------------------------------+----------------------------------+
```

---

## 5. Definição Detalhada das Camadas Arquiteturais

O LKDF define os limites de cada uma de suas quatro camadas por meio de três aspectos: Propósito, Responsabilidades e Propriedades Operacionais. Esses limites são regras arquiteturais; eles são verificados por revisão, por verificações automatizadas ou pelas duas formas, conforme o projeto (ADR-006).

### 5.1 TEST LAYER (Data Ingestion Layer)

#### A. Propósito
A camada `TEST` é o ponto de entrada do test runner. Ela declara cada caso de teste e o associa aos dados com que ele é executado.

#### B. Responsabilidades
* **Seleção de datasets:** selecionar ou fornecer os datasets, payloads e configurações de ambiente de que cada caso precisa, a partir dos recursos de dados do projeto, cujos contratos são documentados (ADR-004).
* **Declaração do caso:** declarar o caso de teste, com um nome que possa ser rastreado até o requisito que ele verifica, e iniciar a execução por meio do `SCENARIO`.
* **Parametrização:** permitir executar a mesma jornada com diferentes variações de dados, por exemplo por meio de um template data-driven, de um teste parametrizado ou de um laço sobre um dataset.

#### C. Propriedades Operacionais
* **Declarativa:** um caso de teste seleciona dados e delega ao `SCENARIO`; ele não implementa a jornada.
* **Sem lógica funcional:** decisões de negócio, ramificações que orquestram a jornada e asserções funcionais não são permitidas no `TEST`. Iterar sobre dados é permitido, desde que cada iteração apenas selecione dados e delegue ao `SCENARIO`. Verificações técnicas do runner, como uma falha de setup, são permitidas quando claramente identificadas como tal (ADR-003).
* **Sem dados sensíveis em texto aberto:** os dados de exemplo são sintéticos; credenciais reais vêm do mecanismo de segredos ou de configuração aprovado pelo projeto (ADR-004).

### 5.2 SCENARIO LAYER (Structural Layer)

#### A. Propósito
A camada `SCENARIO` fornece uma representação legível e declarativa da jornada macro executada pelo usuário final ou pelo sistema.

#### B. Responsabilidades
* **Composição da jornada:** determinar a ordem em que as keywords de `FLOW` da jornada são invocadas, inclusive a composição de operações distintas, como criar um recurso e depois lê-lo (ADR-009).
* **Encaminhamento de dados:** encaminhar ao `FLOW` os dados selecionados pelo `TEST`, mapeando campos do dataset para argumentos do `FLOW` quando necessário, e repassar o resultado de uma etapa, como um identificador criado, para a seguinte.
* **Posicionamento das validações:** invocar keywords de validação do `FLOW` no ponto adequado da jornada (ADR-003).

#### C. Propriedades Operacionais
* **Sem decisões de negócio:** o `SCENARIO` não escolhe entre caminhos com base em significado de negócio; essas decisões pertencem ao `FLOW`.
* **Sem dados de negócio próprios:** o `SCENARIO` não seleciona, gera nem fixa (*hardcode*) dados de negócio. Ele pode organizar o encaminhamento dos dados que recebeu, mas os dados vêm do `TEST` ou dos resultados de etapas anteriores (ADR-004).
* **Sem asserções próprias e sem chamadas técnicas:** o `SCENARIO` não implementa asserções e nunca chama o `POM` diretamente. A propagação normal de erros e o tratamento técnico do runner, como setup e teardown, não são restringidos.

### 5.3 FLOW LAYER (Application Flow / Business Logic Engine)

#### A. Propósito
A camada `FLOW` é o núcleo funcional da arquitetura. Ela atua como uma camada de serviço (*service layer*) ou fachada (*facade*) que transforma intenções funcionais em passos operacionais coordenados.

#### B. Responsabilidades
* **Regras funcionais:** implementar as decisões funcionais exigidas pelo caso, como regras de elegibilidade ou cálculos.
* **Orquestração de operações do POM:** chamar uma ou mais operações do `POM`, em sequência ou conforme o caso exigir, para realizar uma operação.
* **Validações funcionais:** ser dono das asserções funcionais que verificam se o comportamento do sistema atende aos critérios de aceitação, e executá-las (ADR-003).

#### C. Propriedades Operacionais
* **Lugar da lógica funcional:** estruturas de decisão funcional, tratamento funcional de exceções e asserções funcionais pertencem a esta camada. A sincronização técnica fica no `POM`, e o tratamento técnico do runner fica fora das camadas.
* **Não escolhe dados:** o `FLOW` usa apenas os dados que recebe. Ele não define valores padrão nem payloads literais que substituam dados de teste (ADR-004). Ele é dono dos critérios funcionais, como o status ou o schema esperados. Parâmetros tipados ou validação de schema dos datasets podem ser usados quando o risco justificar, mas não são obrigatórios (ADR-004, item 3).
* **Independente dos cenários e de outras operações:** um `FLOW` não sabe de qual jornada faz parte, o que favorece seu reuso por diferentes cenários. Um `FLOW` não depende do `FLOW` de outra operação distinta; FLOWs comuns, que não pertencem a uma operação específica, como a validação de schema, podem ser reutilizados por qualquer `FLOW` (ADR-009).

### 5.4 POM LAYER (Technical Abstraction / Infrastructure Layer)

#### A. Propósito
A camada `POM` encapsula a interação técnica com o sistema sob teste (SUT). O nome POM é mantido para esta camada além da UI: ela pode conter page objects ou component objects, clientes de API, acesso a bancos de dados ou adaptadores para outros protocolos (ADR-005).

#### B. Responsabilidades
* **Interface de usuário:** executar comandos de UI (cliques, preenchimentos, esperas técnicas). As definições de localizadores são organizadas como LOCATORS, uma estrutura subordinada ao `POM`; somente o `POM` as consome (ADR-008).
* **APIs:** montar e enviar requisições (cabeçalhos, rotas, serialização) e devolver as respostas.
* **Bancos de dados e outros protocolos:** executar consultas ou operações específicas do protocolo e devolver seus resultados.

#### C. Propriedades Operacionais
* **Sem lógica de negócio:** o `POM` não decide se um comportamento atende a um requisito e não se ramifica com base em significado de negócio. Ele pode conter lógica técnica, como sincronização.
* **Estado observado, não julgamento:** o `POM` devolve respostas ou estado técnico observado (por exemplo, uma URL, um texto ou um status) para que o `FLOW` os avalie (ADR-003).
* **Encapsulamento técnico:** os comandos e as operações técnicas que interagem com o SUT (por exemplo, por meio de Selenium, Playwright, clientes HTTP ou drivers de banco de dados) são encapsulados no `POM`. Fixtures do runner podem provisionar recursos técnicos e gerenciar seu ciclo de vida, mas não podem implementar operações funcionais nem asserções. O `FLOW` depende diretamente dos módulos concretos do `POM` (ADR-002, item 4); módulos do `POM` podem reutilizar módulos comuns do `POM`, como a configuração de sessões.

---

## 6. Modelo de Execução e Ciclo de Vida em Runtime

Esta seção descreve como um caso de teste percorre as camadas em tempo de execução e como os dados atravessam os limites entre elas. Ela descreve responsabilidades; o comportamento de runtime e de memória depende do test runner e não é prescrito pelo LKDF.

### 6.1 Fluxo em Runtime (Execution Pipeline)

Quando o test runner inicia um caso de teste, as chamadas descem pelas camadas e os resultados retornam à camada que fez cada chamada:

$$\text{[ TEST LAYER ]} \longrightarrow \text{[ SCENARIO LAYER ]} \longrightarrow \text{[ FLOW LAYER ]} \longrightarrow \text{[ POM LAYER ]} \longrightarrow \text{[ SYSTEM UNDER TEST (SUT) ]}$$

1. **Declaração do teste e seleção de dados (`TEST`):** o runner inicia o caso de teste; o `TEST` seleciona ou fornece o dataset e a configuração e invoca o `SCENARIO`.
2. **Composição da jornada (`SCENARIO`):** o `SCENARIO` invoca, em ordem, as keywords de `FLOW` da jornada, encaminhando os dados de que cada etapa precisa, inclusive resultados de etapas anteriores.
3. **Orquestração e validação funcional (`FLOW`):** o `FLOW` orquestra a operação com os dados que recebeu, toma as decisões funcionais do caso, invoca operações do `POM` e executa as asserções funcionais.
4. **Interação técnica (`POM`):** o `POM` executa as operações técnicas contra o SUT (comandos de UI, requisições, consultas) e devolve respostas ou estado observado.
5. **Resposta do SUT e propagação do resultado:** o SUT é o sistema externo afetado pela interação, não uma camada do LKDF. Os resultados retornam pelo `POM` ao `FLOW` para validação; o `SCENARIO` continua ou conclui a jornada, e o runner reporta o resultado final do caso de teste.

### 6.2 Data Binding e Contratos de Dataset

Um problema comum em suítes keyword-driven é o vazamento de escopo: keywords que escolhem, constroem ou reinterpretam dados fora do lugar responsável por eles. O LKDF atribui a cada camada um papel específico no fluxo de dados (ADR-004):

| Camada | Papel no fluxo de dados |
| --- | --- |
| `TEST` | Seleciona e fornece os dados de teste, a partir de datasets cujo contrato é documentado: campos obrigatórios e opcionais, tipos, formatos, restrições e finalidade. |
| `SCENARIO` | Encaminha os dados, mapeando campos do dataset para argumentos do `FLOW` quando necessário e repassando resultados entre etapas. Não seleciona, gera nem decide dados de negócio. |
| `FLOW` | Consome os dados que recebe e executa a operação, sem escolher nem construir dados de negócio. É dono dos critérios funcionais usados para validar o resultado. |
| `POM` | Recebe os parâmetros necessários para executar a interação técnica. |

Mecanismos mais rigorosos, como estruturas de dados tipadas, validação de schema dos datasets ou validação antecipada no início da execução, são opcionais. Eles são aplicados conforme a complexidade e o risco do projeto, e não como requisito para todo dataset (ADR-004, item 3). Adicionar uma variação de dados pode não exigir alteração de código, mas ainda tem custo: criação, revisão, validação e manutenção dos dados (ADR-004, item 6).

---

## 7. Matriz de Responsabilidades e Governança de Código

Para limitar a degradação estrutural comum em projetos grandes sob pressão de prazo, o LKDF define uma matriz de responsabilidades. Ela funciona como um contrato de design: para cada camada, indica sua responsabilidade, o tipo de mudança que a atinge legitimamente e o que ela não pode conter. A matriz abaixo é consistente com a matriz do [README](README-pt.md) (§2.0), que é a referência consolidada.

### 7.1 Matriz de Escopo e Vetores de Mudança

| Camada | Responsabilidade | Mecanismo de Abstração | Gatilho Admissível de Mudança | O que NÃO pode conter |
| :--- | :--- | :--- | :--- | :--- |
| **TEST** | Declarar e parametrizar os casos de teste e suas variações de dados. | Parametrização e vínculo com o runner (por exemplo, templates data-driven ou testes parametrizados). | **Mudanças de dataset:**<br><br>Novas variações de dados, perfis ou chaves de ambiente. | Lógica de decisão funcional, ramificações que orquestram a jornada, asserções de aceitação ou de negócio, ou seletores técnicos. Iteração sobre dados e verificações técnicas do runner são permitidas (ADR-003). |
| **SCENARIO** | Compor a jornada funcional macro, inclusive operações distintas (ADR-009). | Sequência declarativa de keywords de `FLOW`. | **Mudanças de fluxo:**<br><br>Mudanças na jornada macro ou na ordem de suas etapas. | Dados de negócio fixos (*hardcoded*), decisões de negócio, asserções implementadas no próprio `SCENARIO`, tratamento de exceções que altere o resultado funcional ou contorne o `FLOW`, ou chamadas diretas ao `POM`. |
| **FLOW** | Processar a lógica funcional e ser dono das asserções funcionais. | Orquestração funcional de operações do `POM` e validação funcional. | **Mudanças de regra de negócio:**<br><br>Mudanças na lógica de negócio, em cálculos ou em critérios de aceitação. Mudanças de schema também chegam aos módulos `FLOW` que os validam. | Seletores de UI, URLs brutas, operações diretas sobre drivers ou clientes de rede/banco de dados, dados de teste escolhidos pelo próprio `FLOW` ou dependências do `FLOW` de outra operação distinta (ADR-009). |
| **POM** | Abstrair e isolar a interação técnica com o SUT. | Encapsulamento técnico de UI, API, banco de dados ou outros protocolos; LOCATORS subordinado ao `POM` em implementações de UI (ADR-008). | **Mudanças técnicas:**<br><br>Layout, IDs de elementos ou localizadores, endpoints, protocolo ou o lado técnico de mudanças em contratos de API (construção da requisição, transporte). | Regras de negócio transversais, asserções funcionais ou de aceitação, validações de domínio ou roteamento baseado em significado de negócio. |

### 7.2 Diretrizes de Validação para Code Review

Tech leads e arquitetos devem usar a matriz ativamente durante a revisão de *pull requests*. Um desvio dela é uma violação arquitetural (vazamento de escopo) e deve ser corrigido antes que a mudança seja aceita. As regras podem ser verificadas de forma manual, automatizada ou combinada, conforme o projeto (ADR-006).

Cinco perguntas ajudam a auditar um código baseado em LKDF:
1. **O POM está tomando decisões de negócio?** Se um módulo do `POM` contiver uma condicional baseada em uma regra de negócio, o código está incorreto. O `POM` expõe ações técnicas e estado observado.
2. **O SCENARIO seleciona, gera ou fixa (*hardcode*) dados de teste de negócio?** Se um arquivo de cenário definir ou fixar valores específicos de teste, como números de documento, e-mails ou valores financeiros fixos, a responsabilidade pelos dados foi colocada no lugar errado. O `SCENARIO` pode ler e mapear valores recebidos do `TEST` ou encaminhar resultados de etapas anteriores, mas não pode selecionar nem criar dados de teste de negócio.
3. **O FLOW está acoplado à tecnologia?** Se um `FLOW` chamar comandos nativos de automação (como `driver.find_element`) ou operar um cliente HTTP diretamente, a camada técnica falhou em encapsular a tecnologia de execução.
4. **O TEST implementa asserções funcionais ou contorna o SCENARIO chamando o FLOW diretamente?** Asserções funcionais pertencem ao `FLOW` e são alcançadas por meio do `SCENARIO`. Verificações técnicas, como uma falha de setup no runner ou a sincronização técnica no `POM`, não são asserções funcionais (ADR-001, ADR-003).
5. **Um FLOW depende do FLOW de outra operação, ou seleciona/constrói seus próprios dados de teste?** Operações distintas são compostas pelo `SCENARIO`, e FLOWs comuns podem ser reutilizados; os dados de teste são selecionados pelo `TEST` (ADR-009, ADR-004).

Os revisores também devem verificar se o `SCENARIO` nunca chama o `POM` diretamente e se, em implementações de UI, as definições de localizadores estão organizadas como LOCATORS dentro do `POM` e são consumidas somente pelo `POM` (ADR-001, ADR-008).

---

## 8. Princípios Arquiteturais e Regras de Design

O LKDF se apoia em quatro princípios arquiteturais. Eles são regras para escrever e revisar código de automação; segui-los tem o objetivo de reduzir a ambiguidade e limitar o acúmulo de dívida técnica, mas isso, por si só, não garante esses resultados (ADR-007).

### 8.1 Layer Dependency Rule (Regra de Dependência entre Camadas)
No LKDF, as dependências de código entre camadas apontam para baixo, uma camada por vez. Esta é a regra de camadas do próprio LKDF, e não a Regra de Dependência da Clean Architecture, com a qual o LKDF não declara conformidade (ADR-002). Nenhuma camada pode depender de uma camada acima dela nem pular uma camada intermediária, seja por herança, instanciação ou imports.

* **Direção de dependência permitida:** `TEST` &rarr; `SCENARIO` &rarr; `FLOW` &rarr; `POM`. Dentro de `FLOW` e `POM`, os módulos podem depender de módulos comuns da mesma camada.
* **Restrições:** dependências cíclicas e desvios de nível são proibidos; por exemplo, o `TEST` nunca instancia nem chama o `POM` diretamente. O `FLOW` de uma operação não pode depender do `FLOW` de outra operação distinta; a composição delas pertence ao `SCENARIO` (ADR-009). O `POM` não devolve dados que exijam interpretação de negócio por parte do `SCENARIO`.

O `FLOW` depende diretamente dos módulos concretos do `POM`; não há interface de abstração entre eles, a menos que um projeto a introduza por decisão explícita (ADR-002). Restringir as dependências a uma direção tem o objetivo de limitar a propagação de mudanças internas ao `POM`, desde que as operações que ele expõe permaneçam estáveis. Como o `FLOW` depende diretamente de módulos concretos do `POM`, mudanças nas operações ou nos contratos expostos podem exigir alterações no `FLOW`, especialmente quando afetam os critérios funcionais que ele valida, como ocorre em mudanças de schema.

### 8.2 Strict Separation of Concerns (Separação Rígida de Responsabilidades)
Cada responsabilidade de engenharia tem uma camada de origem, o que reduz a sobreposição conceitual:

* **Lógica funcional no FLOW:** decisões de negócio, tratamento funcional de exceções e asserções funcionais pertencem ao `FLOW`. Outras camadas podem conter lógica que não é funcional: o `TEST` pode iterar sobre dados, o `POM` pode conter sincronização técnica e o runner pode executar verificações técnicas (ADR-003).
* **Interação técnica no POM:** as operações sobre o sistema sob teste pertencem ao `POM`. O `FLOW` e o `SCENARIO` não operam os elementos técnicos do protocolo de comunicação (HTTP, HTML DOM ou conexões de banco de dados).

Se um comportamento ou validação expressa uma regra de negócio, ele pertence ao `FLOW`. Se é um mapeamento ou uma interação técnica, pertence ao `POM`. Essa separação tem o objetivo de reduzir a confusão de design e padronizar a organização do repositório.

### 8.3 Stability of Layer Roles (Estabilidade dos Papéis das Camadas)
As responsabilidades de cada camada permanecem estáveis enquanto a implementação e a estrutura do código evoluem; elas não são flexibilizadas por conveniência de desenvolvimento:

* **O SCENARIO não contém lógica de negócio:** ele determina a ordem da jornada e compõe operações distintas, mas não altera o caminho com base em decisões de negócio.
* **O TEST não contém a estrutura da jornada:** ele declara o caso e alimenta a jornada existente com dados; não define as etapas da jornada.
* **O FLOW não escolhe dados de teste:** ele opera sobre os dados que recebe e não fixa valores de teste, credenciais ou payloads que substituam dados de teste. Ele é dono dos critérios funcionais usados para validar os resultados.

Papéis estáveis favorecem o reuso: a mesma lógica funcional (`FLOW`) e a mesma jornada (`SCENARIO`) podem ser reutilizadas com diferentes variações de dados (`TEST`), cada uma com seu próprio custo de criação e manutenção (ADR-004).

### 8.4 Single Responsibility per Layer (Responsabilidade Única por Camada)
Uma adaptação do princípio SOLID ao nível da arquitetura: cada camada do LKDF tem uma responsabilidade principal e, como consequência, um motivo principal para mudar. As setas do diagrama abaixo representam a organização conceitual das responsabilidades das camadas, não dependências de código nem ordem de implementação.

```text
               +-------------------------------------------+
               |                 TEST LAYER                |
               |      Responsabilidade: Dados / Variação   |
               +---------------------+---------------------+
                                     |
                                     ▼
               +-------------------------------------------+
               |               SCENARIO LAYER              |
               |    Responsabilidade: Ordem / Estrutura    |
               +---------------------+---------------------+
                                     |
                                     ▼
               +-------------------------------------------+
               |                 FLOW LAYER                |
               |       Responsabilidade: Regra / Lógica    |
               +---------------------+---------------------+
                                     |
                                     ▼
               +-------------------------------------------+
               |                 POM LAYER                 |
               |    Responsabilidade: Infra / Execução     |
               +-------------------------------------------+
```

Essa separação tem o objetivo de tornar a arquitetura mais fácil de analisar. Se um teste quebra porque o layout do front-end mudou, o primeiro lugar a examinar é o `POM`; se quebra porque uma regra de cálculo mudou, o primeiro lugar a examinar é o `FLOW`. Saber por onde começar a partir do sintoma da falha tem o objetivo de encurtar o diagnóstico; o efeito sobre o tempo de reparo é uma hipótese a ser medida, não um resultado garantido (ADR-007).

---

## 9. Modelo Conceitual de Custo

O custo de manter uma suíte de testes depende de como as mudanças no sistema sob teste e nos requisitos de teste se propagam pelo código de teste. Esta seção descreve, de forma qualitativa, onde o LKDF espera que as mudanças sejam absorvidas, as premissas de que essa expectativa depende e o que só pode ser afirmado após medição. Ela não oferece um modelo matemático nem limites assintóticos.

### 9.1 Caminhos Esperados de Evolução

Em suítes não estruturadas, o crescimento costuma acontecer pela cópia de scripts existentes, o que duplica lógica e seletores e multiplica os lugares que uma mudança precisa alcançar. O LKDF atribui a cada tipo de mudança um local principal. Esses são os lugares onde se espera que o impacto de uma mudança se concentre, e não garantias de isolamento:

* **Novas variações de dados $\rightarrow$ TEST:** novos valores de borda, caminhos de exceção, perfis de usuário ou combinações de valores são adicionados como dados selecionados pelo `TEST`, reaproveitando a jornada e a lógica existentes. Isso pode não exigir código novo, mas cada variação ainda precisa ser criada, revisada, validada e mantida (ADR-004, item 6). Se uma variação precisar de um comportamento que o `FLOW` ainda não suporta, o `FLOW` também muda.
* **Regras de negócio novas ou alteradas $\rightarrow$ FLOW:** espera-se que uma nova validação, política ou regra de cálculo seja implementada no `FLOW`. Se a regra precisar de novos dados, o contrato do dataset também muda; se precisar de uma nova interação técnica, o `POM` também muda.
* **Novas jornadas de usuário $\rightarrow$ SCENARIO:** espera-se que uma nova jornada macro seja composta no `SCENARIO` a partir de keywords de `FLOW` existentes, inclusive com a composição de operações distintas (ADR-009). Quando a jornada precisa de uma operação que ainda não existe, o `FLOW` e o `POM` dela são criados primeiro, na ordem de implementação.
* **Mudanças na interação técnica $\rightarrow$ POM:** espera-se que mudanças de layout, localizadores, endpoints e protocolos de comunicação com o SUT se concentrem no `POM`, desde que as operações que ele expõe ao `FLOW` permaneçam estáveis. Mudanças no motor de automação ou na infraestrutura de execução também podem exigir alterações nas fixtures do runner e em outros componentes da implementação. Como o `FLOW` depende diretamente de módulos concretos do `POM` (ADR-002), uma mudança nessas operações expostas chega ao `FLOW`; uma mudança no schema de uma resposta ou dos dados também chega aos módulos `FLOW` que os validam.

### 9.2 Premissas e Limites do Modelo

**Benefício arquitetural esperado.** Onde os limites das camadas são mantidos, a maioria das mudanças tem um local principal conhecido, jornadas e lógica são reutilizadas em vez de duplicadas e espera-se que o esforço de crescimento da suíte seja mais previsível do que em uma suíte não estruturada.

**Condições para esse benefício.** A expectativa depende de:
* disciplina na manutenção dos limites das camadas, verificada por revisão, por automação ou pelas duas formas (ADR-006; Seção 12);
* estabilidade das operações que o `POM` expõe ao `FLOW`;
* contratos de dataset documentados (ADR-004);
* natureza do sistema sob teste e de suas mudanças: mudanças frequentes em regras de negócio ou em estruturas de dados atingem mais de uma camada;
* implementação, ferramenta e condições de ambiente, dados e concorrência que afetam a estabilidade dos testes (ADR-007).

**O que só pode ser afirmado após medição.** Reduções de esforço de manutenção, tempo de reparo, duplicação ou instabilidade são hipóteses. Elas só podem ser apresentadas como resultados com método reproduzível, amostra, baseline, período, métricas e limitações documentados (ADR-007, item 4). A Seção 13.3 lista indicadores que podem ser usados para isso. Comparações com outras abordagens também dependem da implementação comparada e do seu contexto (ADR-007, item 6).

---

## 10. Exemplo Conceitual de Implementação (Login System)

> **Pseudocódigo ilustrativo.** Os trechos abaixo são pseudocódigo no estilo Python que mostram o formato das quatro camadas. Eles não são executáveis como estão: o driver é um marcador abstrato fornecido por uma fixture que não é mostrada, e este repositório não contém implementação em Python. Para exemplos executáveis (Robot Framework e Playwright/TypeScript), veja [`doc/06_exemples.md`](doc/06_exemples.md).

Esta seção usa o mesmo exemplo de autenticação do [README](README-pt.md) (§3.0), ampliado com uma segunda jornada para um usuário bloqueado. Ele mostra como os dados e as responsabilidades percorrem as quatro camadas. Os identificadores do código são mantidos em inglês nas duas versões deste documento.

### 10.1 Camada 4: POM LAYER (Technical Abstraction)

A classe abaixo encapsula a interação técnica com a página de login. Ela executa ações técnicas e expõe estado observado, sem lógica de negócio nem asserções funcionais. Os localizadores são mantidos como atributos por brevidade; em uma implementação de UI, eles podem ser organizados como LOCATORS dentro do `POM` (ADR-008).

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
        self.error_message  = "css=.alert-danger"

    def fill_username_field(self, username: str):
        self.driver.clear_and_type(self.username_field, username)

    def fill_password_field(self, password: str):
        self.driver.clear_and_type(self.password_field, password)

    def trigger_authentication_click(self):
        self.driver.click(self.submit_button)

    def get_current_url(self) -> str:
        return self.driver.get_current_url()

    def get_authentication_error_text(self) -> str:
        return self.driver.get_text(self.error_message)
```

### 10.2 Camada 3: FLOW LAYER (Business Logic Engine)

O fluxo orquestra as operações expostas pelo `POM` e é dono das asserções funcionais, que ele mesmo executa (ADR-003). Ele depende diretamente da classe concreta do `POM` (ADR-002, item 4) e usa apenas os dados que recebe.

```python
class LoginFlow:
    """
    Responsabilidade: orquestrar as ações do POM e ser dono das asserções funcionais.
    Restrições: sem seletores, sem acesso direto ao driver e sem dados de teste próprios.
    """
    def __init__(self, login_pom: LoginPagePOM):
        self.login_pom = login_pom

    def submit_credentials(self, username: str, password: str):
        self.login_pom.fill_username_field(username)
        self.login_pom.fill_password_field(password)
        self.login_pom.trigger_authentication_click()

    def execute_authentication_flow(self, username: str, password: str, expected_url: str):
        self.submit_credentials(username, password)
        assert self.login_pom.get_current_url() == expected_url

    def validate_authentication_error(self, expected_error: str):
        obtained_error = self.login_pom.get_authentication_error_text()
        assert expected_error in obtained_error, (
            f"Erro esperado: '{expected_error}', mas o sistema retornou: '{obtained_error}'"
        )
```

### 10.3 Camada 2: SCENARIO LAYER (Structural Layer)

O cenário compõe cada jornada e encaminha ao `FLOW` os dados que recebe, mapeando campos do dataset para argumentos do `FLOW`. Ele invoca a validação do `FLOW` no ponto adequado da jornada (ADR-003), mas não toma decisões de negócio, não implementa asserções e não tem dados de negócio próprios.

```python
class AuthenticationScenario:
    """
    Responsabilidade: compor as jornadas funcionais e encaminhar os dados selecionados.
    Restrições: sem decisões de negócio, sem valores de negócio fixos e sem asserções próprias.
    """
    def __init__(self, login_flow: LoginFlow):
        self.login_flow = login_flow

    def login_standard_flow(self, dataset: dict):
        self.login_flow.execute_authentication_flow(
            username=dataset["username_input"],
            password=dataset["password_input"],
            expected_url=dataset["expected_landing_url"],
        )

    def login_locked_user_flow(self, dataset: dict):
        self.login_flow.submit_credentials(
            username=dataset["username_input"],
            password=dataset["password_input"],
        )
        self.login_flow.validate_authentication_error(
            expected_error=dataset["expected_error_message"],
        )
```

### 10.4 Camada 1: TEST LAYER (Runtime Ingestion)

A camada de teste declara cada caso, seleciona seus dados e inicia a execução por meio do `SCENARIO`. Uma fixture do runner é o ponto de composição que monta as camadas (ADR-001, ADR-002).

```python
import pytest

# Ponto de composição: a fixture monta as camadas. `driver` vem de outra fixture (não mostrada).
@pytest.fixture
def authentication_scenario(driver):
    return AuthenticationScenario(LoginFlow(LoginPagePOM(driver)))

def test_successful_authentication(authentication_scenario):
    # Contrato do dataset: username_input (str), password_input (str), expected_landing_url (str).
    # Apenas valores sintéticos; nunca versionar credenciais reais (ADR-004).
    dataset = {
        "username_input": "user@example.com",
        "password_input": "<synthetic-password>",
        "expected_landing_url": "https://example.com/dashboard",
    }
    # A asserção funcional roda dentro do FLOW, não aqui.
    authentication_scenario.login_standard_flow(dataset)

def test_locked_user_is_rejected(authentication_scenario):
    # Contrato do dataset: username_input (str), password_input (str), expected_error_message (str).
    dataset = {
        "username_input": "locked.user@example.com",
        "password_input": "<synthetic-password>",
        "expected_error_message": "Access blocked after multiple failed attempts.",
    }
    authentication_scenario.login_locked_user_flow(dataset)
```

Nenhum dos testes implementa asserções funcionais nem chama o `FLOW` ou o `POM` diretamente: o `TEST` seleciona os dados e delega ao `SCENARIO`, o `SCENARIO` compõe as etapas e encaminha os dados, o `FLOW` executa as asserções e o `POM` realiza a interação técnica.

---

## 11. Comparação entre Modelos Tradicionais e a Arquitetura LKDF

Avaliar uma arquitetura de testes exige mapear seus *trade-offs* em relação às abordagens convencionais. A comparação abaixo contrasta a intenção de design do LKDF com características comuns de suítes não estruturadas, baseadas em scripts. Automação baseada em scripts não é necessariamente desestruturada: a coluna da esquerda descreve um padrão comum, e não toda suíte baseada em scripts. A comparação é qualitativa: os resultados reais dependem da implementação comparada, do sistema sob teste e do contexto, e não são medidos aqui (ADR-007).

### 11.1 Matriz de Comparação Técnica

| Dimensão de Engenharia | Suítes Não Estruturadas Baseadas em Scripts (Padrão Comum) | Abordagem Estruturada LKDF |
| --- | --- | --- |
| **Grau de Acoplamento** | **Frequentemente alto:** dados, fluxos de negócio e seletores técnicos costumam compartilhar o mesmo arquivo e escopo. | **Menor por projeto:** as responsabilidades são separadas em quatro camadas. O `FLOW` ainda depende diretamente de módulos concretos do `POM` (ADR-002), por isso mudanças nas operações que o `POM` expõe podem chegar ao `FLOW`. |
| **Modularidade & Reuso** | **Frequentemente baixo:** costuma conter código procedural, com passos e jornadas duplicados entre scripts. | **Projetado para reuso:** keywords de `FLOW` e jornadas podem ser reutilizadas por muitos cenários. |
| **Complexidade de Manutenção** | **Frequentemente alta (efeito dominó):** uma mudança na UI ou em uma regra de cálculo pode exigir edições em muitos arquivos de teste. | **Esperada como menor:** cada tipo de mudança tem um local principal (Seção 9); algumas mudanças ainda atingem mais de uma camada. |
| **Gerenciamento de Dados** | **Frequentemente acoplado:** os dados de teste costumam ficar fixos (*hardcoded*) no corpo dos scripts. | **Separado:** o `TEST` seleciona os dados a partir de datasets com contratos documentados; cada variação de dados ainda tem custo (ADR-004). |
| **Estabilidade (Flakiness)** | **Frequentemente difícil de diagnosticar:** quando esperas, seletores e asserções ficam misturados, a causa de uma falha é difícil de localizar. | **Mais fácil de classificar:** a sincronização técnica (`POM`) é separada das asserções funcionais (`FLOW`). Isso não elimina a intermitência (ADR-007). |
| **Filosofia de Design** | **Frequentemente empírica:** pode priorizar a entrega inicial de scripts individuais em detrimento da consistência arquitetural de longo prazo. | **Orientada à arquitetura:** baseada na separação de responsabilidades e em decisões documentadas (ADRs); inspirada na Clean Architecture, sem declarar conformidade com ela (ADR-002). |

### 11.2 O Impacto na Curva de Custos do Ciclo de Vida (SDLC)

Ao longo do tempo, espera-se que as diferenças entre as duas abordagens apareçam no custo de manutenção e na velocidade de entrega:

1. **Em suítes não estruturadas baseadas em scripts:** o custo de manutenção tende a crescer com a duplicação. As equipes podem chegar a um ponto em que a maior parte do esforço vai para corrigir scripts quebrados, e não para ampliar a cobertura.
2. **Na automação baseada em LKDF:** o investimento inicial em design e estruturação (*scaffolding*) tem o objetivo de tornar o custo de evolução mais previsível. Adicionar variações de teste passa a ser principalmente uma atividade de dados, embora os dados ainda tenham custo (ADR-004), o que pode liberar os engenheiros para trabalhos de maior valor. Esses são efeitos esperados; sua ocorrência precisa ser medida (Seção 13.3).

---

## 12. Limitações, Contrapartidas e Desafios de Implementação

Nenhuma arquitetura de software é uma solução universal (*silver bullet*); toda escolha arquitetural envolve *trade-offs*. Para que o LKDF entregue os benefícios pretendidos, como manutenção mais previsível e mudanças localizadas, a organização precisa conhecer suas limitações e os desafios operacionais de sua adoção.

### 12.1 Curva de Aprendizagem Inicial Elevada

A automação baseada em scripts tem uma barreira de entrada baixa, o que permite que iniciantes ou analistas de testes manuais escrevam automações funcionais rapidamente. O LKDF exige mais maturidade em engenharia de software.

* **Pré-requisitos técnicos:** os engenheiros precisam entender o design em camadas, a separação de responsabilidades e os limites e atribuições de cada camada, além dos padrões de projeto usados pela implementação (por exemplo, *Facade* ou *Adapter*). O LKDF não exige injeção de dependência nem inversão de controle; elas só são necessárias quando um projeto introduz explicitamente abstrações entre `FLOW` e `POM` (ADR-002).
* **Impacto no onboarding:** o tempo de que um novo integrante precisa para entender as camadas e trabalhar dentro dos seus limites é maior do que em frameworks convencionais, o que pede mentoria estruturada e programação em par (*pair programming*).

### 12.2 Sobrecarga Inicial de Código (*Boilerplate Code*)

Para cenários muito simples, produtos em estágio inicial (MVPs) ou aplicações com ciclo de vida curto, o LKDF pode acrescentar uma sobrecarga de engenharia desproporcional.

* **Esforço mínimo de inicialização:** um único caso de teste simples exige arquivos ou módulos em quatro camadas (`TEST`, `SCENARIO`, `FLOW` e `POM`). Se a aplicação sob teste for pequena e raramente mudar, o custo de projetar e conectar essas camadas pode superar o benefício da separação.
* **Recomendação de aplicabilidade:** o LKDF é mais adequado a produtos de vida longa, sistemas críticos e suítes que devem crescer. Para automações descartáveis ou testes de vida muito curta, a sobrecarga pode não compensar.

### 12.3 Risco de Degradação por Declínio de Disciplina (Erosão Arquitetural)

O principal risco para uma arquitetura em camadas é a perda de disciplina técnica ao longo do tempo. Sob prazos apertados, as equipes podem estar mais propensas a contornar os limites do design, especialmente quando as regras arquiteturais não são revisadas de forma consistente.

* **Vazamento de conceitos:** engenheiros podem embutir asserções de negócio no `POM` "para ganhar tempo" ou colocar valores fixos (*hardcoded*) no `SCENARIO`.
* **Quebra das regras de dependência:** pequenas violações, como permitir que uma camada superior acesse diretamente primitivas técnicas ou fazer o `FLOW` de uma operação depender do `FLOW` de outra operação, reintroduzem o acoplamento que as camadas pretendem evitar e enfraquecem a localização de mudanças descrita na Seção 9.

### 12.4 Verificação das Regras Arquiteturais

Por causa do risco de erosão, as regras arquiteturais precisam ser verificadas. A verificação pode ser manual (revisão de código com base na matriz de responsabilidades e nas perguntas de revisão da Seção 7.2), automatizada ou combinada, conforme a linguagem, a estrutura e a maturidade do projeto (ADR-006). A automação é recomendável quando seu benefício justifica o custo de implementá-la e mantê-la; ela não é um requisito para aplicar o LKDF.

* **Verificações automatizadas:** ferramentas de análise estática de dependências, como o `import-linter` no ecossistema Python ou o ArchUnit no ecossistema Java, podem codificar parte das regras de camadas e ser executadas em um pipeline de CI. Quando um projeto adota uma delas, deve documentar a ferramenta, a versão, a configuração, as regras cobertas, o comando e sua integração efetiva com a CI (ADR-006, item 4).
* **Estado atual do repositório de referência:** as regras são verificadas por revisão; não há verificação estática de dependências nem bloqueio em CI configurados (veja o [README](README-pt.md), §4.2).

A existência de regras arquiteturais não mostra que elas são respeitadas. A arquitetura define responsabilidades e limites; a implementação e as evidências de sua verificação mostram até que ponto esses limites são mantidos.

---

## 13. Benefícios Esperados e Retorno sobre o Investimento

Os benefícios abaixo são efeitos esperados da arquitetura: hipóteses, não resultados medidos. Se eles ocorrem depende da implementação, do sistema sob teste, do ambiente, dos dados e da consistência com que os limites das camadas são mantidos (Seção 9.2). A Seção 13.3 lista indicadores que podem ser usados para medi-los (ADR-007).

### 13.1 Benefícios Técnicos e Operacionais

* **Diagnóstico mais fácil da instabilidade:** separar a sincronização técnica (`POM`) das asserções funcionais (`FLOW`) tem o objetivo de facilitar a distinção entre falhas técnicas e funcionais e de reduzir algumas causas de instabilidade. Isso não elimina a intermitência (ADR-007, item 2).
* **Reuso:** keywords de `FLOW` e jornadas são projetadas para serem reutilizadas por vários cenários, o que transforma parte da engenharia de testes de replicação em composição.
* **Esforço de manutenção:** quando um elemento visual muda, espera-se que a mudança se concentre no `POM`; quando uma regra de negócio muda, no `FLOW`. Mudanças nas operações que o `POM` expõe, ou em schemas, podem atingir mais de uma camada.
* **Migração de ferramenta:** quando o motor de automação muda (por exemplo, de Selenium para Playwright), espera-se que as quatro responsabilidades permaneçam reconhecíveis, e parte do investimento em dados, jornadas e lógica pode ser preservada. Implementações e interfaces ainda podem mudar em todas as camadas.

### 13.2 Impacto no Negócio e Retorno sobre o Investimento (ROI)

* **Custo Total de Propriedade (TCO):** espera-se que a menor duplicação e as mudanças mais localizadas reduzam o custo de manutenção a longo prazo, em comparação com uma suíte não estruturada. O tamanho de qualquer redução depende do contexto e precisa ser medido.
* **Velocidade de entrega:** pipelines mais confiáveis podem reduzir atrasos causados por instabilidade da automação. A estabilidade dos pipelines também depende de causas externas à arquitetura, como o ambiente e o sistema sob teste.
* **Capacidade da equipe:** engenheiros seniores podem se concentrar na evolução do `FLOW` e do `POM`, enquanto colaboradores com menos experiência em programação podem adicionar variações de dados dentro dos contratos de dataset documentados. Essas variações ainda precisam de revisão e manutenção (ADR-004).

### 13.3 Métricas para Medir os Benefícios Esperados

A matriz abaixo lista indicadores que podem fornecer evidências a favor ou contra cada benefício esperado. Ela não contém valores esperados: os resultados devem ser apresentados com seu contexto, baseline, período e limitações (ADR-007).

| Benefício Esperado | Indicador | Método ou Fonte de Medição |
| --- | --- | --- |
| Menos falhas intermitentes | Taxa de instabilidade: reexecuções necessárias / execuções totais, com uma definição operacional de instabilidade | Histórico de execuções da CI em um período definido |
| Diagnóstico e reparo mais rápidos | Tempo para diagnosticar e resolver falhas de automação | Registros de falhas e correções, da execução com falha até a correção |
| Menor esforço de manutenção | Esforço registrado por mudança no sistema sob teste | Registros de esforço por mudança |
| Impacto mais localizado das mudanças | Número de arquivos alterados por mudança, classificados por camada (indicador indireto de quanto uma mudança se espalha, não uma medida de esforço) | Histórico do controle de versão |
| Reuso em vez de duplicação | Reuso de keywords e adaptadores; quantidade de lógica duplicada | Análise estática da suíte |
| Crescimento mais rápido da cobertura | Tempo para adicionar um novo cenário e uma nova variação de dados | Registros de tempo por mudança |
| Melhor classificação das falhas | Taxa de falhas atribuídas, separadamente, a ambiente, dados, sincronização e produto | Registros de triagem das execuções com falha |

---

## 14. Referências Normativas e Bibliográficas

1. **ISO/IEC/IEEE 29148:2018** - *Systems and software engineering — Life cycle processes — Requirements engineering*. Organização Internacional de Normalização (ISO), Genebra, Suíça.
2. **ISO/IEC 25010:2023** - *Systems and software engineering — Systems and software Quality Requirements and Evaluation (SQuaRE) — Product quality model*. Organização Internacional de Normalização (ISO), Genebra, Suíça.
3. MARTIN, Robert C. **Clean Architecture: A Craftsman's Guide to Software Structure and Design**. Prentice Hall, 2017.
4. EVANS, Eric. **Domain-Driven Design: Tackling Complexity in the Heart of Software**. Addison-Wesley, 2003.
5. GAMMA, Erich; HELM, Richard; JOHNSON, Ralph; VLISSIDES, John. **Design Patterns: Elements of Reusable Object-Oriented Software**. Addison-Wesley, 1994.
6. INTERNATIONAL SOFTWARE TESTING QUALIFICATIONS BOARD (ISTQB). **Certified Tester Advanced Level – Test Automation Engineering Syllabus**. Versão 2.0, 3 de maio de 2024. ISTQB.
7. FOWLER, Martin. **Page Object**. 10 de setembro de 2013. Disponível em: <https://martinfowler.com/bliki/PageObject.html>.
8. DIJKSTRA, Edsger W. **On the role of scientific thought** (EWD 447). 30 de agosto de 1974. E. W. Dijkstra Archive. Disponível em: <https://www.cs.utexas.edu/~EWD/transcriptions/EWD04xx/EWD447.html>.

---

## 15. Conclusão Geral

O **Layered Keyword-Driven Framework (LKDF)** propõe tratar o código de teste com o mesmo rigor, os mesmos padrões de design e a mesma disciplina aplicados ao software de produção, e não como um subproduto volátil.

Ele estabelece limites explícitos entre dados (`TEST`), estrutura (`SCENARIO`), lógica (`FLOW`) e interação técnica (`POM`), com direção de dependência descendente entre as camadas e decisões arquiteturais documentadas (ADRs). Esses limites foram projetados para localizar o impacto das mudanças, apoiar o reuso e a rastreabilidade e tornar mais previsível o crescimento do esforço de manutenção.

Esses são benefícios esperados, não garantias. Sua realização depende da implementação, da consistência com que os limites são mantidos e verificados e do contexto de cada projeto. Somente a medição pode demonstrar se esses benefícios realmente ocorrem (Seção 13.3). A arquitetura define as responsabilidades e os limites; a implementação e as evidências de sua verificação mostram até que ponto esses limites são respeitados.

---

## 👤 Autor

**Eduardo Felizardo Cândido**  
Senior QA Automation Engineer | Software Architecture in Test Systems  
Designer do Framework LKDF
