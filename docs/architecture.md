# Arquitetura e decisões

## Fluxo lógico

1. Sistemas operacionais entregam arquivos ou dados via integração (ou processamento batch prévio em Spark/Python).
2. A ingestão grava os dados na camada `RAW` do Snowflake.
3. dbt padroniza e deduplica na camada `STG`.
4. `INT` aplica filtros de negócio e enriquece com dimensões de referência.
5. `MART` disponibiliza fatos e dimensões conformadas para consumo.
6. BI, portal gerencial ou *Serving Layer* relacional (Amazon Aurora / SQL Server) consome os modelos publicados.

## Arquitetura Híbrida de Consumo (Serving Layer)

Para cenários com alta concorrência de *Self-Service BI* e necessidade de **OPEX fixo e previsível**, os modelos finais publicados em `MART` (`dim_*`, `fct_daily_operational_kpis` e recorte recente de `fct_work_order`) podem ser sincronizados para uma camada de consumo relacional (como **Amazon Aurora** ou **SQL Server**), mantendo o processamento pesado desacoplado e evitando cobrança variável por consulta ad-hoc.

## Contratos de dados

- Identificador natural: `work_order_id`.
- Data de referência: `event_date`.
- Chave geográfica: `geography_code`.
- Chave de serviço: `service_code`.
- Flags operacionais devem ser 0/1.
- A origem deve disponibilizar timestamp de atualização (`source_updated_at`) para desempate de duplicidades.

## Grãos

| Modelo | Grão |
|---|---|
| `fct_work_order` | Uma linha por ordem de serviço concluída |
| `fct_daily_operational_kpis` | Uma linha por dia, geografia e serviço |

O agregado diário é derivado do detalhe. Para relatórios históricos, preservar o detalhe de origem e a versão das regras aplicadas é essencial para reprocessar indicadores.
