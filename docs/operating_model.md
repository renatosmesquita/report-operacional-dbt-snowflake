# Modelo operacional

## Papéis

- Data Owner: aprova conceito e regra do indicador.
- Data Steward: mantém dicionário, domínio e qualidade.
- Data Engineer: ingestão, transformação, testes e operação.
- Analytics/BI: camada semântica, visualização e distribuição.
- Líder técnico: priorização, revisão, padrões, incidentes e comunicação.

## Ciclo de mudança

1. Registrar demanda e impacto nos relatórios.
2. Confirmar definição, grão, numerador, denominador e fonte oficial.
3. Alterar SQL e testes junto com a regra.
4. Abrir Pull Request com evidência de compilação e testes.
5. Homologar com usuário-chave.
6. Promover para produção com plano de rollback.
7. Monitorar volume, freshness, duração e reconciliação.

## SLOs de referência para o laboratório

- Disponibilidade do dataset diário até horário acordado com negócio.
- 100% de unicidade da chave de ordem.
- 100% de integridade referencial nas dimensões obrigatórias.
- Divergência de reconciliação investigada antes da publicação.
