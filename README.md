# agent-toolkit

Hub privado com [26 skills](catalog.json) para Codex e Claude Code. São 25 em seis kits e uma opção de n8n no contexto MrStock.

## Instale ou atualize em um projeto

1. Abra o PowerShell 7.2+ na raiz do hub. Use o caminho absoluto de um projeto existente.
2. Rode a simulação. Veja quais skills entram e se há arquivos locais ou homônimos bloqueando o plano.
3. Se o plano estiver correto, rode com `-Apply`, leia o plano e digite `APLICAR`. Feche antes as ferramentas que possam editar o destino.
4. Abra um chat novo no cliente. Teste `$search-first` no Codex ou `/search-first` no Claude Code.

```powershell
.\scripts\Sync-Hub.ps1 -Profile padrao-codex -TargetRoot 'C:/projetos/meu-projeto'
.\scripts\Sync-Hub.ps1 -Profile padrao-codex -TargetRoot 'C:/projetos/meu-projeto' -Apply
```

Para Claude Code, troque o perfil para `padrao-claude`. O destino é `.agents/skills` no Codex e `.claude/skills` no Claude Code. Ao editar uma skill no hub, repita `-Apply` em cada projeto. Cópias intactas são atualizadas, cópias iguais são mantidas e cópias editadas ou sem marcador são bloqueadas. A seleção de kits não remove skills instaladas anteriormente. O modo padrão é somente leitura. `-AsJson` facilita a inspeção do plano.

O script aplica pastas de skills e seus arquivos auxiliares. Os agentes propostos aparecem para consulta, sem cópia. O catálogo registra hashes das versões importadas. Cada marcador de destino registra o conteúdo efetivamente aplicado.

## Escolha os kits

Os perfis padrão selecionam o Núcleo. `-Kits` substitui a lista do perfil para aquela execução, por exemplo `-Kits nucleo,interface`. Use os mesmos kits na simulação e na aplicação.

| Nome no comando | Para quê |
|---|---|
| `nucleo` | Especificação, diagnóstico, busca de soluções e coordenação |
| `codigo` | Planejamento detalhado, implementação e revisão |
| `dados` | Migrações SQL, consultas e revisão defensiva |
| `interface` | Componentes, acessibilidade e movimento |
| `texto` | Edição e pesquisa |
| `documentos` | Word, PowerPoint, Excel e dashboards com o executável OfficeCLI |

O n8n só entra no plano com um perfil MrStock e `-IncludeContextItems`. URLs e identificadores operacionais ficam fora do hub.

## Resolva duplicatas

O plano mostra cada caminho conflitante. Para alterar perfis pessoais, primeiro confirme **qual arquivo será desligado**, **qual será seu substituto** e **quais projetos podem perder a cópia global**. Qualquer alteração requer aprovação.

No Codex, a configuração `[[skills.config]]` do arquivo `~/.codex/config.toml` permite desabilitar pelo `path` exato do `SKILL.md` com `enabled = false`. Isso muda o carregamento do cliente, enquanto o dry-run continua sinalizando colisões encontradas em disco. Para liberar uma projeção bloqueada pelo arquivo, revise o arquivamento da cópia fora das raízes de descoberta. Na CLI testada, duas homônimas habilitadas impediram que `$nome` selecionasse um corpo.

No Claude Code, a cópia pessoal tem precedência sobre a de projeto. Para trocar a versão, depois de aprovar o caminho, arquive a pasta pessoal específica fora de `~/.claude/skills`. Reinicie o cliente. [Skills no Codex](https://learn.chatgpt.com/docs/build-skills) · [Skills no Claude Code](https://code.claude.com/docs/en/skills#choose-where-skills-load)

## Preserve o hub

A fonte fica neste repositório local. Um espelho privado no GitHub depende da revisão do histórico, da confirmação do proprietário e da autorização para criar o remoto e publicar. [Revisão das quatro skills](docs/revisao-fidelidade.md)
