[CmdletBinding()]
param([string]$ProjectRoot, [string]$DocsRoot, [switch]$LinksOnly)
. "$PSScriptRoot/Arcane.Common.ps1"
try {
    if (!$ProjectRoot) { $ProjectRoot = Split-Path $PSScriptRoot -Parent }
    if (!$DocsRoot) { $DocsRoot = Join-Path $ProjectRoot 'Docs' }
    $root = (Resolve-Path -LiteralPath $DocsRoot).Path
    $notes = @(Get-ChildItem -LiteralPath $root -Recurse -File -Filter '*.md' |
        Where-Object { $_.FullName.Substring($root.Length + 1) -notmatch '(^|[\\/])\.' } |
        ForEach-Object {
            [pscustomobject]@{
                File = $_.FullName; Name = $_.BaseName
                Key = $_.FullName.Substring($root.Length + 1).Replace('\', '/') -replace '\.md$', ''
                Text = Get-Content -LiteralPath $_.FullName -Raw -Encoding UTF8
            }
        })
    $problems = New-Object 'Collections.Generic.List[string]'
    $count = 0
    $assets = 0
    foreach ($note in $notes) {
        foreach ($match in [regex]::Matches($note.Text, '\[\[([^\]]+)\]\]')) {
            $count++
            $target = ($match.Groups[1].Value -split '\|', 2)[0]
            $parts = $target -split '#', 2
            $name = $parts[0] -replace '\.md$', ''
            $candidates = @($note)
            if ($name) { $candidates = @($notes | Where-Object { $_.Key -eq $name -or $_.Name -eq $name }) }
            if ($candidates.Count -ne 1) { $problems.Add("$($note.Key) destino ausente ou ambíguo $target"); continue }
            if ($parts.Count -gt 1) {
                $headings = @([regex]::Matches($candidates[0].Text, '(?m)^#{1,6}\s+(.+?)\s*\r?$') |
                    ForEach-Object { $_.Groups[1].Value.Trim() })
                if ($parts[1] -notin $headings) { $problems.Add("$($note.Key) título ausente $target") }
            }
        }
        foreach ($match in [regex]::Matches($note.Text, '\]\(unreal-asset:(/Game/[^)]+)\)')) {
            $assets++
            $package = ($match.Groups[1].Value -split '\.')[0]
            $local = Join-Path $ProjectRoot ('Content/' + $package.Substring(6))
            if (!(Test-Path -LiteralPath ($local + '.uasset')) -and !(Test-Path -LiteralPath ($local + '.umap'))) {
                $problems.Add("$($note.Key) pacote ausente $package")
            }
        }
        foreach ($match in [regex]::Matches($note.Text, '`((?:Source|Scripts|Config)/[^`]+)`')) {
            $relative = $match.Groups[1].Value
            if ($relative -match '[*<>]' -or $relative.EndsWith('/')) { continue }
            if (!(Test-Path -LiteralPath (Join-Path $ProjectRoot $relative))) { $problems.Add("$($note.Key) arquivo ausente $relative") }
        }
    }
    if (!$LinksOnly) {
        $expected = @('01', '02', '02.5', '03', '04', '05', '06', '07')
        foreach ($key in @('08 - Roadmap/Roadmap', '08 - Roadmap/Backlog por Sprint')) {
            $note = @($notes | Where-Object Key -eq $key)
            if ($note.Count -ne 1) { $problems.Add("Nota obrigatória ausente $key"); continue }
            $sprints = @([regex]::Matches($note[0].Text, '(?m)^## Sprint (\d{2}(?:\.5)?)\b') | ForEach-Object { $_.Groups[1].Value })
            if (($sprints -join ',') -ne ($expected -join ',')) { $problems.Add("Sequência do roadmap divergente em $key") }
        }
        $trace = @($notes | Where-Object Key -eq '09 - Testes e Bugs/Rastreabilidade V0.1')
        if ($trace.Count -ne 1) { $problems.Add('Matriz de rastreabilidade ausente') }
        else {
            foreach ($number in 1..15) {
                $id = 'CA{0:00}' -f $number
                if ($trace[0].Text -notmatch ('(?m)^\| ' + $id + ' \|')) { $problems.Add("Critério sem rastreabilidade $id") }
            }
        }
        $config = Get-Content (Join-Path $ProjectRoot '.codex/config.toml') -Raw
        if ($config -notmatch '(?m)^max_concurrent_threads_per_session\s*=\s*2\s*$' -or $config -notmatch '(?m)^max_depth\s*=\s*1\s*$') {
            $problems.Add('Limites esperados dos subagentes divergentes')
        }
        foreach ($profile in Get-ChildItem (Join-Path $ProjectRoot '.codex/agents') -Filter '*.toml') {
            $text = Get-Content -LiteralPath $profile.FullName -Raw -Encoding UTF8
            if ($text -notmatch ('(?m)^name = "' + [regex]::Escape($profile.BaseName) + '"\s*$') -or
                $text -notmatch '(?m)^description = "[^"\r\n]+"\s*$' -or
                $text -notmatch '(?s)developer_instructions = """.+?"""') { $problems.Add("Perfil incompleto $($profile.Name)") }
        }
    }
    [pscustomobject]@{ Notes = $notes.Count; WikiLinks = $count; AssetLinks = $assets; Problems = @($problems) } | ConvertTo-Json
    if ($problems.Count) { exit 1 }
    exit 0
} catch { Write-Error $_ -ErrorAction Continue; exit 2 }
