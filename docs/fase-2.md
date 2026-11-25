# Relatório da Fase 2

25/11/2026 · Repositório local `C:\projetos\agent-toolkit` · Perfis de projeto para Codex e Claude Code.

> Este relatório registra a medição e o inventário originais. O TCC foi concluído. A organização atual do hub usa perfis universais e trata o MrStock como contexto opcional.

## Entrega

- Git inicializado em `main`. O repositório está sem commits e sem remoto, conforme o limite desta fase.
- O [índice](../README.md) aponta para seis kits, dois perfis iniciais, dois adaptadores e o [dry-run do hub](../scripts/Sync-Hub.ps1).
- O [catálogo](../catalog.json) registra 26 skills e 4 agentes propostos. Os 53 SHA-256 de candidatas conferiram com os arquivos de origem e o manifesto da Fase 1. Cada perfil inicial seleciona somente o Núcleo de quatro skills.
- `skills/` e `agents/` contêm apenas `.gitkeep`. A escolha de variantes e a adaptação de conteúdo pertencem à revisão de candidatas. A origem ou o commit não comprovado é registrado como `indeterminado`.

## Referências cruzadas

Os 26 `SKILL.md` e `docs-researcher` passaram por leitura das referências explícitas e implícitas. O catálogo registra 132 dependências por item, incluindo as dos quatro agentes propostos. As modalidades são obrigatória, condicional e de referência. Recursos apontam para a pasta do item ou para a raiz do projeto.

| Decisão | Evidência e consequência |
|---|---|
| **Método Fundido** | `spec-driven-development` entra no fechamento obrigatório. `incremental-implementation` e `change-impact` são auxiliares conforme o risco. A cópia da raiz do MrStock traz `references/qa-independente.md` e `references/frontend-referencias.md`. O handoff e o catálogo Solid System são referências do projeto. |
| **OfficeCLI** | `officecli-academic-paper` requer `officecli-docx` e `officecli-data-dashboard` requer `officecli-xlsx`. As cinco skills dependem do binário `officecli`. O guia genérico `officecli` é referência opcional. A disponibilidade do executável foi vista em disco. Renderização ficou fora da simulação. |
| **docs-researcher** | A candidata é o TOML do Codex adaptado do ECC. A dependência é acesso a fontes oficiais e leitura da versão instalada. Encaminhar testes ao QA depende do cenário. A definição Markdown do Claude Code ainda será revisada. |
| **Referências compartilhadas** | Planejamento e implementação incremental apontam a `.agents/references/definition-of-done.md`. TDD e frontend citam `testing-patterns.md` e `accessibility-checklist.md` no mesmo diretório. Os três ficam fora dos diretórios individuais das skills. O destino merece revisão explícita para preservar esses vínculos nos dois clientes. |
| **Design e n8n** | `design-system` lista quatro entradas de slides ausentes no MrStock. A candidata `n8n-automation` contém endereços e identificadores operacionais e exige revisão antes da importação. O catálogo mantém somente a descrição da dependência. |

**Variantes encontradas nos caminhos registrados.** Raiz e cópia aninhada do MrStock divergem em `metodo-fundido`, `spec-driven-development`, `incremental-implementation`, `git-workflow-and-versioning` e `frontend-ui-engineering`. As cópias de `officecli-docx`, `officecli-xlsx` e `officecli-data-dashboard` divergem entre o projeto e os perfis pessoais. No kit de banca fica pendente a escolha entre OfficeCLI e as ferramentas nativas do Codex para os formatos sobrepostos. As versões candidatas ficam disponíveis para comparação.

## Validação do dry-run

| Cenário | Resultado observado |
|---|---|
| MrStock com perfil Codex e skills pessoais | Código `1`. Quatro destinos legados existentes sem marcador bloqueados. Onze homônimos de skills observados nos escopos consultados. |
| MrStock com perfil Claude e skills pessoais | Código `0`. Quatro destinos projetados ausentes. Zero homônimos das raízes consultadas. |
| Seis kits juntos em destinos de teste | Código `0` em ambos os adaptadores. Cada plano teve 27 itens, incluindo `docs-researcher`. Os diretórios de destino ficaram vazios. |
| Fechamento obrigatório | Um kit sintético que selecionava somente `officecli-data-dashboard` incluiu `officecli-xlsx`. |
| Arquivo alterado | Um alvo sem marcador bloqueou. Um marcador com SHA-256 correspondente foi aceito. Depois de editar a fixture, o script relatou `alterado: SKILL.md` e voltou a bloquear. Os hashes do destino ficaram iguais antes e depois da simulação. |
| Agentes homônimos | Fixtures Codex e Claude com nomes de arquivo diferentes e o mesmo `name` retornaram código `1`. |
| Caminhos e marcadores | Foram testados marcador com caminho inválido, junction, arquivos extras e ausentes e fechamento transitivo com ciclo. |

