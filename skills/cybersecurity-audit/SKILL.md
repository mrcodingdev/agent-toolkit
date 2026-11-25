---
name: cybersecurity-audit
description: Use em revisões defensivas de autorização, dependências, dados e segredos. Limite a revisão ao escopo e ao risco da mudança.
---

# Revisão defensiva de segurança

1. Delimite componentes, papéis e dados sensíveis. Siga os fluxos normais pelo código e identifique limites de confiança.
2. Confira autorização no servidor, isolamento entre usuários, sessão, validação de entrada e dados devolvidos. Revise permissões padrão, cookies, cabeçalhos e tratamento seguro de erros.
3. Verifique versões e dependências contra avisos oficiais. Procure padrões de segredos localmente e reporte somente arquivo, linha e tipo. Use valores fictícios nas provas de controle.
4. Revise parâmetros de implantação, registro de eventos e recuperação conforme o risco. Registre o ambiente e se a evidência é estática ou de teste autorizado.
5. Entregue achados com impacto, caminho, evidência e mitigação. A verificação dinâmica deve usar testes defensivos dos contratos da aplicação em ambiente autorizado. Nunca invente achados, aprovação, consenso, participação de revisores ou testes executados. Marque como pendente o que não puder verificar.

## Checklist defensivo antes de commit ou deploy

- Confirme fontes autorizadas de configuração, ausência de segredos no código e exclusão de arquivos de ambiente do versionamento e da raiz pública. Verifique o histórico quando autorizado. Se encontrar um segredo, reporte de forma sanitizada e suspenda a publicação até a correção.
- Revise CORS e cabeçalhos aplicáveis ao serviço, como CSP, proteção contra enquadramento e sniffing de MIME, e política de referenciador. Verifique menor privilégio em rotas, arquivos e integrações.
- Confirme parametrização de consultas SQL e escape de saída adequado ao contexto. Confira proteção CSRF nas operações que mudam estado quando a autenticação depende de cookies. Revise a proteção contra acesso a registros de terceiros e a aplicação de RBAC no servidor.
- Revise hash de senhas segundo a política da stack, flags de cookies, renovação de sessão depois da autenticação, reautenticação em mudanças de credenciais e invalidação da sessão no logout.
- Use testes dos controles com dados fictícios: confira que sessões ausentes ou papéis sem acesso recebem a rejeição prevista e que valores fora do esquema são recusados. Verifique as versões realmente instaladas contra os avisos oficiais.
