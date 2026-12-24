[CmdletBinding()]
param([string]$ProjectRoot, [string]$DocsRoot, [switch]$LinksOnly, [switch]$SkipGitChecks)
. "$PSScriptRoot/Arcane.Common.ps1"
try {
    if (!$ProjectRoot) { $ProjectRoot = Split-Path $PSScriptRoot -Parent }
    $projectRootResolved = (Resolve-Path -LiteralPath $ProjectRoot).Path.TrimEnd('\', '/')
    if (!$DocsRoot) { $DocsRoot = Join-Path $projectRootResolved 'Docs' }
    $root = (Resolve-Path -LiteralPath $DocsRoot).Path.TrimEnd('\', '/')
    $notes = @(Get-ChildItem -LiteralPath $root -Recurse -File -Filter '*.md' |
        Where-Object { (Get-ArcaneRelativePath $root $_.FullName) -notmatch '(^|/)\.' } |
        ForEach-Object {
            $rel = Get-ArcaneRelativePath $root $_.FullName
            [pscustomobject]@{
                File = $_.FullName; Name = $_.BaseName
                Key = $rel -replace '\.md$', ''
                DisplayPath = 'Docs/' + $rel
                Text = Get-Content -LiteralPath $_.FullName -Raw -Encoding UTF8
            }
        })
    $allDocs = @($notes)
    if (!$LinksOnly) {
        foreach ($extraRel in @('README.md', 'AGENTS.md', 'Scripts/README.md')) {
            $extraPath = Join-Path $projectRootResolved $extraRel
            if (Test-Path -LiteralPath $extraPath) {
                $allDocs += [pscustomobject]@{
                    File = $extraPath; Name = [IO.Path]::GetFileNameWithoutExtension($extraPath)
                    Key = $extraRel -replace '\.md$', ''
                    DisplayPath = $extraRel
                    Text = Get-Content -LiteralPath $extraPath -Raw -Encoding UTF8
                }
            }
        }
    }
    $problems = New-Object 'Collections.Generic.List[string]'
    $wikiCount = 0
    $mdLinkCount = 0
    $assets = 0
    $fileRefs = 0
    foreach ($doc in $allDocs) {
        foreach ($match in [regex]::Matches($doc.Text, '\[\[([^\]]+)\]\]')) {
            $wikiCount++
            $target = ($match.Groups[1].Value -split '\|', 2)[0]
            $parts = $target -split '#', 2
            $name = $parts[0] -replace '\.md$', ''
            $candidates = @($doc)
            if ($name) { $candidates = @($notes | Where-Object { $_.Key -eq $name -or $_.Name -eq $name }) }
            if ($candidates.Count -ne 1) { $problems.Add("$($doc.DisplayPath) destino ausente ou ambíguo: $target"); continue }
            if ($parts.Count -gt 1) {
                $headings = @([regex]::Matches($candidates[0].Text, '(?m)^#{1,6}\s+(.+?)\s*\r?$') |
                    ForEach-Object { $_.Groups[1].Value.Trim() })
                if ($parts[1] -notin $headings) { $problems.Add("$($doc.DisplayPath) título ausente: $target") }
            }
        }
        foreach ($match in [regex]::Matches($doc.Text, '(?<!\!)\[[^\]]+\]\(([^)]+)\)')) {
            $rawTarget = $match.Groups[1].Value.Trim()
            if ($rawTarget.StartsWith('<') -and $rawTarget.EndsWith('>')) {
                $rawTarget = $rawTarget.Substring(1, $rawTarget.Length - 2)
            }
            if ($rawTarget -match '^(?:https?|mailto|unreal-asset|#):' -or $rawTarget.StartsWith('#')) { continue }
            if ($rawTarget.StartsWith('unreal-asset:')) { continue }
            $mdLinkCount++
            $pathPart = ($rawTarget -split '#', 2)[0]
            if (!$pathPart) { continue }
            $decoded = [Uri]::UnescapeDataString($pathPart)
            $baseDir = Split-Path $doc.File -Parent
            $resolvedTarget = Join-Path $baseDir $decoded
            if (!(Test-Path -LiteralPath $resolvedTarget)) {
                $problems.Add("$($doc.DisplayPath) link Markdown local ausente: $rawTarget")
            }
        }
        foreach ($match in [regex]::Matches($doc.Text, '\]\(unreal-asset:(/Game/[^)]+)\)')) {
            $assets++
            $package = ($match.Groups[1].Value -split '\.')[0]
            $local = Join-Path $projectRootResolved ('Content/' + $package.Substring(6))
            if (!(Test-Path -LiteralPath ($local + '.uasset')) -and !(Test-Path -LiteralPath ($local + '.umap'))) {
                $problems.Add("$($doc.DisplayPath) pacote ausente: $package")
            }
        }
        foreach ($match in [regex]::Matches($doc.Text, '`((?:Source|Scripts|Config|Docs|\.codex)/[^`]+)`')) {
            $relative = $match.Groups[1].Value
            if ($relative -match '[*<>{}]' -or $relative.EndsWith('/') -or $relative -eq 'Scripts/Arcane.local.json') { continue }
            $fileRefs++
            if (!(Test-Path -LiteralPath (Join-Path $projectRootResolved $relative))) {
                $problems.Add("$($doc.DisplayPath) arquivo ausente: $relative")
            }
        }
    }
    if (!$LinksOnly) {
        $expected = @('01', '02', '02.5', '03', '04', '05', '06', '07')
        foreach ($key in @('08 - Roadmap/Roadmap', '08 - Roadmap/Backlog por Sprint')) {
            $note = @($notes | Where-Object Key -eq $key)
            if ($note.Count -ne 1) { $problems.Add("Nota obrigatória ausente: $key"); continue }
            $sprints = @([regex]::Matches($note[0].Text, '(?m)^## Sprint (\d{2}(?:\.5)?)\b') | ForEach-Object { $_.Groups[1].Value })
            if (($sprints -join ',') -ne ($expected -join ',')) { $problems.Add("Sequência do roadmap divergente em $key") }
        }
        $trace = @($notes | Where-Object Key -eq '09 - Testes e Bugs/Rastreabilidade V0.1')
        if ($trace.Count -ne 1) { $problems.Add('Matriz de rastreabilidade ausente') }
        else {
            foreach ($number in 1..15) {
                $id = 'CA{0:00}' -f $number
                if ($trace[0].Text -notmatch ('(?m)^\| ' + $id + ' \|')) { $problems.Add("Critério sem rastreabilidade: $id") }
            }
        }
        $configPath = Join-Path $projectRootResolved '.codex/config.toml'
        if (Test-Path -LiteralPath $configPath) {
            $config = Get-Content -LiteralPath $configPath -Raw -Encoding UTF8
            if ($config -notmatch '(?m)^max_concurrent_threads_per_session\s*=\s*2\s*$' -or $config -notmatch '(?m)^max_depth\s*=\s*1\s*$') {
                $problems.Add('Limites esperados dos subagentes divergentes em .codex/config.toml')
            }
        }
        $agentsDir = Join-Path $projectRootResolved '.codex/agents'
        if (Test-Path -LiteralPath $agentsDir) {
            foreach ($profile in Get-ChildItem -LiteralPath $agentsDir -Filter '*.toml') {
                $text = Get-Content -LiteralPath $profile.FullName -Raw -Encoding UTF8
                if ($text -notmatch ('(?m)^name = "' + [regex]::Escape($profile.BaseName) + '"\s*$') -or
                    $text -notmatch '(?m)^description = "[^"\r\n]+"\s*$' -or
                    $text -notmatch '(?s)developer_instructions = """.+?"""') {
                    $problems.Add("Perfil incompleto: $($profile.Name)")
                }
            }
        }
        if (!$SkipGitChecks) {
            $stateNote = @($notes | Where-Object Key -eq '00 - Visao Geral/Estado Atual')
            if ($stateNote.Count -eq 1) {
                try {
                    $currentBranch = Invoke-ArcaneGit $projectRootResolved @('branch', '--show-current')
                    if ($stateNote[0].Text -match '(?m)^\|\s*Branch\s*\|\s*`?([^|`\r\n]+?)`?\s*\|') {
                        $docBranch = $Matches[1].Trim()
                        if ($currentBranch -and $docBranch -and $docBranch -ne $currentBranch) {
                            $problems.Add("Estado Atual declara branch '$docBranch', mas o Git está em '$currentBranch'.")
                        }
                    }
                } catch {
                    $problems.Add("Não foi possível verificar consistência com o Git: $($_.Exception.Message)")
                }
            }
        }
    }
    [pscustomobject]@{
        Notes = $notes.Count; DocsScanned = $allDocs.Count; WikiLinks = $wikiCount
        MarkdownLinks = $mdLinkCount; AssetLinks = $assets; FileRefs = $fileRefs
        Problems = @($problems)
    } | ConvertTo-Json -Depth 4
    if ($problems.Count) { exit 1 }
    exit 0
} catch {
    [pscustomobject]@{ Error = $_.Exception.Message; ExitCode = 2 } | ConvertTo-Json -Depth 4
    exit 2
}
