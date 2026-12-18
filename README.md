# Report Operacional — Modern Data Platform (Snowflake + dbt)

[![Portfolio Case Study](https://img.shields.io/badge/Portfolio-Case_Study_%26_Simulator-29B5E8?style=for-the-badge&logo=snowflake&logoColor=white)](docs/index.html)

Projeto de portfólio para modernização de uma operação de indicadores, relatórios e portal gerencial.

A solução parte de um cenário real de serviços de campo com múltiplas fontes operacionais, 426 indicadores diários, 60 processos ETL, 51 bases, validação contra fontes oficiais (`NUM`, `DEN`, `DESVIO`) e publicação gerencial. O desenho original contempla **Extração → Staging → Tratamento/Regras → Data Warehouse → KPIs, Dashboards e Relatórios**, modernizado aqui para uma arquitetura ELT versionada, testável e orientada a contrato.

> **Vitrine Interativa (GitHub Pages):** Após ativar o GitHub Pages apontando para a pasta `/docs`, a landing page interativa estará disponível diretamente via `docs/index.html` (com inspetor de camadas SQL/dbt, matriz *De → Para*, simulador de KPIs e pilares de governança).

## Objetivo

Demonstrar uma plataforma analítica moderna, versionada e testável, com:
- **Snowflake** como plataforma analítica (e portabilidade arquitetural para **SQL Server**, **Databricks** e serving layer em **Amazon Aurora**);
- **dbt Core** para transformação ELT, modelagem dimensional, documentação e testes;
- **GitHub Actions** para CI com schemas efêmeros isolados por execução;
- **Dados sintéticos reproduzíveis** via `dbt seed`;
- **Controles de qualidade, reconciliação, MDM, LGPD, FinOps (OPEX) e segurança**;
- **Runbooks** para incidentes, divergência de KPI e reprocessamento idempotente.

> Todo o domínio, nomes, registros e números de execução deste repositório são fictícios e sintéticos. O projeto não contém dados corporativos, pessoais ou operacionais reais.

## Arquitetura

```mermaid
flowchart LR
    A["Fontes operacionais<br/>CSV / ERP / sistemas"] --> B["Landing / RAW<br/>Snowflake"]
    B --> C["STAGING<br/>padronização e deduplicação"]
    C --> D["INTERMEDIATE<br/>regras e métricas"]
    D --> E["MARTS<br/>dimensões e fatos"]
    E --> F["Serving / Portal / Self-Service BI"]
    G["GitHub"] --> H["GitHub Actions<br/>dbt deps + build"]
    H --> I["Snowflake CI"]
    I --> C
```

### Camadas

| Camada | Responsabilidade | Exemplo |
|---|---|---|
| `RAW` | Persistência da origem, sem regra de negócio | `raw_work_orders` |
| `STAGING` | Tipagem segura (`try_to_*`), padronização e deduplicação (`QUALIFY ROW_NUMBER()`) | `stg_work_orders` |
| `INTERMEDIATE` | Regras reutilizáveis, filtros de status e enriquecimento dimensional | `int_work_order_metrics` |
| `MARTS` | Modelo dimensional Star Schema e KPIs publicados em dois grãos | `fct_work_order`, `fct_daily_operational_kpis` |
| `SNAPSHOTS` | Histórico SCD Tipo 2 de atributos cadastrais | `snap_geography` |

## Estrutura do repositório

```text
.
├── .github/
│   ├── ISSUE_TEMPLATE/bug_report.md
│   ├── PULL_REQUEST_TEMPLATE.md
│   └── workflows/dbt-ci.yml
├── analyses/
│   └── reconciliation.sql
├── data/
│   └── README.md
├── docs/
│   ├── index.html                    # Landing page interativa (GitHub Pages)
│   ├── architecture.md               # Decisões arquiteturais e Serving Layer (Aurora/SQL Server)
│   ├── de_para_migracao.md           # Matriz De -> Para (Legado SQL Server vs. Moderno)
│   ├── data_dictionary.md            # Dicionário de indicadores e regras
│   ├── governance_and_security.md    # Governança, Catalog, Lineage, Quality, MDM, LGPD e Segurança
│   ├── finops_opex.md                # Estratégia de OPEX, Compute, Self-Service BI e Portabilidade
│   ├── operating_model.md            # Papéis, ciclo de mudança e SLOs
│   ├── project_scope.md              # Escopo e hipóteses do laboratório
│   ├── ci-cd.md                      # Pipeline CI/CD
│   └── runbook.md                    # Runbook de incidentes e reprocessamento
├── macros/
│   └── generate_schema_name.sql
├── models/
│   ├── staging/
│   ├── intermediate/
│   ├── marts/
│   ├── sources.yml
│   └── schema.yml
├── seeds/
│   ├── raw_work_orders.csv
│   ├── seed_geography.csv
│   └── seed_service.csv
├── snapshots/
│   └── snap_geography.sql
├── tests/
│   ├── assert_kpi_numerators_not_above_denominator.sql
│   └── assert_kpi_rates_between_zero_and_one.sql
├── dbt_project.yml
├── packages.yml
├── profiles.yml.example
├── requirements.txt
└── Makefile
```

## Documentação e Vitrine do Projeto

- **[Landing Page Interativa (`docs/index.html`)](docs/index.html)** — Visão executiva e técnica pronta para GitHub Pages.
- **[Matriz De → Para (`docs/de_para_migracao.md`)](docs/de_para_migracao.md)** — Evolução da operação legada (60 ETLs / 426 KPIs) para a plataforma moderna.
- **[Governança, MDM, LGPD e Segurança (`docs/governance_and_security.md`)](docs/governance_and_security.md)** — Mapeamento de Data Governance, Data Management, Catalog, Lineage, Quality, MDM, Privacidade e Segurança.
- **[FinOps & Controle de OPEX (`docs/finops_opex.md`)](docs/finops_opex.md)** — Estratégias de compute, Self-Service BI e arquitetura híbrida com Serving Layer (Amazon Aurora / SQL Server).
- **[Arquitetura (`docs/architecture.md`)](docs/architecture.md)** e **[Runbook Operacional (`docs/runbook.md`)](docs/runbook.md)**.

## Configuração local

1. Crie e ative um ambiente virtual Python (`3.10+`).
2. Instale dependências:

```bash
pip install -r requirements.txt
```

3. Copie `profiles.yml.example` para `~/.dbt/profiles.yml` e configure as variáveis de ambiente (`SNOWFLAKE_ACCOUNT`, `SNOWFLAKE_USER`, `SNOWFLAKE_PASSWORD`, etc.). Nunca versione credenciais.
4. Valide conexão, carregue seeds e execute modelos e testes:

```bash
dbt debug
dbt deps
dbt seed
dbt build
```

## Modelo de dados

- `dim_date`: calendário analítico.
- `dim_geography`: regional e área operacional (com histórico rastreado em `snap_geography`).
- `dim_service`: família de serviço (`VOZ`, `DADOS`, `FIBRA`).
- `fct_work_order`: fato detalhado no grão de ordem de serviço concluída (`incremental` + `merge`).
- `fct_daily_operational_kpis`: fato agregado no grão `date_day + geography_code + service_code`.

## Autor

**Renato da Silva Mesquita** — Especialista em BI | Engenheiro de Dados | Arquiteto de Dados
