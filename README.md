# agent-toolkit

Hub privado de skills para projetos novos no Codex e no Claude Code. O [catálogo](catalog.json) registra 26 skills com suas origens e hashes. São 25 distribuídas em seis kits e uma opção de n8n no [contexto MrStock](profiles/contexts/mrstock.json).

## Comece pelo Núcleo

1. Abra o PowerShell 7.2+ na raiz do hub. Escolha um projeto existente e o perfil [Codex](profiles/padrao-codex.json) ou [Claude Code](profiles/padrao-claude.json).
2. Simule com o comando abaixo. Se houver bloqueios, confira os caminhos em `homonyms` e os estados em `entries`. A simulação não escreve no projeto.
3. Em um projeto novo com os quatro destinos ausentes, copie as pastas inteiras conforme o plano. Assim os arquivos de referência e licença acompanham as skills. Abra um novo chat no cliente, confira a lista de skills e experimente `$search-first` no Codex ou `/search-first` no Claude Code.

```powershell
$perfil = 'padrao-codex' # ou padrao-claude
$projeto = 'C:/projetos/meu-projeto'
$plano = .\scripts\Sync-Hub.ps1 -Profile $perfil -TargetRoot $projeto -AsJson | ConvertFrom-Json
$plano.entries | Select-Object id,source_status,destination_status,destination
$plano.homonyms
```

Para fazer **a primeira cópia manual**, revise o plano e rode o bloco abaixo no mesmo PowerShell. Use um projeto vazio, encerrando antes o cliente que possa alterar o destino. O marcador guarda os hashes originais e permite que o dry-run detecte alterações posteriores. Edite as fontes no hub.

```powershell
if ($plano.status -ne 'simulated' -or $plano.entries.Count -ne 4 -or
    @($plano.entries | Where-Object {
        $_.type -ne 'skill' -or $_.source_status -ne 'present' -or
        $_.destination_status -ne 'absent' -or (Test-Path -LiteralPath $_.destination)
    }).Count) { throw 'Revise o plano. Esta cópia exige os quatro destinos vazios.' }
foreach ($item in $plano.entries) {
    $ErrorActionPreference = 'Stop'
    $source = Split-Path -Parent $item.source
    $destination = New-Item -ItemType Directory -Path $item.destination
    Get-ChildItem -LiteralPath $source -Force | ForEach-Object {
        Copy-Item -LiteralPath $_.FullName -Destination $destination.FullName -Recurse
    }
    $files = @(Get-ChildItem -LiteralPath $source -Recurse -Force -File | ForEach-Object {
        @{
            path = [IO.Path]::GetRelativePath($source, $_.FullName).Replace('\','/')
            sha256 = (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash
        }
    })
    @{schema_version = 1; item_id = $item.id; files = $files} |
        ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $item.marker -Encoding utf8
}
```

## Escolha outros kits

Use os manifestos em [kits/](kits/) para montar um perfil por projeto. As skills universais ficam em `.agents/skills` no Codex ou `.claude/skills` no Claude Code. O OfficeCLI precisa do executável `officecli`. O n8n só entra em um perfil MrStock com `-IncludeContextItems`. A skill usa parâmetros fornecidos pelo ambiente autorizado. Os agentes do catálogo ainda estão propostos.

## Resolva cópias duplicadas

Antes de desligar qualquer cópia, registre o **arquivo antigo**, **qual pacote o substituirá** e **quais projetos perderão a cópia global**. Com a aprovação do usuário, no Codex inclua uma entrada por caminho em `~/.codex/config.toml` e reinicie o cliente. Use o caminho absoluto que apareceu em `homonyms`.

```toml
[[skills.config]]
path = "C:/Users/SEU-USUARIO/.agents/skills/SKILL-ANTIGA/SKILL.md"
enabled = false
```

A cópia desabilitada fica no disco. Projetos sem uma cópia local podem deixar de oferecer aquela skill. Na CLI testada, duas homônimas habilitadas impediram que `$nome` selecionasse qualquer um dos dois corpos.

No Claude Code, a skill pessoal tem precedência sobre a de projeto. Para substituir o corpo, após aprovação mova **a pasta pessoal específica** para um arquivo fora de `~/.claude/skills` e reinicie. Confira também se o nome vem de plugin ou de uma configuração gerenciada. `disable-model-invocation` controla invocação automática e preserva a chamada manual. [Skills no Codex](https://learn.chatgpt.com/docs/build-skills) · [Precedência no Claude Code](https://code.claude.com/docs/en/skills#choose-where-skills-load)
