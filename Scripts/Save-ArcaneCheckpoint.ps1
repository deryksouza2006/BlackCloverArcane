[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidatePattern('^[A-Za-z0-9_.-]+$')][string]$TaskId,
    [Parameter(Mandatory)][string]$Owner,
    [Parameter(Mandatory)][string]$Summary,
    [string]$ProjectRoot, [string]$ProjectFile, [string[]]$Files
)
. "$PSScriptRoot/Arcane.Common.ps1"
try {
    $project = Get-ArcaneProject $ProjectRoot $ProjectFile
    if (!$Files) {
        $changed = Invoke-ArcaneGit $project.Root @('diff', 'HEAD', '--name-only', '-z')
        $new = Invoke-ArcaneGit $project.Root @('ls-files', '--others', '--exclude-standard', '-z')
        $Files = @(($changed + [char]0 + $new) -split "`0" | Where-Object { $_ } | Sort-Object -Unique)
    }
    $directory = Join-Path $project.Root ('Saved/Checkpoints/' + $TaskId + '-' + [DateTime]::UtcNow.ToString('yyyyMMddTHHmmss') + '-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    [IO.Directory]::CreateDirectory($directory) | Out-Null
    $entries = @()
    foreach ($relative in $Files) {
        $full = [IO.Path]::GetFullPath((Join-Path $project.Root $relative))
        if (!$full.StartsWith($project.Root + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
            throw "Arquivo fora do projeto $relative"
        }
        if ($relative -match '(^|[\\/])(?:Saved|\.git)([\\/]|$)') { throw "Checkpoint não aceita esse caminho $relative" }
        if (!(Test-Path -LiteralPath $full)) { $entries += [pscustomobject]@{ Path = $relative; State = 'Deleted'; Sha256 = $null }; continue }
        $item = Get-Item -LiteralPath $full
        if ($item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw "Selecione um arquivo regular $relative" }
        $destination = Join-Path (Join-Path $directory 'Files') $relative
        [IO.Directory]::CreateDirectory((Split-Path $destination -Parent)) | Out-Null
        $before = (Get-FileHash -LiteralPath $full).Hash
        Copy-Item -LiteralPath $full -Destination $destination
        $copied = (Get-FileHash -LiteralPath $destination).Hash
        if ($copied -ne $before -or (Get-FileHash -LiteralPath $full).Hash -ne $before) { throw "Arquivo mudou durante a cópia $relative" }
        $entries += [pscustomobject]@{ Path = $relative; State = 'Preserved'; Sha256 = $copied }
    }
    Write-ArcaneJson (Join-Path $directory 'Checkpoint.json') ([pscustomobject]@{
        TaskId = $TaskId; Owner = $Owner; Summary = $Summary; CreatedUtc = [DateTime]::UtcNow.ToString('o')
        Branch = Invoke-ArcaneGit $project.Root @('branch', '--show-current')
        Head = Invoke-ArcaneGit $project.Root @('rev-parse', 'HEAD'); SourceFingerprint = Get-ArcaneFingerprint $project
        Files = $entries; Complete = $true
    })
    Write-Output "Checkpoint verificado em $directory. Arquivos $($entries.Count)."
    exit 0
} catch { Write-Error $_ -ErrorAction Continue; exit 2 }
