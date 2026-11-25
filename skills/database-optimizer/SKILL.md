---
name: database-optimizer
description: Analisa consultas, índices e planos de execução do SGBD em uso.
---

# Diagnóstico de desempenho SQL

1. Registre a consulta, SGBD e versão, índices, volume, seletividade e linha de base. Prefira carga e dados representativos. Proteja valores sensíveis nos exemplos.
2. Inspecione o plano de execução apropriado à versão. Algumas formas de EXPLAIN executam a consulta; confirme efeitos antes de usá-las.
3. Procure leituras excessivas, estimativas erradas, ordenação, joins e N+1. Compare opções de consulta ou índice e considere custo para escrita, disco e concorrência.
4. Meça antes e depois com a mesma carga. Verifique equivalência de resultados, casos de borda e regressões em consultas relacionadas.
5. Registre impacto, evidência e recuperação. Alteração de schema, carga e SQL com efeitos dependem da autorização aplicável.
