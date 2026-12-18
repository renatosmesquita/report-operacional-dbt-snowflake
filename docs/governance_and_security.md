# Governança de Dados, Data Management, MDM, LGPD, Privacidade e Segurança

Este documento mapeia como os pilares de **Governança de Dados**, **Data Management**, **Data Catalog**, **Data Lineage**, **Data Quality**, **MDM (Master Data Management)**, **LGPD**, **Data Privacy** e **Segurança de Dados** se conectam ao projeto **Report Operacional** — tanto no que **já está implementado/estruturado** no repositório quanto no que deve ser **evoluído em produção** (incluindo cenários em Snowflake, SQL Server ou serving layer em Aurora).

---

## 1. Visão Consolidada por Pilar

| Pilar | O que já existe no projeto / repositório | Como evolui em produção | Artefatos / Pontos de atenção |
| :--- | :--- | :--- | :--- |
| **Governança de Dados** | Papéis definidos (*Data Owner*, *Data Steward*, *Data Engineer*, *Analytics/BI*, *Líder Técnico*), ciclo de mudança via PR, SLOs e runbook de incidentes. | Comitê formal de métricas oficiais (evitando regras duplicadas em relatórios), aprovação do *Data Owner* para mudanças de cálculo e revisão periódica de acesso. | `docs/operating_model.md`, `docs/runbook.md`, `.github/PULL_REQUEST_TEMPLATE.md` |
| **Data Management** | Separação em camadas (`RAW`, `STG`, `INT`, `MART`, `SNAPSHOTS`), grãos explícitos (`fct_work_order` vs. `fct_daily_operational_kpis`), carga incremental com `merge` e janela parametrizada (`operational_lookback_days`). | Automação de ingestão com metadados de lote (`batch_id`, `ingested_at`, checksum, origem), política de retenção/arquivamento e gestão de OPEX/compute. | `dbt_project.yml`, `models/marts/fct_work_order.sql`, `data/README.md` |
| **Data Catalog** | Dicionário de dados de indicadores, definições de camadas, escopo e `dbt docs generate` (manifest/catalog gerados a partir de YAML e SQL). | Catálogo corporativo centralizado (ex.: Unity Catalog, Snowflake Horizon, Purview ou catálogo interno) com glossário de negócio, tags de sensibilidade e *Data Owners* por tabela/coluna. | `docs/data_dictionary.md`, `models/schema.yml`, `models/sources.yml` |
| **Data Lineage** | Linhagem automática de modelos e colunas via grafo do dbt (`source()` → `stg_*` → `int_*` → `fct_*/dim_*`) e `QUALIFY ROW_NUMBER()` com `source_updated_at` para rastrear desempate. | Linhagem ponta a ponta da origem operacional/ETL/Spark até o BI/Portal/Aurora, incluindo metadados de execução e rastreabilidade de reprocessamento. | `models/staging/stg_work_orders.sql`, `models/intermediate/int_work_order_metrics.sql` |
| **Data Quality** | Testes nativos (`not_null`, `unique`, `accepted_values`, `relationships`), testes singulares (taxas entre `0` e `1`; numerador ≤ denominador) e consulta de reconciliação. | Reconciliação automatizada `RAW → STG → FCT` e batimento contra fontes oficiais (`NUM`, `DEN`, `DESVIO`), alertas de *freshness*, volume e falhas no CI/CD. | `models/schema.yml`, `tests/assert_kpi_*.sql`, `analyses/reconciliation.sql` |
| **MDM (Master Data Management)** | Domínios de referência (`seed_geography`, `seed_service`), padronização (`UPPER(TRIM(...))`), dimensões conformadas (`dim_geography`, `dim_service`, `dim_date`) e SCD Tipo 2 (`snap_geography`). | Cadastro mestre único para regiões, áreas, tipos de serviço e equipes/técnicos, com regras de *survivorship*, tratamento de códigos legados/inativos e curadoria de *Data Steward*. | `seeds/seed_geography.csv`, `seeds/seed_service.csv`, `snapshots/snap_geography.sql` |
| **LGPD & Data Privacy** | Uso exclusivo de dados sintéticos no portfólio; separação entre fato detalhado por ordem (`fct_work_order`) e fato agregado diário (`fct_daily_operational_kpis`). | Minimização de dados, anonimização/pseudonimização de identificadores ligados a pessoas (ex.: `technician_id` ou dados de clientes/assinantes), retenção mínima e base legal/finalidade documentada. | `README.md`, `docs/project_scope.md`, `models/marts/fct_daily_operational_kpis.sql` |
| **Segurança de Dados** | Credenciais via variáveis de ambiente (`env_var`) e `profiles.yml.example`, `.gitignore` bloqueando segredos e arquivos locais, CI usando GitHub Secrets e schemas efêmeros. | *Least privilege* (RBAC) por camada/ambiente, *Row Access Policies* / *Dynamic Data Masking* (quando aplicável), criptografia em trânsito e repouso, auditoria de acessos e segregação DEV/CI/PROD. | `profiles.yml.example`, `.gitignore`, `.github/workflows/dbt-ci.yml`, `docs/ci-cd.md` |

