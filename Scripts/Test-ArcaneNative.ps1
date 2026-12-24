[CmdletBinding()]
param(
    [string]$ProjectRoot, [string]$ProjectFile, [string]$EngineRoot,
    [ValidateSet('Development', 'DebugGame')][string]$Configuration = 'Development',
    [ValidatePattern('^[A-Za-z0-9_.]+$')][string]$Filter = 'ProjectArcane.Prototype',
    [ValidateRange(1, 10000)][int]$MinimumTests = 4,
    [ValidateRange(30, 14400)][int]$TimeoutSeconds = 900,
    [string]$AnalyzeLog, [switch]$DryRun, [switch]$RequireCurrentBinary,
    [switch]$FailOnEnsure, [switch]$FailOnEngineError
)
. "$PSScriptRoot/Arcane.Common.ps1"
$operation = $null
try {
    if ($AnalyzeLog) {
        $report = Get-ArcaneTestLog $AnalyzeLog $Filter $MinimumTests ([bool]$FailOnEnsure) ([bool]$FailOnEngineError)
        [pscustomobject]@{
            Mode = 'AnalyzeLog'
            Historical = $true
            Log = $AnalyzeLog
            Report = $report
        } | ConvertTo-Json -Depth 6
        if (!$report.Passed) { exit 1 }
        exit 0
    }
    $project = Get-ArcaneProject $ProjectRoot $ProjectFile
    $engine = Get-ArcaneEngine $project $EngineRoot
    $executable = Join-Path $engine 'Engine/Binaries/Win64/UnrealEditor-Cmd.exe'
    if (!(Test-Path -LiteralPath $executable)) { throw 'UnrealEditor-Cmd ausente.' }
    $directory = Join-Path $project.Root ('Saved/Automation/Tests-' + $Configuration + '-' + [guid]::NewGuid().ToString('N'))
    $log = Join-Path $directory 'Automation.log'
    $arguments = @($project.File, ('-ExecCmds=Automation RunTests ' + $Filter),
        '-TestExit=Automation Test Queue Empty', '-Unattended', '-NullRHI', '-NoSound', '-stdout',
        ('-AbsLog=' + $log), ('-ReportExportPath=' + (Join-Path $directory 'Report')))
    if ($Configuration -eq 'DebugGame') {
        $arguments += '-DebugGame'
    }
    if ($DryRun) {
        [pscustomobject]@{
            Mode = 'DryRun'
            Label = 'SIMULAÇÃO'
            Configuration = $Configuration
            Executable = $executable
            Arguments = @($arguments | ForEach-Object { ConvertTo-ArcaneArgument $_ })
            Log = $log
        } | ConvertTo-Json -Depth 5
        exit 0
    }
    $operation = Enter-ArcaneHeavyOperation $project
    $preflight = Get-ArcanePreflightState $project $Configuration
    if ($RequireCurrentBinary -and !$preflight.BinaryCurrent) {
        [pscustomobject]@{
            Mode = 'Real'; Passed = $false; ExitCode = 2
            Error = "Correspondência exigida entre fonte, configuração $Configuration e binário não confirmada."
            Preflight = $preflight
        } | ConvertTo-Json -Depth 6
        exit 2
    }
    [IO.Directory]::CreateDirectory($directory) | Out-Null
    $result = Invoke-ArcaneNative $executable $arguments $project.Root $TimeoutSeconds
    $streamLog = Join-Path $directory 'Streams.log'
    $utf8NoBom = New-Object Text.UTF8Encoding($false)
    [IO.File]::WriteAllText($streamLog, "=== EXIT CODE: $($result.ExitCode) ===`n=== STDOUT ===`n$($result.StdOut)`n=== STDERR ===`n$($result.StdErr)`n", $utf8NoBom)
    $report = Get-ArcaneTestLog $log $Filter $MinimumTests ([bool]$FailOnEnsure) ([bool]$FailOnEngineError)
    $payload = [pscustomobject]@{
        Mode = 'Real'
        Configuration = $Configuration
        ProcessExitCode = $result.ExitCode
        Passed = ($result.ExitCode -eq 0 -and $report.Passed)
        Log = $log
        StreamLog = $streamLog
        Preflight = $preflight
        Report = $report
    }
    Write-ArcaneJson (Join-Path $directory 'Summary.json') $payload
    $payload | ConvertTo-Json -Depth 7
    if (!$payload.Passed) { exit 1 }
    exit 0
} catch {
    [pscustomobject]@{ Passed = $false; Error = $_.Exception.Message; ExitCode = 2 } | ConvertTo-Json -Depth 4
    exit 2
} finally { if ($operation) { $operation.Dispose() } }
