*** Comments ***
    Contracts of the landing-page datasets (ADR-004), validated by FLOW before use. The datasets themselves
    live in src/resource/data_driven/landing_page/landing_page_driven.resource.
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
*** Variables ***
${LANDING_PAGE_CONTENT_SCHEMA}            ${{ {'required': ['welcome_title', 'description'], 'types': {'welcome_title': str, 'description': str}, 'enums': {}} }}
${LANDING_PAGE_NAVIGATION_CASE_SCHEMA}    ${{ {'required': ['link_label', 'expected_path'], 'types': {'link_label': str, 'expected_path': str}, 'enums': {}} }}
${LANDING_PAGE_LINKS_SCHEMA}              ${{ {'key_type': str, 'value_type': str} }}
# ══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
