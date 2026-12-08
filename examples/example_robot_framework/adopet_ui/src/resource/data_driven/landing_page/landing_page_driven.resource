*** Comments ***
    AdoPet landing page datasets, selected by the TEST layer (ADR-004: TEST selects and provides the data;
    FLOW only uses what it receives). Values confirmed against the live page on 2026-11-29.

    Dataset contracts (validated against src/resource/schema/landing_page/landing_page_schema.resource by every
    FLOW keyword that consumes the dataset)
    - landing_page_expected_content: welcome_title (str, required) and description (str, required) — the
      exact texts the welcome section must show.
    - landing_page_expected_links: visible link label (str) → href path (str), one entry per link the
      welcome section must offer; no more, no less.
    - landing_page_to_*: link_label (str, required) — the visible text of the link to click; expected_path
      (str, required) — the exact URL path the visitor must land on.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Variables ***
&{landing_page_expected_content}    welcome_title=Boas-vindas!
...    description=Adotar pode mudar uma vida. Que tal buscar seu novo melhor amigo hoje? Vem com a gente!

&{landing_page_expected_links}      Ver pets disponíveis para adoção=/home    Cadastrar=/cadastro    Fazer login=/login

&{landing_page_to_home}             link_label=Ver pets disponíveis para adoção    expected_path=/home
&{landing_page_to_login}            link_label=Fazer login                         expected_path=/login
&{landing_page_to_registration}     link_label=Cadastrar                           expected_path=/cadastro
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
