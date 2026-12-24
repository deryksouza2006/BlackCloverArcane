[CmdletBinding()]
param(
    [string]$ProjectRoot, [string]$ProjectFile, [string]$EngineRoot,
    [ValidatePattern('^[A-Za-z0-9_.]+$')][string]$Filter = 'ProjectArcane.Prototype',
    [ValidateRange(1, 10000)][int]$MinimumTests = 4,
    [ValidateRange(30, 14400)][int]$TimeoutSeconds = 900,
    [string]$AnalyzeLog, [switch]$DryRun, [switch]$RequireCurrentBinary
)
. "$PSScriptRoot/Arcane.Common.ps1"
$operation = $null
try {
    if ($AnalyzeLog) {
        $report = Get-ArcaneTestLog $AnalyzeLog $Filter $MinimumTests
        $report | ConvertTo-Json -Depth 5
        if (!$report.Passed) { exit 1 }
        exit 0
    }
    $project = Get-ArcaneProject $ProjectRoot $ProjectFile
    $engine = Get-ArcaneEngine $project $EngineRoot
    $executable = Join-Path $engine 'Engine/Binaries/Win64/UnrealEditor-Cmd.exe'
    if (!(Test-Path -LiteralPath $executable)) { throw 'UnrealEditor-Cmd ausente.' }
    $directory = Join-Path $project.Root ('Saved/Automation/Tests-' + [guid]::NewGuid().ToString('N'))
    $log = Join-Path $directory 'Automation.log'
    $arguments = @($project.File, ('-ExecCmds=Automation RunTests ' + $Filter),
        '-TestExit=Automation Test Queue Empty', '-Unattended', '-NullRHI', '-NoSound', '-stdout',
        ('-AbsLog=' + $log), ('-ReportExportPath=' + (Join-Path $directory 'Report')))
    if ($DryRun) {
        Write-Output ('SIMULAÇÃO. Executável ' + $executable)
        Write-Output ($arguments | ForEach-Object { ConvertTo-ArcaneArgument $_ })
        exit 0
    }
    $operation = Enter-ArcaneHeavyOperation $project
    & "$PSScriptRoot/Test-ArcanePreflight.ps1" -ProjectFile $project.File -RequireCurrentBinary:$RequireCurrentBinary | Write-Output
    if ($LASTEXITCODE -ne 0) { throw 'A correspondência exigida entre fonte e binário não foi confirmada.' }
    [IO.Directory]::CreateDirectory($directory) | Out-Null
    $result = Invoke-ArcaneNative $executable $arguments $project.Root $TimeoutSeconds
    $report = Get-ArcaneTestLog $log $Filter $MinimumTests
    Write-ArcaneJson (Join-Path $directory 'Summary.json') $report
    $report | ConvertTo-Json -Depth 5
    if ($result.ExitCode -ne 0 -or !$report.Passed) { exit 1 }
    exit 0
} catch { Write-Error $_ -ErrorAction Continue; exit 2 }
finally { if ($operation) { $operation.Dispose() } }
