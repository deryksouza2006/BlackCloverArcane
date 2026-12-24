[CmdletBinding()]
param(
    [string]$ProjectRoot, [string]$ProjectFile,
    [ValidateSet('Development', 'DebugGame')][string]$Configuration = 'Development',
    [switch]$RequireCurrentBinary,
    [switch]$FailOnLiveCodingPatches
)
. "$PSScriptRoot/Arcane.Common.ps1"
try {
    $project = Get-ArcaneProject $ProjectRoot $ProjectFile
    $state = Get-ArcanePreflightState $project $Configuration
    $state | ConvertTo-Json -Depth 5
    if ($RequireCurrentBinary -and !$state.BinaryCurrent) { exit 2 }
    if ($FailOnLiveCodingPatches -and $state.LiveCodingPatches.Count -gt 0) { exit 2 }
    exit 0
} catch {
    [pscustomobject]@{ Error = $_.Exception.Message; ExitCode = 2 } | ConvertTo-Json -Depth 4
    exit 2
}
