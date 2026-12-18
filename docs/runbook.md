# Runbook — Report Operacional

## 1. Falha de conexão Snowflake

**Sintomas:** `dbt debug` falha, timeout ou erro de autenticação.

Ações:
1. Executar `dbt debug`.
2. Validar `SNOWFLAKE_ACCOUNT`, usuário, role, warehouse, database e schema.
3. Confirmar se a role tem `USAGE` no warehouse/database/schema e privilégios de criação no schema de destino.
4. Verificar disponibilidade e suspensão do warehouse.
5. Não inserir credenciais em logs, issues ou commits.

## 2. Falha de compilação

**Sintomas:** `dbt compile` falha.

Ações:
1. Ler o primeiro erro de compilação.
2. Executar `dbt deps`.
3. Validar nomes de modelos, `ref()` e `source()`.
4. Reexecutar `dbt compile`.
5. Corrigir no branch e submeter PR.

## 3. Teste de unicidade falhou

**Sintomas:** `unique` em `work_order_id` falha.

Ações:
1. Identificar chaves duplicadas na origem.
2. Comparar `source_updated_at` e regra de desempate.
3. Confirmar se a origem reutiliza IDs.
4. Corrigir deduplicação ou contrato de chave.
5. Não excluir registros sem evidência e aprovação do owner.

## 4. Divergência de KPI

**Sintomas:** portal diverge da fonte oficial.

Ações:
1. Congelar a publicação do indicador afetado, se a divergência ultrapassar tolerância acordada.
2. Comparar período, filtros, geografia, serviço e grão.
3. Reconciliar contagem de ordens RAW → STG → FCT.
4. Validar numerador, denominador, flags e janela de reincidência/garantia.
5. Registrar causa, impacto, decisão do owner e evidência.
6. Reprocessar o período afetado e homologar antes de republicar.

## 5. Reprocessamento

Para uma atualização incremental, o modelo `fct_work_order` usa `unique_key` e estratégia `merge`. A janela de lookback é configurada por `operational_lookback_days`.

Exemplo para ampliar temporariamente a janela:

```bash
dbt run --select fct_work_order --vars '{operational_lookback_days: 30}'
dbt run --select fct_daily_operational_kpis
dbt test
```

Como o agregado diário é materializado como tabela, a execução seguinte recalcula o conjunto integral do laboratório. Em produção, avaliar incrementalização do agregado com controle de partições e recomputação de dias afetados.

## 6. Rollback

- Reverter o commit ou promover a última versão aprovada.
- Restaurar a versão anterior dos modelos pelo pipeline de deployment.
- Não sobrescrever RAW.
- Reexecutar testes e reconciliação.
- Comunicar janela, impacto e versão restaurada.

## 7. Evidências mínimas do incidente

- ID do pipeline / commit;
- horário de início e detecção;
- modelos afetados;
- contagem por camada;
- teste que falhou;
- períodos e geografia afetados;
- decisão do Data Owner;
- ação corretiva e validação pós-correção.
