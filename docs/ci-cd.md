# CI/CD

O workflow de exemplo executa dbt contra um ambiente Snowflake de CI. Configure os secrets `SNOWFLAKE_ACCOUNT`, `SNOWFLAKE_USER`, `SNOWFLAKE_PASSWORD`, `SNOWFLAKE_ROLE`, `SNOWFLAKE_DATABASE` e `SNOWFLAKE_WAREHOUSE`.

A role deve poder criar objetos no schema CI. O schema é isolado por número de execução. Para produção, crie workflow separado, com environment protection, aprovação manual, credencial dedicada e política de retenção/limpeza de schemas efêmeros.

O pipeline usa `dbt seed` para carregar dados sintéticos de referência e `dbt build` para validar o grafo. Não configure deploy de produção diretamente no mesmo job de CI.
