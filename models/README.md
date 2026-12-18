# Modelagem

O modelo estrela publica dimensões conformadas de data, geografia e serviço. O fato detalhado mantém a ordem de serviço como unidade de auditoria. O fato diário é agregado no grão `date_day + geography_code + service_code`.

Não some percentuais diretamente. Recalcule a taxa a partir dos numeradores e denominadores no grão desejado.
