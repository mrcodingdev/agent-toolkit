#Requires -Version 7.2
<#
.SYNOPSIS
  Simula a projeção. Com -Apply, instala ou atualiza skills após confirmação.
.DESCRIPTION
  Uma pasta de skill gerenciada terá .agent-toolkit.generated.json no destino.
  Um agente gerenciado terá <arquivo do agente>.agent-toolkit.generated.json ao lado.
  Ambos os marcadores têm schema_version=1, item_id e files com path relativo e sha256.
  No agente, files contém somente o nome completo do arquivo. O marcador não entra
  na própria lista. Destinos sem marcador válido ou divergentes bloqueiam o plano.
  AdditionalSkillRoot permite inspecionar outros escopos sem inferir ativação.
.EXAMPLE
  ./scripts/Sync-Hub.ps1 -Profile padrao-codex -TargetRoot C:\projetos\meu-projeto
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Profile,
    [Parameter(Mandatory)][string]$TargetRoot,
    [string[]]$AdditionalSkillRoot = @(),
    [switch]$IncludeContextItems,
    [string[]]$Kits,
    [switch]$Apply,
    [switch]$AsJson
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$hubRoot = Split-Path -Parent $PSScriptRoot
$markerName = '.agent-toolkit.generated.json'
$comparison = if ($IsWindows) { [StringComparison]::OrdinalIgnoreCase } else { [StringComparison]::Ordinal }

function Assert-Id([string]$Id) {
    if ($Id -cnotmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
        throw 'Identificador de item, kit, perfil ou adaptador inválido.'
    }
}

function Get-AbsolutePath([string]$Path) {
    if (-not [IO.Path]::IsPathFullyQualified($Path) -or $Path -match '^[\\/]{2}[?.][\\/]') {
        throw 'Informe um caminho absoluto de sistema de arquivos.'
    }
    [IO.Path]::TrimEndingDirectorySeparator([IO.Path]::GetFullPath($Path))
}

