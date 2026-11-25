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

## Detalhes de execução e handoff

- Resolva decisões rotineiras com as evidências disponíveis. Escale somente decisões de negócio, direção visual, escopo ou autorização que dependam do usuário. Em bugs, investigue a causa raiz. O mesmo responsável pode integrar várias camadas; os papéis de implementação e revisão dependem da tarefa.
- Registre os nomes anteriores e novos ao alterar contratos. Preserve a stack, os controles de acesso e os componentes definidos no projeto. Requisito documentado precisa de validação no código ou em execução.
- Em entrega técnica, registre base verificável, alterações preexistentes, arquivos novos, ignorados e não rastreados, renomes, hashes aplicáveis, procedimento de teste e pendências. Use relatório e patch quando o projeto os pedir. Para documentos, confira coerência, referências e integridade. Uma consulta conceitual se encerra com a resposta.
- O revisor confirma a versão e os caminhos examinados, preserva a implementação e registra achados por ID, gravidade, cenário, evidência e limites. O implementador verifica o achado, corrige o que procede ou explica a divergência. Preserve o histórico entre rodadas.
- Evite uma segunda implementação completa por padrão. Abra sessões adicionais, trabalhos pagos ou loops somente com autorização específica. Registre o handoff antes de trocar de sessão. Espelhamento externo também depende de autorização.
- Informe se a revisão ocorreu, qual é a próxima ação e se há decisão pendente. Se o projeto exigir um prompt copiável de handoff, inclua o contexto e o caminho da entrega.
