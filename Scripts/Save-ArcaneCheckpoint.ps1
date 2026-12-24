[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidatePattern('^[A-Za-z0-9_.-]+$')][string]$TaskId,
    [Parameter(Mandatory)][string]$Owner,
    [Parameter(Mandatory)][string]$Summary,
    [ValidateSet('Lightweight', 'Full')][string]$Mode = 'Lightweight',
    [ValidateSet('Planejada', 'Em andamento', 'Em validação', 'Bloqueada', 'Concluída', 'Aguardando aprovação humana')][string]$State = 'Em andamento',
    [string]$LastAction = '',
    [string[]]$ValidationsDone = @(),
    [string[]]$ValidationsPending = @(),
    [string[]]$Issues = @(),
    [string]$NextAction = '',
    [ValidateRange(1, 10240)][int]$MaxCopyMB = 100,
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
    $warnings = New-Object 'Collections.Generic.List[string]'
    [int64]$copiedBytes = 0
    $prefix = $project.Root.TrimEnd('\', '/') + [IO.Path]::DirectorySeparatorChar
    foreach ($relative in $Files) {
        $full = [IO.Path]::GetFullPath((Join-Path $project.Root $relative))
        if (!$full.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase)) {
            throw "Arquivo fora do projeto: $relative"
        }
        if ($relative -match '(^|[\\/])(?:Saved|\.git)([\\/]|$)') {
            throw "Checkpoint não aceita esse caminho: $relative"
        }
        if (!(Test-Path -LiteralPath $full)) {
            $entries += [pscustomobject]@{ Path = $relative.Replace('\', '/'); State = 'Deleted'; Sha256 = $null; Bytes = 0; Copied = $false }
            continue
        }
        $item = Get-Item -LiteralPath $full
        if ($item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "Selecione um arquivo regular: $relative"
        }
        $before = (Get-FileHash -LiteralPath $full -Algorithm SHA256).Hash.ToLowerInvariant()
        $wasCopied = $false
        if ($Mode -eq 'Full') {
            $copiedBytes += [int64]$item.Length
            $destination = Join-Path (Join-Path $directory 'Files') $relative
            [IO.Directory]::CreateDirectory((Split-Path $destination -Parent)) | Out-Null
            Copy-Item -LiteralPath $full -Destination $destination
            $copiedHash = (Get-FileHash -LiteralPath $destination -Algorithm SHA256).Hash.ToLowerInvariant()
            $afterHash = (Get-FileHash -LiteralPath $full -Algorithm SHA256).Hash.ToLowerInvariant()
            if ($copiedHash -ne $before -or $afterHash -ne $before) {
                throw "Arquivo mudou durante a cópia: $relative"
            }
            $wasCopied = $true
        }
        $entries += [pscustomobject]@{
            Path = $relative.Replace('\', '/'); State = 'Preserved'; Sha256 = $before
            Bytes = [int64]$item.Length; Copied = $wasCopied
        }
    }
    if ($Mode -eq 'Full' -and ($copiedBytes / 1MB) -gt $MaxCopyMB) {
        $warnings.Add("Checkpoint Full copiou $([Math]::Round($copiedBytes / 1MB, 2)) MB (acima do aviso de $MaxCopyMB MB). Considere modo Lightweight ou limpeza autorizada.")
    }
    $branch = Invoke-ArcaneGit $project.Root @('branch', '--show-current')
    $head = Invoke-ArcaneGit $project.Root @('rev-parse', 'HEAD')
    $manifest = [pscustomobject]@{
        SchemaVersion = 2
        TaskId = $TaskId
        Mode = $Mode
        State = $State
        Owner = $Owner
        Summary = $Summary
        CreatedUtc = [DateTime]::UtcNow.ToString('o')
        Branch = $branch
        Head = $head
        SourceFingerprint = Get-ArcaneFingerprint $project
        LastAction = $LastAction
        ValidationsDone = @($ValidationsDone)
        ValidationsPending = @($ValidationsPending)
        Issues = @($Issues)
        NextAction = $NextAction
        CopiedBytes = $copiedBytes
        Warnings = @($warnings)
        Files = $entries
        Complete = $true
    }
    Write-ArcaneJson (Join-Path $directory 'Checkpoint.json') $manifest
    [pscustomobject]@{
        Complete = $true; Mode = $Mode; Directory = $directory
        Manifest = (Join-Path $directory 'Checkpoint.json')
        FileCount = $entries.Count; CopiedBytes = $copiedBytes; Warnings = @($warnings)
    } | ConvertTo-Json -Depth 5
    exit 0
} catch {
    [pscustomobject]@{ Complete = $false; Error = $_.Exception.Message; ExitCode = 2 } | ConvertTo-Json -Depth 4
    exit 2
}
