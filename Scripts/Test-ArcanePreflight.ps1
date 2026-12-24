[CmdletBinding()]
param([string]$ProjectRoot, [string]$ProjectFile, [switch]$RequireCurrentBinary)
. "$PSScriptRoot/Arcane.Common.ps1"
try {
    $project = Get-ArcaneProject $ProjectRoot $ProjectFile
    $branch = Invoke-ArcaneGit $project.Root @('branch', '--show-current')
    $head = Invoke-ArcaneGit $project.Root @('rev-parse', 'HEAD')
    $status = Invoke-ArcaneGit $project.Root @('status', '--short', '--untracked-files=all')
    $lfs = Invoke-ArcaneGit $project.Root @('lfs', 'version')
    $fingerprint = Get-ArcaneFingerprint $project
    $receiptPath = Join-Path $project.Root 'Saved/Automation/BuildReceipt.json'
    $binaryState = 'Sem recibo verificável para as fontes atuais'
    $current = $false
    if (Test-Path -LiteralPath $receiptPath) {
        $receipt = Get-Content -LiteralPath $receiptPath -Raw | ConvertFrom-Json
        $binary = Join-Path $project.Root $receipt.Binary
        $current = $receipt.SourceFingerprint -eq $fingerprint -and (Test-Path -LiteralPath $binary)
        if ($current) { $current = (Get-FileHash -LiteralPath $binary).Hash -eq $receipt.BinarySha256 }
        if ($current) { $binaryState = 'Fonte e binário correspondem ao recibo de build' }
    }
    [pscustomobject]@{
        Project = $project.Name; Branch = $branch; Head = $head; GitLfs = $lfs
        LocalChanges = $status; SourceFingerprint = $fingerprint; BinaryState = $binaryState
    } | ConvertTo-Json -Depth 4
    if ($RequireCurrentBinary -and !$current) { exit 2 }
    exit 0
} catch { Write-Error $_ -ErrorAction Continue; exit 2 }
