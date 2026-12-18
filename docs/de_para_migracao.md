# Matriz De → Para: Modernização do Report Operacional

Este documento mapeia a evolução da operação analítica legada (baseada em SQL Server, processos ETL distribuídos e distribuição multicanal) para a plataforma moderna em **Snowflake + dbt Core + GitHub Actions**.

## 1. Arquitetura e Fluxo de Dados

| Dimensão | DE (Operação Legada — SQL Server) | PARA (Modern Data Platform — Snowflake + dbt) | Valor Agregado / Evolução |
| :--- | :--- | :--- | :--- |
| **Fontes e Ingestão** | Coleta manual/agendada de bases operacionais, CSV, XLS e FTP. | Camada `RAW` imutável no Snowflake (simulada via `dbt seed` em `seeds/raw_work_orders.csv` e preparada para Snowpipe/Airflow/ADF). | Separação clara entre aterrissagem bruta (sem regras) e transformação, preservando auditoria da origem. |
| **Staging** | Staging Area relacional no SQL Server para limpeza inicial. | Schema `STG` (`models/staging/`) materializado como *views* com tipagem segura (`try_to_*`) e deduplicação via `QUALIFY ROW_NUMBER()`. | Padronização idempotente e eliminação de duplicidades por `work_order_id` usando `source_updated_at`. |
| **Regras de Negócio** | 60 processos ETL aplicando métricas e regras em 51 bases de indicadores. | Camada `INT` (`int_work_order_metrics`) e `MART` (`fct_work_order`, `fct_daily_operational_kpis`) versionadas em SQL/dbt. | Regras centralizadas em código (Git), com linhagem automática (*DAG*) e sem lógica espalhada em planilhas. |
| **Data Warehouse** | DW on-premise alimentando relatórios e portais. | Modelo Estrela (`dim_date`, `dim_geography`, `dim_service`, `fct_work_order`, `fct_daily_operational_kpis`) + `snap_geography` (SCD Tipo 2). | Separação explícita de grão (ordem individual vs. agregado diário), evitando soma incorreta de percentuais. |
| **Consumo / Saídas** | Portal (24 relatórios), E-mail (12), Telegram (28) e painéis Intraday. | Contrato analítico publicado na camada `MART` pronto para BI (Power BI/Looker), Portal ou Serving Layer (Aurora/SQL Server). | Fonte única da verdade (*Single Source of Truth*) para todos os canais de distribuição. |

## 2. Domínio, Métricas e Programas Operacionais

| Conceito na Operação | Equivalente no Projeto Snowflake + dbt | Como foi modelado no Portfólio |
| :--- | :--- | :--- |
| **Segmentos / Famílias** (Voz, Banda Larga, DTH, Fibra, Dados) | `dim_service` (`seeds/seed_service.csv` → `stg_service` → `dim_service`) | Estruturado com `service_code`, `service_name` e `service_family` (`VOZ`, `DADOS`, `FIBRA`), extensível para DTH/TUP. |
| **Estrutura Regional** (UF, Regional, Coordenador de Área) | `dim_geography` + `snap_geography` (`seed_geography.csv`) | Hierarquia de `state_code`, `geography_code` e `area_code`, com histórico de mudanças rastreado via `dbt snapshot`. |
| **Equipe de Campo** (Técnico, Cabista, Matrícula) | Atributo `technician_id` em `stg_work_orders` e `fct_work_order` | Mantido no grão da ordem de serviço para suportar rankings (*Liga dos Campeões*) e monitorias (*Qualidade em Foco*). |
| **Volume / Produtividade** (Numerador / Denominador) | `completed_orders` e `scheduled_orders` | Contagem e soma explícitas de numeradores e denominadores antes de qualquer cálculo de razão. |
| **Eficácia Reparo / Instalação / Prazo** | `on_time_orders` e `on_time_rate` | Calculado como `on_time_orders / nullif(completed_orders, 0)` no fato agregado diário. |
| **Repetida 30 dias** (`% Repetida 30 dias`) | `repeated_orders_30d` e `repeat_rate_30d` | Flag binária no detalhe (`fct_work_order`) agregada por data, geografia e serviço (`fct_daily_operational_kpis`). |
| **Garantia 30 dias** (`% Garantia 30 dias`) | `warranty_orders_30d` e `warranty_rate_30d` | Mesma estrutura auditável: flag no nível da ordem e taxa recalculada no grão analítico. |
| **Cumprimento de Agendamento** | `scheduled_flag` → `scheduled_orders` | Base para indicadores de aderência de agenda por serviço e localidade. |

## 3. Governança, Qualidade e Operação

| Prática na Operação Original | Implementação no Repositório dbt + Snowflake | Artefatos no Projeto |
| :--- | :--- | :--- |
| **Validação de Indicadores** — batimento diário de `NUM`, `DEN` e `DESVIO` contra fontes oficiais | Testes automatizados de integridade e reconciliação em cada *build* | `tests/assert_kpi_rates_between_zero_and_one.sql`, `tests/assert_kpi_numerators_not_above_denominator.sql` e `analyses/reconciliation.sql`. |
| **Gestão de 9 HCs e 60 ETLs** com demandas de alteração e manutenção | Modelo operacional formal com papéis (*Data Owner*, *Steward*, *Engineer*), ciclo de mudança e revisão via PR | `docs/operating_model.md`, `CONTRIBUTING.md` e `.github/PULL_REQUEST_TEMPLATE.md`. |
| **Tratamento de falhas de carga e divergências** | Runbook estruturado com diagnóstico, reprocessamento incremental parametrizado (`operational_lookback_days`) e rollback | `docs/runbook.md` e `.github/ISSUE_TEMPLATE/bug_report.md`. |
| **Atualização manual/rotineira de relatórios** | Integração Contínua (CI) automatizada com schemas efêmeros por execução | `.github/workflows/dbt-ci.yml` executando `dbt debug`, `dbt deps`, `dbt seed` e `dbt build`. |
