---
name: cybersecurity-audit
description: Orienta revisão defensiva de autorização, dependências, dados e segredos.
---

# Revisão defensiva de segurança

1. Delimite componentes, papéis e dados sensíveis. Siga os fluxos normais pelo código e identifique limites de confiança.
2. Confira autorização no servidor, isolamento entre usuários, sessão, validação de entrada e dados devolvidos. Revise permissões padrão, cookies, cabeçalhos e tratamento seguro de erros.
3. Verifique versões e dependências contra avisos oficiais. Procure padrões de segredos localmente e reporte somente arquivo, linha e tipo. Use valores fictícios nas provas de controle.
4. Revise parâmetros de implantação, registro de eventos e recuperação conforme o risco. Registre o ambiente e se a evidência é estática ou de teste autorizado.
5. Entregue achados com impacto, caminho, evidência e mitigação. A verificação dinâmica deve usar testes defensivos dos contratos da aplicação em ambiente autorizado.
