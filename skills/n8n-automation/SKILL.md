---
name: n8n-automation
description: Orienta leitura e manutenção autorizada de workflows n8n.
---

# Operação n8n no contexto opcional do projeto

1. Identifique instância, ambiente e workflow pela ferramenta autorizada ou pelo usuário. Resolva URLs e IDs a partir da configuração externa ao hub.
2. Inspecione o contrato do gatilho, autenticação, campos do payload e saídas. Para exemplos, use valores fictícios e uma fixture de teste.
3. Confirme efeitos externos, idempotência, retentativas e recuperação. Execute ou altere um workflow apenas no ambiente e escopo autorizados.
4. Registre tipos de eventos, status, evidência e pendências sem incluir URLs de webhook, IDs operacionais, credenciais ou caminhos de sessão.