Os testes reais preservaram o conteúdo de 547 arquivos verificados em `.agents/` e `.codex/` do MrStock e nas raízes pessoais consultadas de Codex e Claude Code, incluindo o `config.toml` do Codex. A simulação verifica arquivos locais. O resultado não determina o que o cliente carregou em sessão.

## Medição no Codex instalado

CLI `0.171.0-alpha.13.2`, seleção GPT-6.2 Sol. A fixture temporária usou os nomes e descrições do MrStock com corpos fictícios. As 12 entradas pessoais permaneceram constantes. A sondagem montou o prompt de forma efêmera, com provedor em loopback e plugins, hooks, MCP e skills cloud desativados. `config.toml`, `installation_id` e `models_cache.json` mantiveram seus hashes.

| Cenário da fixture | Entradas no bloco | Caracteres | Bytes UTF-8 |
|---|---:|---:|---:|
| 39 skills automáticas mais 12 do ambiente | 51 | 22.305 | 22.448 |
| Núcleo de 4 automático, 35 explícitas e 12 do ambiente | 16 | 8.862 | 8.914 |

Queda de **13.443 caracteres (60,3%)** no bloco renderizado, com nomes e caminhos. Dentro da fixture, a soma das descrições próprias caiu de 12.248 para 955 caracteres. A renderização foi igual no orçamento padrão e com limite explícito de 10.000 tokens, sem truncamento ou omissão desses itens. Com limite artificial de 25 tokens, ficaram duas entradas sem descrição.

Duas skills homônimas apareceram com nomes iguais e caminhos distintos. Com `allow_implicit_invocation: false`, ambas saíram do catálogo automático. O diagnóstico de prompt, que antecede a execução do turno, não mostrou qual corpo seria selecionado ao digitar `$nome`. A resolução efetiva da menção, o catálogo da interface Desktop e o carregamento em Claude Code ainda precisam de teste em ambiente apropriado. [Código do diagnóstico na versão instalada](https://github.com/openai/codex/blob/rust-v0.171.0-alpha.13.2/codex-rs/core/src/prompt_debug.rs#L79-L101)

A Fase 2 termina na simulação e na entrega deste relatório. O remoto privado fica para autorização própria. A migração depende da revisão das candidatas e de nova aprovação.

## Ajuste de portabilidade

Os perfis padrão do Codex e do Claude Code usam o mesmo Núcleo de quatro skills e foram testados em uma pasta temporária vazia, com código de saída 0. O dry-run do Codex com os seis kits planejou 27 itens, incluindo o agente de pesquisa. Nenhum plano padrão trouxe recursos do contexto MrStock ou escreveu no destino.

O [contexto opcional do MrStock](../profiles/contexts/mrstock.json) guarda caminhos para referências de 17 itens, incluindo handoff, Solid System e recursos auxiliares. O dry-run só os lista quando o perfil seleciona esse contexto. Os dois perfis específicos foram retestados em leitura e preservaram os hashes dos 546 arquivos comparados. Um identificador de contexto inválido foi recusado antes de montar o plano.

As 26 skills e os quatro agentes têm destino universal no catálogo. A leitura das candidatas indicou 21 que ainda exigem generalização de texto, referências ou contratos. As demais ficaram sem vínculo de projeto identificado nesta leitura e ainda aguardam revisão de procedência e licença. Essas classificações se referem ao planejamento, com os diretórios de conteúdo ainda vazios.

Os 8.862 caracteres foram medidos no bloco da fixture em CLI, com nomes e caminhos. O fallback de 8.000 caracteres vale quando a janela do modelo é desconhecida. Nesta fixture, o orçamento padrão e o explícito de 10.000 tokens produziram o mesmo catálogo, sem cortes observados. Os 30.362 caracteres da Fase 0 somam descrições brutas e usam outro recorte. O teto exato de tokens no ensaio padrão e o catálogo do Desktop ficaram sem medição.
