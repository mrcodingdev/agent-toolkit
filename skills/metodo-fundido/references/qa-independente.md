# QA independente

Use esta sequência em fluxos críticos. Para regressões, procure observar a asserção falhar pela razão esperada na versão defeituosa e passar na corrigida. Teste persistência, concorrência e rollback quando o risco exigir. Informe evidências e limites.

## Registre cada etapa

1. Em contexto novo, entregue ao revisor a regra aprovada com fonte, o ponto de entrada, o papel, o estado inicial, os dados sintéticos e o ambiente autorizado. Reserve o histórico da implementação, o parecer e o diff para depois. O revisor devolve a expectativa por caso com ID, estado inicial, ação, resposta, resultado persistido quando couber e uma asserção que distingue um erro plausível. Resolva lacunas da regra antes de avançar.
2. Registre a expectativa devolvida. Só depois envie o diff, a base verificável, o workspace, a condição inicial, a revisão, os hashes aplicáveis e o procedimento de teste. O revisor confere a versão antes de executar, preserva a implementação e diferencia falha de infraestrutura de falha de comportamento.
3. O revisor só executa testes e grava relatórios com ferramentas disponíveis de fato e dentro dos efeitos autorizados. Testes que escrevam em bancos ou serviços exigem autorização.
4. Registre a ordem efetiva das etapas, o ambiente, o comando, a saída sanitizada, o caso, os achados por ID e as limitações de acesso. Se não houver como isolar as etapas, descreva a sequência efetivamente executada.
