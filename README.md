# agent-toolkit

Hub de skills e agentes para projetos futuros no Codex e no Claude Code. O índice começa pelos perfis padrão. O MrStock permanece como fonte histórica e contexto opcional.

## Perfis para começar

| Perfil | Quando usar |
|---|---|
| [Padrão Codex](profiles/padrao-codex.json) | Um projeto novo no Codex |
| [Padrão Claude Code](profiles/padrao-claude.json) | Um projeto novo no Claude Code |
| [MrStock Codex](profiles/mrstock-codex.json) e [MrStock Claude Code](profiles/mrstock-claude.json) | Consulta ao projeto concluído, com os recursos do [contexto MrStock](profiles/contexts/mrstock.json) selecionados explicitamente |

Cada perfil escolhe os kits e o adaptador. Os perfis padrão começam pelo Núcleo. Os perfis MrStock usam o mesmo Núcleo e apresentam referências específicas do ERP no plano. Os recursos do contexto ficam disponíveis para consulta e não são projetados no destino pelo dry-run.

## Kits

| Kit | Quando usar | Skills |
|---|---|---:|
| [Núcleo](kits/nucleo.json) | Esclarecer requisitos, diagnosticar falhas, buscar soluções e coordenar mudanças | 4 |
| [Código e revisão](kits/codigo-e-revisao.json) | Planejamento, implementação em etapas e revisão | 7 |
| [Dados, segurança e integrações](kits/dados-seguranca-integracoes.json) | Controles defensivos, SQL e desempenho | 3 |
| [Interface e design](kits/interface-e-design.json) | Telas, componentes, acessibilidade e movimento | 4 |
| [Texto e pesquisa](kits/texto-e-pesquisa.json) | Revisão editorial e consulta a fontes primárias | 2 |
| [Documentos e apresentações](kits/documentos-e-apresentacoes.json) | Documentos, apresentações, planilhas e painéis | 5 |

O kit de texto também referencia o agente `docs-researcher`. O [catálogo](catalog.json) registra **26 skills e quatro agentes propostos**. Cada entrada traz procedência, hashes das candidatas e o campo `portability` com a adaptação necessária para uso em projetos diferentes, quando identificada. A descrição do kit define quando faz sentido selecioná-lo. Ferramentas externas continuam vinculadas ao trabalho e à stack do projeto em uso.

## Como ler os manifestos

- Um kit declara `id`, `purpose`, `when_to_use`, `activation`, `items` e `dependencies`. `default-in-profile` indica a composição prevista do perfil. `on-demand` indica seleção por tarefa.
- Um perfil descreve os kits e o adaptador. Para simular outro conjunto, adicione os IDs dos kits a um perfil do hub.
- Uma dependência `required` entre skills ou agentes entra automaticamente no plano. `conditional` descreve o cenário em que outro item é necessário. `reference` documenta uma leitura ou um encaminhamento. Recursos do projeto são descritos por capacidade, e os recursos internos são relativos à pasta da skill.
- `legacy_candidates` aponta para as cópias registradas no manifesto da Fase 1. `upstream_commit` identifica a revisão da fonte externa quando comprovada. `indeterminado` indica que a evidência disponível não fixa esse valor.
- `proposed` é uma entrada de planejamento. O estado `imported` indica conteúdo no hub. O Grupo A reúne 12 skills; as demais skills e os agentes continuam em revisão.

## Simulação

Execute com PowerShell 7.2 ou superior a partir da raiz deste repositório. Substitua `C:\projetos\meu-projeto` pela raiz absoluta de um projeto existente. O dry-run inspeciona as raízes pessoais do adaptador. `-AdditionalSkillRoot` acrescenta outra raiz à inspeção.

```powershell
.\scripts\Sync-Hub.ps1 -Profile padrao-codex -TargetRoot 'C:\projetos\meu-projeto' -AsJson
.\scripts\Sync-Hub.ps1 -Profile padrao-claude -TargetRoot 'C:\projetos\meu-projeto'
```

O script tem apenas modo de leitura. `planned_missing` indica uma origem ainda sem conteúdo. O código de saída `0` indica simulação concluída, `1` indica conflito e `2` indica entrada ou configuração inválida. Nos perfis com um contexto opt-in, `project_resources` lista os vínculos do projeto apenas para os itens selecionados.

### Destinos e marcação

| Cliente | Skills do projeto | Agentes do projeto | Invocação só pelo usuário, prevista |
|---|---|---|---|
| [Codex](adapters/codex.json) | `.agents/skills/<id>/SKILL.md` | `.codex/agents/<id>.toml` | `policy.allow_implicit_invocation: false` em `agents/openai.yaml` |
| [Claude Code](adapters/claude-code.json) | `.claude/skills/<id>/SKILL.md` | `.claude/agents/<id>.md` | `disable-model-invocation: true` no frontmatter |

Uma futura geração deve incluir `.agent-toolkit.generated.json` em cada pasta de skill. Para um agente, o marcador fica ao lado do arquivo com o sufixo `.agent-toolkit.generated.json`. O marcador registra `schema_version`, `item_id` e `files` com o caminho relativo e o SHA-256 de cada arquivo. Alterações, arquivos extras ou ausentes, marcador incompatível, destino sem marcador e homônimos conflitantes bloqueiam o plano. O dry-run mostra o caminho do marcador previsto.

Os caminhos e a política de invocação dos adaptadores foram conferidos na documentação de cada cliente. [Codex skills](https://learn.chatgpt.com/docs/build-skills) · [Codex agentes](https://learn.chatgpt.com/docs/agent-configuration/subagents) · [Claude Code skills](https://code.claude.com/docs/en/skills) · [Claude Code agentes](https://code.claude.com/docs/en/sub-agents)

## Estado da entrega

O [relatório da Fase 2](docs/fase-2.md) mantém as medições da CLI, os conflitos encontrados e os testes. O TCC está concluído. A próxima decisão é aprovar a revisão das candidatas para uso universal.

## Grupo A

As cinco skills OfficeCLI dependem do executável `officecli`. O dry-run avisa se ele estiver ausente de um plano que o exige. Com a versão 1.0.163, verificamos parágrafo, quebra suave e tabulação no DOCX, e clonagem de linha, fórmula ajustada e estilo no XLSX.

Na CLI Codex 0.171.0-alpha.13.2, duas homônimas habilitadas fizeram `$nome` não anexar nenhum corpo, sem erro de ambiguidade. Para resolver um conflito, a configuração `[[skills.config]]` aceita `path` absoluto do SKILL.md antigo e `enabled = false`. A alteração de perfil é separada e requer autorização. Revalide a invocação na versão estável quando atualizar.

O n8n permanece opcional no contexto MrStock, pendente de higienização e fora dos kits universais. O checklist de acessibilidade entra com frontend após revisão do Grupo B.
