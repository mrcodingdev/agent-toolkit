---
name: spec-driven-development
description: Especifica regras conforme o risco e define o aceite observável.
---

# Especificação proporcional

- **Ajuste rotineiro:** descreva um critério breve e a checagem pertinente.
- **Mudança de comportamento:** registre objetivo, regra, entradas, resultado, limites, exemplo e verificação observável. Inclua o contrato se houver consumidores dependentes.
- **Mudança crítica:** especifique antes de editar. Registre pré-condições, riscos, permissões, persistência, falhas e casos de borda. Defina evidência executável, ambiente autorizado e revisão independente.

Leia o pedido, as regras aprovadas e o código. Diferencie requisitos, comportamento demonstrado e premissas. Use perguntas sobre dados, UX, permissões e aceite para identificar decisões em aberto. Consulte o usuário quando a resposta mudar o objetivo, a regra, a direção visual, o escopo ou a autorização.

Divida o trabalho por entregas verificáveis e explicite dependências. Use metodo-fundido quando houver coordenação entre camadas ou revisão independente. Para fluxo crítico, derive os resultados esperados antes de enviar o diff ao QA. Registre testes executados e pendências.

Exemplo: repetir uma requisição com a mesma chave de idempotência retorna a primeira resposta e mantém uma única operação registrada. Valide a resposta e o estado persistido em ambiente de testes.
