# QA independente

Em fluxo crítico, envie a regra, o ponto de entrada e dados fictícios a um revisor em contexto novo. Registre o esperado antes de mostrar o diff. Depois, envie diff e base verificável e confira a versão testada. Para regressões, procure observar a asserção falhar pela razão esperada na versão defeituosa e passar na corrigida. Teste persistência, concorrência e rollback quando o risco exigir. Informe evidências e limites.

## Registre cada etapa

1. Em contexto novo, limite a leitura à regra aprovada com fonte, ponto de entrada, papel, estado inicial, dados sintéticos e ambiente autorizado. Para cada caso, registre estado inicial, ação, resposta, resultado persistido, quando couber, e uma asserção que distingue um erro plausível. Dê um ID à expectativa. Resolva lacunas que dependam de regra antes de avançar.
2. Envie a expectativa registrada, o workspace, a condição inicial, a revisão, os hashes aplicáveis, o patch e o procedimento de teste. Verifique a identidade antes de executar. Preserve a implementação e diferencie falha de infraestrutura de falha do comportamento.
3. Registre ordem das etapas, ambiente, comando, saída sanitizada, caso, achados por ID e limitações de acesso. Se não houver como isolar as etapas, descreva a sequência efetivamente executada.
