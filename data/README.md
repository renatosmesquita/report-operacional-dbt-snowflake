# Dados de demonstração

Os conjuntos sintéticos utilizados no laboratório estão versionados em `seeds/` (`raw_work_orders.csv`, `seed_geography.csv` e `seed_service.csv`) para carga inicial via `dbt seed` no schema `RAW`.

Em uma implantação real, a origem deve ser carregada em `RAW` por um processo de ingestão (Snowpipe, Airflow, ADF ou Spark batch) com metadados de lote, timestamp de chegada, nome do arquivo, checksum e identificador de execução.
