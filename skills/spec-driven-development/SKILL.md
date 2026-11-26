---
name: spec-driven-development
description: Defina critérios de aceite observáveis para mudanças de comportamento, regras ou contratos. Em ajustes simples, use um critério breve e amplie a especificação conforme o risco.
---

# Especificação proporcional

- **Ajuste rotineiro:** descreva um critério breve e a checagem pertinente.
- **Mudança de comportamento:** registre objetivo, regra, entradas, resultado, limites, exemplo e verificação observável. Inclua o contrato se houver consumidores dependentes.
- **Mudança crítica:** especifique antes de editar. Registre pré-condições, riscos, permissões, persistência, falhas e casos de borda. Defina evidência executável, ambiente autorizado e revisão independente.

Leia o pedido, as regras aprovadas e o código. Diferencie requisitos, comportamento demonstrado e premissas. Use perguntas sobre dados, UX, permissões e aceite para identificar decisões em aberto. Consulte o usuário quando a resposta mudar o objetivo, a regra, a direção visual, o escopo ou a autorização.

Se um termo de domínio tiver mais de um sentido no pedido, no glossário ou no código, exponha a diferença com um exemplo de fronteira. Confirme a definição que determina o comportamento e reutilize-a nos critérios. Em decisões que vinculam várias camadas, registre qual contrato cada decisão estabelece e que divergência ela evita.

Divida o trabalho por entregas verificáveis e explicite dependências. Use metodo-fundido quando houver coordenação entre camadas ou revisão independente. Para fluxo crítico, derive os resultados esperados antes de enviar o diff ao QA. Registre os testes realmente executados. Nunca invente aprovação de requisito, consenso, participação de revisores ou resultado de teste. Marque como pendentes as decisões e verificações em aberto.

Exemplo: repetir uma requisição com a mesma chave de idempotência retorna a primeira resposta e mantém uma única operação registrada. Valide a resposta e o estado persistido em ambiente de testes.

Na especificação, diga quem pode ver ou executar a operação, o que deve persistir e o que ocorre quando a entrada é recusada. Registre divergências que afetam a entrega. Em modo coordenador, obtenha aceite do plano antes de delegar escrita.

Para cada incremento, identifique contrato entre camadas, responsável por arquivo, dependências, critério de saída e comando ou procedimento de verificação. Preserve alterações existentes. Commit, push, merge, deploy, escrita em banco e ações destrutivas exigem autorização da tarefa.
