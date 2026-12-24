[CmdletBinding()]
param([string]$ProjectRoot, [string]$ProjectFile, [switch]$VerifyContent)
. "$PSScriptRoot/Arcane.Common.ps1"
try {
    $project = Get-ArcaneProject $ProjectRoot $ProjectFile
    Invoke-ArcaneGit $project.Root @('lfs', 'version') | Out-Null
    $rawEntries = Invoke-ArcaneGit $project.Root @('lfs', 'ls-files', '--long')
    $entries = @()
    if ($rawEntries) {
        $entries = @($rawEntries -split "`r?`n" | Where-Object { $_ })
    }
    $gitDirectory = Invoke-ArcaneGit $project.Root @('rev-parse', '--path-format=absolute', '--git-common-dir')
    $problems = New-Object 'Collections.Generic.List[string]'
    foreach ($entry in $entries) {
        if ($entry -notmatch '^([0-9a-f]{64}) ([*-]) (.+)$') {
            $problems.Add("Entrada LFS não reconhecida: $entry")
            continue
        }
        $oid = $Matches[1]
        $relative = $Matches[3].TrimEnd("`r")
        $object = Join-Path $gitDirectory ('lfs/objects/' + $oid.Substring(0, 2) + '/' + $oid.Substring(2, 2) + '/' + $oid)
        if (!(Test-Path -LiteralPath $object)) {
            $problems.Add("Objeto local ausente para $relative")
            continue
        }
        if ($VerifyContent -and (Get-FileHash -LiteralPath $object -Algorithm SHA256).Hash.ToLowerInvariant() -ne $oid) {
            $problems.Add("Hash LFS divergente para $relative")
        }
        $file = Join-Path $project.Root $relative
        if (Test-Path -LiteralPath $file) {
            $stream = [IO.File]::OpenRead($file)
            try { $buffer = New-Object byte[] 128; $count = $stream.Read($buffer, 0, 128) }
            finally { $stream.Dispose() }
            if ([Text.Encoding]::UTF8.GetString($buffer, 0, $count).StartsWith('version https://git-lfs.github.com/spec/v1')) {
                $problems.Add("Ponteiro sem conteúdo materializado em $relative")
            }
        } else {
            $problems.Add("Arquivo ausente em $relative")
        }
    }
    $lfsExtensions = New-Object 'Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    $gitattributesPath = Join-Path $project.Root '.gitattributes'
    if (Test-Path -LiteralPath $gitattributesPath) {
        foreach ($line in (Get-Content -LiteralPath $gitattributesPath -Encoding UTF8)) {
            if ($line -match '^\s*\*(\.[A-Za-z0-9]+)\s+.*\bfilter=lfs\b') {
                $lfsExtensions.Add($Matches[1]) | Out-Null
            }
        }
    }
    if ($lfsExtensions.Count -eq 0) {
        $lfsExtensions.Add('.uasset') | Out-Null
        $lfsExtensions.Add('.umap') | Out-Null
    }
    $contentDir = Join-Path $project.Root 'Content'
    $assets = @()
    if (Test-Path -LiteralPath $contentDir) {
        $assets = @(Get-ChildItem -LiteralPath $contentDir -Recurse -File |
            Where-Object { $lfsExtensions.Contains($_.Extension) })
    }
    if ($assets.Count -gt 0) {
        for ($offset = 0; $offset -lt $assets.Count; $offset += 64) {
            $last = [Math]::Min($offset + 63, $assets.Count - 1)
            $paths = @($assets[$offset..$last] | ForEach-Object { Get-ArcaneRelativePath $project.Root $_.FullName })
            $attributes = Invoke-ArcaneGit $project.Root (@('check-attr', 'filter', '--') + $paths)
            foreach ($attribute in ($attributes -split "`r?`n")) {
                if (!$attribute) { continue }
                if (!$attribute.TrimEnd("`r").EndsWith(': lfs')) {
                    $problems.Add("Regra LFS divergente: $attribute")
                }
            }
        }
    }
    [pscustomobject]@{
        TrackedLfs = $entries.Count
        ExtensionRulesChecked = @($lfsExtensions | Sort-Object)
        AssetsChecked = $assets.Count
        ContentHashesChecked = [bool]$VerifyContent
        Problems = @($problems)
    } | ConvertTo-Json -Depth 4
    if ($problems.Count) { exit 1 }
    exit 0
} catch {
    [pscustomobject]@{ Error = $_.Exception.Message; ExitCode = 2 } | ConvertTo-Json -Depth 4
    exit 2
}
