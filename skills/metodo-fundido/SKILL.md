---
name: metodo-fundido
description: Coordena mudanças complexas com especificação proporcional, contratos, entrega incremental e QA independente.
---

# Método Fundido

1. **Entenda e dimensione.** Leia as instruções do projeto e preserve o trabalho existente. Use a skill spec-driven-development para registrar objetivo, regra, limites e aceite conforme o risco. Se o usuário pedir modo coordenador, obtenha o aceite do plano antes de delegar escrita.
2. **Implemente por etapas.** Defina dependências e um escritor por arquivo. Especifique contratos entre camadas (entradas, saídas, tipos, permissões, consumidores e compatibilidade). Use [o roteiro de interface](references/frontend.md) quando houver mudança visual. Delegue apenas se permitido e útil.
3. **Valide e entregue.** Compare impacto previsto e diff. Execute o teste que comprova o aceite. Separe sintaxe, comportamento, integração, dados persistidos, concorrência e rollback conforme aplicável. No handoff, registre revisão-base, escopo, diff, evidências e pendências, no formato do projeto.
4. **Revise e corrija.** Para fluxo crítico, siga [o roteiro de QA independente](references/qa-independente.md). Cada achado recebe evidência, decisão e revalidação focada. Após três rodadas sem avanço ou com o mesmo impedimento, informe o impasse.
5. **Encerre.** Em tarefas longas, resuma objetivo, base, decisão, evidência e próxima ação nas transições de fase. Informe cobertura e limitações. Commits, publicação, banco e operações destrutivas seguem a autorização da tarefa. Use o formato de handoff solicitado pelo projeto.
