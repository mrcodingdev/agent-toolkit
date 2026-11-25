---
name: change-impact
description: Mapeia consumidores, dados, testes e rollback para uma mudança.
---

# Analisar o impacto de uma mudança

1. Defina o comportamento alterado, as restrições e o critério de aceite observável.
2. Siga pontos de entrada, dependências e consumidores no código. Inclua contratos, permissões, persistência, compatibilidade e rollback conforme o risco.
3. Registre arquivos e símbolos relevantes, testes de regressão e o que ainda depende de validação. Use o protocolo de entrega do projeto quando existir.
4. Compare o impacto previsto com o diff e os resultados dos testes. Informe diferenças e lacunas.

Use uma inspeção em leitura para mapear o impacto. Alterações e testes com efeitos externos seguem a autorização da tarefa.
