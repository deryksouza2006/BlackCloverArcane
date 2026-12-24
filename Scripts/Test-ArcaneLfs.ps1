[CmdletBinding()]
param([string]$ProjectRoot, [string]$ProjectFile, [switch]$VerifyContent)
. "$PSScriptRoot/Arcane.Common.ps1"
try {
    $project = Get-ArcaneProject $ProjectRoot $ProjectFile
    $entries = (Invoke-ArcaneGit $project.Root @('lfs', 'ls-files', '--long')) -split "`n" | Where-Object { $_ }
    $gitDirectory = Invoke-ArcaneGit $project.Root @('rev-parse', '--path-format=absolute', '--git-common-dir')
    $problems = New-Object 'Collections.Generic.List[string]'
    foreach ($entry in $entries) {
        if ($entry -notmatch '^([0-9a-f]{64}) ([*-]) (.+)$') { $problems.Add('Entrada LFS não reconhecida'); continue }
        $oid = $Matches[1]
        $relative = $Matches[3].TrimEnd("`r")
        $object = Join-Path $gitDirectory ('lfs/objects/' + $oid.Substring(0, 2) + '/' + $oid.Substring(2, 2) + '/' + $oid)
        if (!(Test-Path -LiteralPath $object)) { $problems.Add("Objeto local ausente para $relative"); continue }
        if ($VerifyContent -and (Get-FileHash -LiteralPath $object).Hash -ne $oid) { $problems.Add("Hash LFS divergente para $relative") }
        $file = Join-Path $project.Root $relative
        if (Test-Path -LiteralPath $file) {
            $stream = [IO.File]::OpenRead($file)
            try { $buffer = New-Object byte[] 128; $count = $stream.Read($buffer, 0, 128) }
            finally { $stream.Dispose() }
            if ([Text.Encoding]::UTF8.GetString($buffer, 0, $count).StartsWith('version https://git-lfs.github.com/spec/v1')) {
                $problems.Add("Ponteiro sem conteúdo materializado em $relative")
            }
        } else { $problems.Add("Arquivo ausente em $relative") }
    }
    $assets = @(Get-ChildItem (Join-Path $project.Root 'Content') -Recurse -File | Where-Object { $_.Extension -in '.uasset', '.umap' })
    for ($offset = 0; $offset -lt $assets.Count; $offset += 64) {
        $last = [Math]::Min($offset + 63, $assets.Count - 1)
        $paths = @($assets[$offset..$last] | ForEach-Object { $_.FullName.Substring($project.Root.Length + 1) })
        $attributes = Invoke-ArcaneGit $project.Root (@('check-attr', 'filter', '--') + $paths)
        foreach ($attribute in ($attributes -split "`n")) {
            if (!$attribute.TrimEnd("`r").EndsWith(': lfs')) { $problems.Add("Regra LFS divergente $attribute") }
        }
    }
    [pscustomobject]@{ TrackedLfs = @($entries).Count; AssetsChecked = $assets.Count; ContentHashesChecked = [bool]$VerifyContent; Problems = @($problems) } | ConvertTo-Json
    if ($problems.Count) { exit 1 }
    exit 0
} catch { Write-Error $_ -ErrorAction Continue; exit 2 }