---

## 2. Detalhamento Prático no Projeto

### Governança de Dados e Data Management
* **Centralização de regras:** Os indicadores operacionais (`completed_orders`, `scheduled_orders`, `on_time_orders`, `repeated_orders_30d`, `warranty_orders_30d` e suas respectivas taxas) são calculados no DW em vez de serem recalculados isoladamente em cada relatório ou planilha.
* **Controle de grão e reprocessamento:** O fato diário (`fct_daily_operational_kpis`) opera no grão `date_day + geography_code + service_code`, enquanto `fct_work_order` mantém o detalhe por ordem de serviço com `incremental_strategy='merge'` e janela `operational_lookback_days`, permitindo recomputação idempotente sem quebrar o histórico.

### Data Catalog e Data Lineage
* **Catálogo vivo no código:** Cada modelo, fonte e coluna relevante pode ser documentado em `models/schema.yml` e `models/sources.yml`, alimentando a documentação do dbt e servindo de base para um catálogo corporativo com *owner*, descrição de negócio e regra de cálculo.
* **Rastreabilidade de ponta a ponta:** O encadeamento `source('raw', 'raw_work_orders')` → `stg_work_orders` → `int_work_order_metrics` → `fct_work_order` → `fct_daily_operational_kpis` estabelece linhagem explícita. Em `stg_work_orders`, a ordenação por `source_updated_at desc` documenta qual versão da ordem prevaleceu em caso de duplicidade.

### Data Quality e Reconciliação
* **Prevenção de anomalias:** Além de `not_null`, `unique` e `relationships`, os testes singulares impedem taxas fora do intervalo `[0, 1]` ou numeradores maiores que o denominador (`completed_orders`).
* **Reconciliação operacional:** A lógica de batimento entre origem, estágios intermediários e marts herda a disciplina de conferência de totais e desvios (`NUM`, `DEN`, `DESVIO`), essencial para manter a confiança do negócio nos números publicados.

### MDM (Dados Mestres e Histórico)
* **Dimensões conformadas e histórico:** `dim_geography` e `dim_service` padronizam códigos e descrições consumidos pelos fatos, enquanto `snap_geography` demonstra o controle histórico de atributos cadastrais via *snapshot* (`strategy='check'`).
* **Evolução de MDM:** Em um ambiente corporativo real, atributos como `technician_id`, hierarquias de coordenação/área e catálogos de serviço devem vir de sistemas mestres ou processos curados, evitando cadastros soltos ou divergentes entre regionais.

### LGPD, Data Privacy e Segurança de Dados
* **Privacidade e minimização (LGPD):** Embora o domínio trate de ordens de serviço de campo e equipes técnicas, qualquer identificador vinculado a pessoa natural (como matrícula de técnico ou eventual dado de contato/endereço de cliente em sistemas de origem) deve seguir **minimização**, **finalidade específica**, **controle de acesso** e **prazo de retenção**. Sempre que possível, painéis gerenciais devem consumir tabelas agregadas (`fct_daily_operational_kpis`) em vez de expor dados granulares desnecessários.
* **Segurança em código, CI/CD e banco:** O repositório já evita credenciais hardcoded (`env_var` + `.gitignore` + GitHub Secrets). Em produção, deve-se reforçar **RBAC de menor privilégio** (por exemplo, roles distintas para ingestão/RAW, transformação/dbt, leitura analítica/BI e serving layer), criptografia, mascaramento de colunas sensíveis e trilha de auditoria.

---

## 3. Como Usar Isso no Portfólio e em Entrevistas
* **No repositório:** Salve este mapeamento em `docs/governance_and_security.md` e referencie-o no `README.md` para mostrar maturidade além do SQL.
* **Na entrevista:** Explique que **governança não é burocracia** — no projeto, ela aparece na prática em testes que bloqueiam KPI inconsistente, `merge` idempotente com lookback, snapshot de dimensão, segregação de schemas no CI e separação entre dado granular e agregado para BI e privacidade.