function Join-SafeRelative([string]$Root, [string]$Relative) {
    foreach ($segment in ($Relative -split '[/\\]')) {
        if ($segment -match '(^$|[. ]$|[<>:"|?*\x00-\x1F])' -or
            $segment -match '^(CON|PRN|AUX|NUL|COM[0-9]|LPT[0-9])(?:\.|$)') {
            throw 'Caminho relativo inválido no manifesto ou marcador.'
        }
    }
    $prefix = $Root.TrimEnd([char[]]@('/', '\')) + [IO.Path]::DirectorySeparatorChar
    $path = [IO.Path]::GetFullPath([IO.Path]::Combine($Root, $Relative))
    if (-not $path.StartsWith($prefix, $comparison)) {
        throw 'Caminho fora da raiz declarada.'
    }
    $path
}

function Get-CheckedItem([string]$Path) {
    $root = [IO.Path]::GetPathRoot($Path)
    $current = $root
    $parts = @($Path.Substring($root.Length) -split '[/\\]' | Where-Object { $_ })
    foreach ($part in (@('') + $parts)) {
        if ($part) {
            if (-not $node.PSIsContainer) { throw "Ancestral não é diretório em '$current'." }
            $current = [IO.Path]::Combine($current, $part)
        }
        try {
            $node = Get-Item -LiteralPath $current -Force
        } catch [System.Management.Automation.ItemNotFoundException] {
            return
        }
        if ($node.Attributes.HasFlag([IO.FileAttributes]::ReparsePoint)) {
            throw "Ponto de reanálise não inspecionado em '$current'."
        }
    }
    $node
}

function Read-JsonFile([string]$Path) {
    $file = Get-CheckedItem $Path
    if (-not $file -or $file.PSIsContainer) { throw "Arquivo JSON ausente em '$Path'." }
    try {
        $data = Get-Content -LiteralPath $file.FullName -Raw | ConvertFrom-Json -AsHashtable
        if ($data -isnot [System.Collections.IDictionary]) { throw 'Objeto JSON esperado.' }
        $data
    } catch {
        throw "JSON inválido em '$Path'."
    }
}

function Get-DirectoryInventory([IO.DirectoryInfo]$Directory) {
    $pending = [Collections.Generic.Stack[IO.DirectoryInfo]]::new()
    $files = [Collections.Generic.List[IO.FileInfo]]::new()
    $links = [Collections.Generic.List[string]]::new()
    $pending.Push($Directory)
    while ($pending.Count) {
        foreach ($child in (Get-ChildItem -LiteralPath $pending.Pop().FullName -Force)) {
            if ($child.Attributes.HasFlag([IO.FileAttributes]::ReparsePoint)) {
                $links.Add($child.FullName)
            } elseif ($child.PSIsContainer) {
                $pending.Push($child)
            } else {
                $files.Add($child)
            }
        }
    }
    @{ Files = $files; Links = $links }
}

function Get-FrontmatterName([string]$Path) {
    $reader = [IO.File]::OpenText($Path)
    try {
        if ($reader.ReadLine() -notmatch '^---[ \t]*$') { return }
        $name = $null
        while ($null -ne ($line = $reader.ReadLine())) {
            if ($line -match '^(?:---|\.\.\.)[ \t]*$') { return $name }
            if ($line -match '^(?:name|"name"|''name'')[ \t]*:[ \t]*(?:"(?<id>[a-z0-9_-]+)"|''(?<id>[a-z0-9_-]+)''|(?<id>[a-z0-9_-]+))[ \t]*(?:#.*)?$') {
                $name = $Matches.id
            }
        }
    } finally {
        $reader.Dispose()
    }
}

function Get-TomlAgentName([string]$Path) {
    $reader = [IO.File]::OpenText($Path)
    try {
        $delimiter = $null
        while ($null -ne ($line = $reader.ReadLine())) {
            if ($delimiter) {
                if ($line.Contains($delimiter)) { $delimiter = $null }
                continue
            }
            if ($line -match '^[ \t]*\[') { return }
            if ($line -cmatch '^[ \t]*(?:name|"name"|''name'')[ \t]*=[ \t]*(?:"(?<id>[a-zA-Z0-9_-]+)"|''(?<id>[a-zA-Z0-9_-]+)'')[ \t]*(?:#.*)?$') {
                return $Matches.id
            }
            if ($line -match '^[^#=]+=[ \t]*(?<delimiter>"""|'''''')(?<body>.*)$' -and
                -not $Matches.body.Contains($Matches.delimiter)) {
                $delimiter = $Matches.delimiter
            }
        }
    } finally {
        $reader.Dispose()
    }
}

function Get-Homonyms([hashtable]$Plans, [hashtable]$Discovered) {
    foreach ($name in ($Discovered.Keys | Sort-Object)) {
        $locations = $Discovered[$name]
        $conflict = $Plans.ContainsKey($name) -and
            @($locations | Where-Object { $_['scope'] -ne 'at_destination' }).Count -gt 0
        if ($locations.Count -gt 1 -or $conflict) {
            $planned = if ($Plans.ContainsKey($name)) { $Plans[$name]['destination'] } else { $null }
            [ordered]@{ name = $name; paths = @($locations); planned_destination = $planned; blocks_plan = $conflict }
        }
    }
}

function Get-DestinationState([string]$Path, [string]$Marker, [string]$ItemId, [string]$Type) {
    try {
        $target = Get-CheckedItem $Path
        $receiptFile = Get-CheckedItem $Marker
        if (-not $target -and -not $receiptFile) { return @{ status = 'absent'; details = @() } }
        if (-not $target) { return @{ status = 'blocked_drift'; details = @('destino ausente com marcador existente') } }
        if ($target.PSIsContainer -ne ($Type -eq 'skill')) {
            return @{ status = 'blocked_type'; details = @('tipo de destino inesperado') }
        }
        if (-not $receiptFile) {
            return @{ status = 'blocked_unmanaged'; details = @('destino existente sem marcador') }
        }

        $receipt = Read-JsonFile $Marker
        if ($receipt['schema_version'] -ne 1 -or $receipt['item_id'] -cne $ItemId -or
            $receipt['files'] -isnot [array]) {
            throw 'Marcador incompatível com o item.'
        }
        $directory = if ($Type -eq 'skill') { $target.FullName } else { $target.DirectoryName }
        $expected = @{}
        foreach ($file in $receipt['files']) {
            if ($file -isnot [System.Collections.IDictionary] -or $file['sha256'] -notmatch '^[a-f0-9A-F]{64}$') {
                throw 'Registro de hash inválido no marcador.'
            }
            $filePath = Join-SafeRelative $directory $file['path']
            if ($expected.ContainsKey($filePath) -or $filePath.Equals($Marker, $comparison)) {
                throw 'Arquivo repetido ou autorreferente no marcador.'
            }
            $expected[$filePath] = $file['sha256']
        }

        if ($Type -eq 'skill') {
            if (-not $expected.ContainsKey((Join-SafeRelative $directory 'SKILL.md'))) {
                throw 'Marcador de skill sem SKILL.md.'
            }
            $inventory = Get-DirectoryInventory $target
            if ($inventory.Links.Count) { throw 'Destino gerenciado contém ponto de reanálise.' }
            $observed = @($inventory.Files | Where-Object { -not $_.FullName.Equals($Marker, $comparison) })
        } else {
            if ($expected.Count -ne 1 -or -not $expected.ContainsKey($target.FullName)) {
                throw 'Marcador de agente deve descrever o próprio arquivo.'
            }
            $observed = @($target)
        }

        $details = [Collections.Generic.List[string]]::new()
        foreach ($file in $observed) {
            $relative = [IO.Path]::GetRelativePath($directory, $file.FullName)
            if (-not $expected.ContainsKey($file.FullName)) {
                $details.Add("extra: $relative")
                continue
            }
            if ((Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash -ine $expected[$file.FullName]) {
                $details.Add("alterado: $relative")
            }
            $expected.Remove($file.FullName)
        }
        foreach ($missing in ($expected.Keys | Sort-Object)) {
            $details.Add("ausente: $([IO.Path]::GetRelativePath($directory, $missing))")
        }
        $status = if ($details.Count) { 'blocked_drift' } else { 'managed_clean' }
        @{ status = $status; details = @($details.ToArray()) }
    } catch {
        @{ status = 'blocked_inspection'; details = @($_.Exception.Message) }
    }
}

function Get-PackageReceipt([string]$Directory, [string]$Id) {
    $source = Get-CheckedItem $Directory
    if (-not $source -or -not $source.PSIsContainer) { throw "Pasta da skill ausente: $Id." }
    $manifest = Get-CheckedItem (Join-SafeRelative $Directory 'SKILL.md')
    if (-not $manifest -or $manifest.PSIsContainer -or (Get-FrontmatterName $manifest.FullName) -cne $Id) {
        throw "SKILL.md incompatível com '$Id'."
    }
    $inventory = Get-DirectoryInventory $source
    if ($inventory.Links.Count) { throw "A origem de '$Id' tem um ponto de reanálise." }
    $files = @(
        foreach ($file in ($inventory.Files | Sort-Object FullName)) {
            $relative = [IO.Path]::GetRelativePath($Directory, $file.FullName).Replace('\', '/')
            if ($relative -ieq $markerName) { throw "Marcador reservado na origem de '$Id'." }
            [void](Join-SafeRelative $Directory $relative)
            [ordered]@{ path = $relative; sha256 = (Get-FileHash -LiteralPath $file.FullName).Hash }
        }
    )
    [ordered]@{ schema_version = 1; item_id = $Id; files = $files }
}

function Test-SameReceipt($Left, $Right) {
    if ($Left['files'].Count -ne $Right['files'].Count) { return $false }
    $index = @{}
    foreach ($file in $Left['files']) { $index[$file['path']] = $file['sha256'] }
    foreach ($file in $Right['files']) {
        if ($index[$file['path']] -ine $file['sha256']) { return $false }
    }
    $true
}

function Assert-ApplyDestination($Entry) {
    $current = Get-DestinationState $Entry.destination $Entry.marker $Entry.id 'skill'
    if ($current.status -ne $Entry.destination_status) { throw "Destino mudou para '$($Entry.id)': $($current.status)." }
    if ($Entry.previousMarkerHash -and
        (Get-FileHash -LiteralPath $Entry.marker).Hash -ne $Entry.previousMarkerHash) {
        throw "Marcador mudou para '$($Entry.id)'."
    }
}

function Invoke-SkillProjection($Changes, [string]$Target, [string]$SkillRoot) {
    $lockPath = Join-SafeRelative $Target '.agent-toolkit.apply.lock'
    $stageName = '.agent-toolkit-stage-' + [guid]::NewGuid().ToString('N')
    $stage = Join-SafeRelative $Target $stageName
    $moved = [Collections.Generic.List[object]]::new()
    $lock = [IO.File]::Open($lockPath, 'CreateNew', 'Write', 'None')
    $keepStage = $false
    try {
        foreach ($change in $Changes) { Assert-ApplyDestination $change }
        [void][IO.Directory]::CreateDirectory($stage)
        foreach ($change in $Changes) {
            $sourceDir = Split-Path -Parent $change.source
            $newPath = Join-SafeRelative $stage "new/$($change.id)"
            foreach ($file in $change.receipt.files) {
                $sourceFile = Get-CheckedItem (Join-SafeRelative $sourceDir $file.path)
                if (-not $sourceFile -or $sourceFile.PSIsContainer) { throw "Origem mudou para '$($change.id)'." }
                $copy = Join-SafeRelative $newPath $file.path
                [void][IO.Directory]::CreateDirectory((Split-Path -Parent $copy))
                [IO.File]::Copy($sourceFile.FullName, $copy, $false)
                if ((Get-FileHash -LiteralPath $copy).Hash -ne $file.sha256) {
                    throw "Origem mudou para '$($change.id)'."
                }
            }
            $marker = Join-SafeRelative $newPath $markerName
            [IO.File]::WriteAllText($marker, ($change.receipt | ConvertTo-Json -Depth 6))
        }
        [void](Get-CheckedItem $SkillRoot)
        [void][IO.Directory]::CreateDirectory($SkillRoot)
        [void][IO.Directory]::CreateDirectory((Join-SafeRelative $stage 'previous'))
        foreach ($change in $Changes) {
            Assert-ApplyDestination $change
            $entry = [pscustomobject]@{ change = $change; backup = $null; placed = $false }
            $moved.Add($entry)
            if ($change.destination_status -eq 'managed_clean') {
                $backup = Join-SafeRelative $stage "previous/$($change.id)"
                [IO.Directory]::Move($change.destination, $backup)
                $entry.backup = $backup
                $marker = Join-SafeRelative $backup $markerName
                $old = Get-DestinationState $backup $marker $change.id 'skill'
                if ($old.status -ne 'managed_clean' -or (Get-FileHash -LiteralPath $marker).Hash -ne $change.previousMarkerHash) {
                    throw "A versão anterior de '$($change.id)' mudou durante a troca."
                }
            }
            [IO.Directory]::Move((Join-SafeRelative $stage "new/$($change.id)"), $change.destination)
            $entry.placed = $true
        }
    } catch {
        for ($i = $moved.Count - 1; $i -ge 0; $i--) {
            $entry = $moved[$i]
            $change = $entry.change
            try {
                if ($entry.placed) {
                    $state = Get-DestinationState $change.destination $change.marker $change.id 'skill'
                    if ($state.status -ne 'managed_clean' -or
                        -not (Test-SameReceipt $change.receipt (Read-JsonFile $change.marker))) {
                        throw "Destino alterado durante a recuperação."
                    }
                    [IO.Directory]::Move($change.destination, (Join-SafeRelative $stage "new/$($change.id)"))
                }
                if ($entry.backup) { [IO.Directory]::Move($entry.backup, $change.destination) }
            } catch {
                $keepStage = $true
                Write-Warning "Recuperação incompleta para '$($change.id)'. Arquivos de recuperação em '$stage'."
            }
        }
        throw
    } finally {
        try {
            $checkedStage = Get-CheckedItem $stage
            if ($checkedStage -and -not $keepStage) {
                if (-not $checkedStage.PSIsContainer -or
                    -not (Split-Path -Parent $checkedStage.FullName).Equals($Target, $comparison) -or
                    (Get-DirectoryInventory $checkedStage).Links.Count) {
                    Write-Warning "Área temporária preservada para inspeção: '$stage'."
                } else {
                    [IO.Directory]::Delete($checkedStage.FullName, $true)
                }
            }
        } finally {
            $lock.Dispose()
            [IO.File]::Delete($lockPath)
        }
    }
}
try {
    Assert-Id $Profile
    $targetPath = Get-AbsolutePath $TargetRoot
    $targetDirectory = Get-CheckedItem $targetPath
    if (-not $targetDirectory -or -not $targetDirectory.PSIsContainer) {
        throw 'TargetRoot precisa ser um diretório existente.'
    }

    $profileData = Read-JsonFile (Join-SafeRelative $hubRoot "profiles/$Profile.json")
    Assert-Id $profileData['adapter']
    $adapterData = Read-JsonFile (Join-SafeRelative $hubRoot "adapters/$($profileData['adapter']).json")
    $catalog = Read-JsonFile (Join-SafeRelative $hubRoot 'catalog.json')
    if ($profileData['id'] -cne $Profile -or $adapterData['id'] -cne $profileData['adapter'] -or
        $catalog['schema_version'] -ne 1 -or $catalog['items'] -isnot [array] -or
        $profileData['kits'] -isnot [array] -or $adapterData['agent_extension'] -notmatch '^\.[a-z0-9]+$') {
        throw 'Perfil, adaptador ou catálogo incompatível.'
    }
    $contextId = $profileData['project_context']
    $contextResources = @{}
    $optionalItems = @()
    if ($null -ne $contextId) {
        Assert-Id $contextId
        $context = Read-JsonFile (Join-SafeRelative $hubRoot "profiles/contexts/$contextId.json")
        if ($context['id'] -cne $contextId -or $context['resources_by_item'] -isnot [System.Collections.IDictionary]) {
            throw "Contexto de projeto inválido '$contextId'."
        }
        $contextResources = $context['resources_by_item']
        $optionalItems = @($context['optional_items'] | Where-Object { $_ })
    }

    $skillRoot = Join-SafeRelative $targetPath $adapterData['skill_directory']
    $agentRoot = Join-SafeRelative $targetPath $adapterData['agent_directory']
    $items = @{}
    foreach ($item in $catalog['items']) {
        Assert-Id $item['id']
        if ($items.ContainsKey($item['id']) -or $item['type'] -cnotin @('skill', 'agent')) {
            throw 'Item de catálogo repetido ou de tipo inválido.'
        }
        $items[$item['id']] = $item
    }

    $queue = [Collections.Generic.Queue[string]]::new()
    $selected = [ordered]@{}
    $kitAliases = @{ interface = 'interface-e-design'; dados = 'dados-seguranca-integracoes';
        codigo = 'codigo-e-revisao'; texto = 'texto-e-pesquisa'; documentos = 'documentos-e-apresentacoes' }
    $kitIds = @($profileData['kits'])
    if ($PSBoundParameters.ContainsKey('Kits')) {
        $kitIds = @($Kits -split ',' | ForEach-Object {
            $name = $_.Trim()
            Assert-Id $name
            if ($kitAliases.ContainsKey($name)) { $kitAliases[$name] } else { $name }
        } | Select-Object -Unique)
        if (-not $kitIds.Count) { throw 'Selecione pelo menos um kit.' }
    }
    foreach ($kitId in $kitIds) {
        Assert-Id $kitId
        $kit = Read-JsonFile (Join-SafeRelative $hubRoot "kits/$kitId.json")
        if ($kit['id'] -cne $kitId -or $kit['items'] -isnot [array]) { throw "Kit inválido '$kitId'." }
        foreach ($id in $kit['items']) {
            Assert-Id $id
            if (-not $selected.Contains($id)) { $queue.Enqueue($id); $selected[$id] = @() }
            $selected[$id] += "kit:$kitId"
        }
    }
    if ($IncludeContextItems) {
        if (-not $contextId) { throw 'O perfil não declara contexto opcional.' }
        foreach ($id in $optionalItems) {
            Assert-Id $id
            if (-not $selected.Contains($id)) { $queue.Enqueue($id); $selected[$id] = @() }
            $selected[$id] += "context:$contextId"
        }
    }
    while ($queue.Count) {
        $id = $queue.Dequeue()
        if (-not $items.ContainsKey($id)) { throw "Item '$id' ausente no catálogo." }
        if ($items[$id]['scope'] -and $items[$id]['scope'] -cne $contextId) {
            throw "Item '$id' requer o contexto '$($items[$id]['scope'])'."
        }
        foreach ($dependency in $items[$id]['dependencies']) {
            if ($dependency -isnot [System.Collections.IDictionary] -or
                $dependency['kind'] -cnotin @('skill', 'agent', 'resource', 'tool', 'service') -or
                $dependency['mode'] -cnotin @('required', 'conditional', 'reference')) {
                throw "Dependência inválida no item '$id'."
            }
            if ($dependency['mode'] -cne 'required' -or $dependency['kind'] -cnotin @('skill', 'agent')) { continue }
            $required = $dependency['id']
            Assert-Id $required
            if (-not $items.ContainsKey($required) -or $items[$required]['type'] -cne $dependency['kind']) {
                throw "Dependência obrigatória '$required' de '$id' ausente ou incompatível."
            }
            if (-not $selected.Contains($required)) { $queue.Enqueue($required); $selected[$required] = @() }
            $selected[$required] += "item:$id"
        }
    }

    $skillPlans = @{}
    $agentPlans = @{}
    $entries = @(
        foreach ($id in $selected.Keys) {
            $item = $items[$id]
            $type = $item['type']
            $sourcePath = if ($type -eq 'agent' -and $item.Contains('sources_by_adapter')) {
                $item['sources_by_adapter'][$adapterData['id']]
            } else { $item['source'] }
            $source = Join-SafeRelative $hubRoot $sourcePath
            if ($type -eq 'skill') {
                $source = Join-SafeRelative $source 'SKILL.md'
                $destination = Join-SafeRelative $skillRoot $id
                $marker = Join-SafeRelative $destination $markerName
            } else {
                $destination = Join-SafeRelative $agentRoot "$id$($adapterData['agent_extension'])"
                $marker = "$destination$markerName"
            }
            $state = Get-DestinationState $destination $marker $id $type
            $sourceStatus = 'planned_missing'
            try {
                $sourceFile = Get-CheckedItem $source
                if ($sourceFile) {
                    if ($sourceFile.PSIsContainer) { throw 'Origem deveria ser um arquivo.' }
                    $sourceStatus = 'present'
                    if ($type -eq 'agent' -and $state['status'] -eq 'blocked_unmanaged') {
                        $installed = Get-CheckedItem $destination
                        if ($installed -and -not $installed.PSIsContainer -and
                            (Get-FileHash -LiteralPath $source).Hash -eq (Get-FileHash -LiteralPath $destination).Hash) {
                            $state = @{ status = 'manual_current'; details = @() }
                        }
                    }
                }
            } catch {
                $sourceStatus = 'blocked_inspection'
                $state['details'] += $_.Exception.Message
            }
            $entry = [ordered]@{
                id = $id
                type = $type
                source = $source
                source_status = $sourceStatus
                destination = $destination
                marker = $marker
                destination_status = $state['status']
                details = $state['details']
                selected_by = @($selected[$id] | Sort-Object -Unique)
                dependencies = @($item['dependencies'] | Where-Object { $_ })
            }
            if ($contextResources.Contains($id)) {
                $entry['project_resources'] = @($contextResources[$id])
            }
            if ($type -eq 'skill') { $skillPlans[$id] = $entry } else { $agentPlans[$id] = $entry }
            $entry
        }
    )

    $scanRoots = [ordered]@{}
    $scanRoots[$skillRoot] = 'target'
    foreach ($relative in $adapterData['other_project_skill_directories']) {
        $other = Join-SafeRelative $targetPath $relative
        if (-not $scanRoots.Contains($other)) { $scanRoots[$other] = 'project' }
    }
    foreach ($relative in $adapterData['standard_user_skill_directories']) {
        if ($relative -notmatch '^~/') { throw 'Raiz pessoal inválida no adaptador.' }
        $path = Join-SafeRelative ([Environment]::GetFolderPath('UserProfile')) $relative.Substring(2)
        if (-not $scanRoots.Contains($path)) { $scanRoots[$path] = 'user' }
    }
    foreach ($extra in $AdditionalSkillRoot) {
        $path = Get-AbsolutePath $extra
        if (-not $scanRoots.Contains($path)) { $scanRoots[$path] = 'additional' }
    }
    $discovered = @{}
    $seen = @{}
    $warnings = [Collections.Generic.List[string]]::new()
    if (@($entries | Where-Object {
        @($_['dependencies'] | Where-Object { $_['kind'] -eq 'tool' -and $_['id'] -eq 'officecli' }).Count
    }).Count -gt 0 -and -not (Get-Command officecli -ErrorAction SilentlyContinue)) {
        $warnings.Add('OfficeCLI é requisito do plano e o comando officecli não foi localizado.')
    }
    foreach ($scanRoot in $scanRoots.Keys) {
        try {
            $directory = Get-CheckedItem $scanRoot
            if (-not $directory) { continue }
            if (-not $directory.PSIsContainer) { throw "Raiz de skills não é diretório '$scanRoot'." }
            $inventory = Get-DirectoryInventory $directory
            foreach ($link in $inventory.Links) { $warnings.Add("Ponto de reanálise ignorado em '$link'.") }
            foreach ($file in ($inventory.Files | Where-Object { $_.Name -ieq 'SKILL.md' })) {
                if ($seen.ContainsKey($file.FullName)) { continue }
                $seen[$file.FullName] = $true
                $name = Get-FrontmatterName $file.FullName
                if (-not $name) {
                    $warnings.Add("Frontmatter sem nome simples em '$($file.FullName)'.")
                    continue
                }
                $position = $scanRoots[$scanRoot]
                if ($skillPlans.ContainsKey($name) -and
                    $file.DirectoryName.Equals($skillPlans[$name]['destination'], $comparison)) {
                    $position = 'at_destination'
                }
                $discovered[$name] = @($discovered[$name] | Where-Object { $_ }) + @(
                    @{ path = $file.FullName; scope = $position }
                )
            }
        } catch {
            $warnings.Add($_.Exception.Message)
        }
    }

    $homonyms = @(Get-Homonyms $skillPlans $discovered)
    $discoveredAgents = @{}
    try {
        $directory = Get-CheckedItem $agentRoot
        if ($directory) {
            if (-not $directory.PSIsContainer) { throw "Raiz de agentes não é diretório '$agentRoot'." }
            $inventory = Get-DirectoryInventory $directory
            foreach ($link in $inventory.Links) { $warnings.Add("Ponto de reanálise ignorado em '$link'.") }
            foreach ($file in ($inventory.Files | Where-Object { $_.Extension -ieq $adapterData['agent_extension'] })) {
                $name = if ($adapterData['agent_extension'] -eq '.toml') {
                    Get-TomlAgentName $file.FullName
                } else {
                    Get-FrontmatterName $file.FullName
                }
                if (-not $name) {
                    $warnings.Add("Definição de agente sem nome simples em '$($file.FullName)'.")
                    continue
                }
                $position = if ($agentPlans.ContainsKey($name) -and
                    $file.FullName.Equals($agentPlans[$name]['destination'], $comparison)) {
                    'at_destination'
                } else {
                    'target'
                }
                $discoveredAgents[$name] = @($discoveredAgents[$name] | Where-Object { $_ }) + @(
                    @{ path = $file.FullName; scope = $position }
                )
            }
        }
    } catch {
        $warnings.Add($_.Exception.Message)
    }
    $agentHomonyms = @(Get-Homonyms $agentPlans $discoveredAgents)

    $blocked = @($entries | Where-Object {
        $_['destination_status'] -like 'blocked_*' -or $_['source_status'] -like 'blocked_*'
    }).Count + @(($homonyms + $agentHomonyms) | Where-Object { $_['blocks_plan'] }).Count
    $status = if ($blocked) { 'blocked' } elseif ($warnings.Count) { 'simulated_with_warnings' } else { 'simulated' }
    $result = [ordered]@{
        mode = 'dry-run'
        status = $status
        profile = $Profile
        adapter = $adapterData['id']
        target_root = $targetPath
        project_context = $contextId
        kits = $kitIds
        entries = $entries
        homonyms = $homonyms
        agent_homonyms = $agentHomonyms
        warnings = @($warnings.ToArray())
    }
    if ($Apply) {
        $result.mode = 'apply'
        $pending = @($entries | Where-Object { $_.type -eq 'skill' -and $_.source_status -ne 'present' })
        if ($blocked -or $warnings.Count -or $pending.Count) {
            $result.status = 'blocked'
            $result | ConvertTo-Json -Depth 12
            exit 1
        }
        if (-not $entries.Count) { throw 'O plano não contém skills.' }
        $changes = @(
            foreach ($entry in ($entries | Where-Object type -eq 'skill')) {
                $receipt = Get-PackageReceipt (Split-Path -Parent $entry.source) $entry.id
                $entry['action'] = 'install'
                if ($entry.destination_status -eq 'managed_clean') {
                    $before = Read-JsonFile $entry.marker
                    $entry['previousMarkerHash'] = (Get-FileHash -LiteralPath $entry.marker).Hash
                    if (Test-SameReceipt $receipt $before) {
                        $entry['action'] = 'unchanged'
                        continue
                    }
                    $entry['action'] = 'update'
                } else {
                    $entry['previousMarkerHash'] = $null
                }
                $entry['receipt'] = $receipt
                $entry
            }
        )
        foreach ($entry in ($entries | Where-Object type -eq 'agent')) {
            $entry['action'] = 'agent_not_applied'
        }
        if (-not $changes.Count) {
            $result.status = 'unchanged'
            $result | ConvertTo-Json -Depth 12
            exit 0
        }
        $result.status = 'awaiting_confirmation'
        Write-Host "Plano para '$targetPath' ($Profile): awaiting_confirmation"
        foreach ($entry in $entries) {
            Write-Host "  $($entry.action): $($entry.id) -> $($entry.destination)"
        }
        if ((Read-Host 'Digite APLICAR para confirmar a escrita no projeto') -cne 'APLICAR') {
            $result.status = 'cancelled'
        } else {
            Invoke-SkillProjection $changes $targetPath $skillRoot
            $result.status = 'applied'
        }
        if ($AsJson) { $result | ConvertTo-Json -Depth 12 }
        else { "Resultado: $($result.status). Skills no plano de alteração: $($changes.Count)." }
        exit 0
    }
    if ($AsJson) {
        $result | ConvertTo-Json -Depth 12
    } else {
        "Dry-run | $Profile | $status"
        if ($contextId) { "Contexto do projeto: $contextId" }
        foreach ($entry in $entries) {
            "{0} {1}: {2} -> {3} [{4}, {5}]" -f $entry.type, $entry.id, $entry.source,
                $entry.destination, $entry.source_status, $entry.destination_status
            "  marcador previsto: $($entry.marker)"
            if ($entry.Contains('project_resources')) {
                foreach ($resource in $entry['project_resources']) {
                    "  referência do contexto: $($resource['path'])"
                }
            }
            foreach ($detail in $entry.details) { "  $detail" }
        }
        foreach ($group in @(@{ type = 'skill'; conflicts = $homonyms }, @{ type = 'agente'; conflicts = $agentHomonyms })) {
            foreach ($conflict in $group.conflicts) {
                $label = if ($conflict.blocks_plan) { 'bloqueante' } else { 'observado' }
                "homônimo de $($group.type) ($label): $($conflict.name)"
                if ($conflict.planned_destination) { "  destino previsto: $($conflict.planned_destination)" }
                foreach ($match in $conflict.paths) { "  [$($match.scope)] $($match.path)" }
            }
        }
        foreach ($notice in $warnings) { "Atenção: $notice" }
    }
    if ($blocked) { exit 1 }
    exit 0
} catch {
    if ($AsJson) {
        @{ mode = $(if ($Apply) { 'apply' } else { 'dry-run' }); status = 'invalid'; error = $_.Exception.Message } | ConvertTo-Json
    } else {
        Write-Error $_.Exception.Message -ErrorAction Continue
    }
    exit 2
}
