---
name: database-migrations-sql-migrations
description: Planeja migrações consistentes, verificáveis e reversíveis.
---

# Migrações SQL

1. Confirme SGBD, versão, ferramenta de migração, volume, bloqueios e compatibilidade com leitores e escritores existentes.
2. Para uma mudança de contrato, considere adicionar a nova estrutura, migrar dados em lotes verificáveis, trocar consumidores e remover a anterior em etapa autorizada. Planeje retomada e idempotência para processos interrompidos.
3. Liste pré-condições, ordem de implantação, verificação de integridade e critérios de parada. Verifique se o DDL é transacional e como recuperar dados que uma reversão de schema não devolve.
4. Com dados fictícios ou autorizados, teste avanço, reexecução, concorrência relevante e recuperação. Registre estado antes e depois, recursos usados e impacto de locks.
5. Entregue comandos e condições de operação proporcionais à stack. Execute escrita em banco apenas no ambiente e no escopo autorizados.
