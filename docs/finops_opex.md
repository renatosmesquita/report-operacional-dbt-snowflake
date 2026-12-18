# Estratégia de FinOps, Controle de OPEX e Self-Service BI

Em plataformas analíticas baseadas em consumo (como Snowflake, Databricks ou BigQuery), o custo mensal (OPEX) é determinado principalmente pelo **dimensionamento de compute**, **estratégia de materialização** e **padrão de consulta do BI**. Este guia documenta como manter o projeto previsível e econômico em produção.

## 1. Alavancas de Redução de OPEX no Snowflake + dbt

| Alavanca FinOps | Ação Técnica | Impacto no OPEX |
| :--- | :--- | :--- |
| **Right-Sizing & Auto-Suspend** | Separar `WH_TRANSFORM_XS` (`X-Small`, `AUTO_SUSPEND = 60s`) para cargas dbt e `WH_BI_XS` dedicado para leitura analítica. | Elimina ociosidade de compute entre lotes. |
| **Incrementalidade (`merge`)** | `fct_work_order` utiliza `incremental_strategy='merge'` limitado a `operational_lookback_days`. Em grande escala, aplicar o mesmo padrão em `fct_daily_operational_kpis`. | Evita *full-refresh* diário de anos de histórico. |
| **Views nas Camadas Intermediárias** | `STG` e `INT` são materializados como `view`, sem duplicar storage nem gastar compute intermediário antes dos marts. | Reduz I/O e armazenamento redundante. |
| **Higiene de Schemas CI/DEV** | Remover schemas efêmeros `CI_${github.run_number}` após o pipeline e usar tabelas `TRANSIENT` em DEV/CI (sem 7 dias de *Fail-safe*). | Zera acúmulo de storage de testes automatizados. |
| **Resource Monitors & Query Tags** | Aplicar `RESOURCE MONITOR` com alertas em 75%/90% e bloqueio em 100%, além de `QUERY_TAG` por modelo dbt. | Previsibilidade orçamentária e *chargeback* por domínio. |

## 2. Compatibilidade com Self-Service BI

O projeto atende **Self-Service BI** (Power BI, Looker, Tableau) sem explosão de custos seguindo três regras:

1. **Consumo prioritário da camada agregada:** Painéis operacionais devem consultar `fct_daily_operational_kpis` + dimensões (`dim_*`), evitando varreduras repetitivas no detalhe (`fct_work_order`).
2. **Modo Import / Extract agendado:** Para exploração livre de dezenas de analistas ao longo do dia, atualizar o modelo semântico em janelas programadas evita disparos contínuos de compute.
3. **DirectQuery restrito e otimizado:** Usar consulta ao vivo apenas quando houver exigência real de atualização intradia, apoiado em clustering keys (`event_date`, `geography_code`).

## 3. Portabilidade Arquitetural & Serving Layer Previsível

Como toda a lógica está escrita em **dbt Core**, a mesma modelagem pode operar em diferentes perfis de orçamento:

- **Processamento Pesado Desacoplado (Spark / Python):** Transformações volumosas podem ocorrer em batch antes da carga, reduzindo o tempo de warehouse ativo.
- **Serving Layer em Amazon Aurora ou SQL Server:** Para públicos de consumo com alta concorrência e exploração ad-hoc intensa, a camada `MART` pode ser publicada em um banco relacional gerenciado (como **Amazon Aurora** com *Read Replicas* ou **SQL Server** com *Columnstore Indexes*), garantindo **OPEX fixo e previsível** independentemente de quantas queries os usuários executem.
