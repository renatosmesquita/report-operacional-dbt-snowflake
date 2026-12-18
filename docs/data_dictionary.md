# Dicionário de dados

## Indicadores

| Campo | Definição |
|---|---|
| `completed_orders` | Total de ordens concluídas |
| `scheduled_orders` | Ordens concluídas que tinham agendamento |
| `on_time_orders` | Ordens concluídas dentro do prazo |
| `repeated_orders_30d` | Ordens classificadas como reincidentes na janela de 30 dias |
| `warranty_orders_30d` | Ordens classificadas como garantia na janela de 30 dias |
| `on_time_rate` | `on_time_orders / completed_orders` |
| `repeat_rate_30d` | `repeated_orders_30d / completed_orders` |
| `warranty_rate_30d` | `warranty_orders_30d / completed_orders` |

## Observação de negócio

Os campos de reincidência e garantia são flags fornecidas pelo conjunto sintético. Em um cenário real, suas regras devem ser formalizadas com o negócio, incluindo evento de origem, janela temporal, exclusões, hierarquia de classificação e tratamento de reabertura.
