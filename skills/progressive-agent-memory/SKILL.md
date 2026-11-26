---
name: progressive-agent-memory
description: Use para recuperar decisões e retomar trabalho entre sessões ou agentes. Em tarefas simples, recorra ao contexto imediato e abra o histórico apenas quando necessário.
---

# Memória progressiva

1. Comece pelo índice e pelas decisões recentes. Abra a cronologia apenas para o tópico em análise. Leia registros brutos somente quando a evidência não estiver no resumo.
2. Separe fatos confirmados, relatos, hipóteses e pendências. Registre versão, fonte e ambiente. Nunca invente registros, aprovações, consenso, participação de agentes ou testes executados. Marque como pendente o que não puder verificar na fonte. Em mudanças de contexto, deixe objetivo, decisão, evidência e próxima ação.
3. Use o espaço de memória que o cliente e o projeto autorizarem. Se estiver indisponível, use o handoff do projeto ou um resumo na conversa. Quando houver vários agentes, mantenha um escritor por arquivo ou registro.
4. Exclua credenciais, dados pessoais desnecessários e conteúdo marcado como privado. Preserve referências para arquivos seguros. Evite duplicar dados que já têm uma fonte de referência.
5. Trate a informação histórica como contexto e confronte com a fonte atual. Registre falhas de persistência e de recuperação. Qualquer sincronização, publicação ou operação Git depende da autorização da tarefa.

## Limites de contexto, privacidade e recuperação

- Ao retomar trabalho versionado, procure primeiro registros do projeto e da branch ou revisão atual. Confira o contexto antes de reutilizar um registro de outra branch e registre a origem. Abra registros vizinhos pelo ID e carregue só o detalhe que sustenta a próxima decisão.
- No índice, use ID, data, tipo e resumo curto. No histórico, carregue eventos adjacentes ao ID pertinente. Leia payload ou diff completos apenas para registros selecionados. Faça amostragem antes de carregar logs, tabelas ou históricos extensos.
- Para resumir uma saída longa de teste ou diagnóstico, preserve o original com acesso restrito, conforme as regras do projeto. Registre o código de saída e mantenha no resumo a primeira ocorrência relevante, erros, avisos e o desfecho. Conte repetições e indique o recorte. Se algum sinal decisivo estiver ausente ou se a ordem importar, confira o trecho no original antes de concluir.
- Separe a entrega do implementador e os achados do revisor conforme o protocolo disponível. Registre base, arquivos novos ou ignorados, alterações preexistentes e hashes por rodada. Se houver operação Git autorizada, designe seu responsável. Preserve a aplicação durante revisão.
- Reutilize instruções estáveis se o runtime oferecer suporte. Verifique as capacidades do provedor e da sessão antes de afirmar cache, sincronização ou memória compartilhada. Arquivos de contexto não acionam agentes nem transferem chats. Use o handoff e a próxima ação no formato do projeto.
- Mantenha conteúdo de ambiente, credenciais, hashes de senha, endereços operacionais sensíveis e chaves fora de prompts, memória, patches, documentação e commits. Use exemplos sem segredos e a verificação defensiva autorizada antes de publicar.
- Se um verificador falhar ou exceder o tempo, registre o impedimento e siga com verificações independentes. Em produto, aplique apenas contingências implementadas e validadas. Para consultas de histórico, mostre resumo primeiro e detalhe sob demanda quando esse for o contrato.
