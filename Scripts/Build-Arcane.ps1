[CmdletBinding()]
param(
    [string]$ProjectRoot, [string]$ProjectFile, [string]$EngineRoot,
    [ValidateSet('Development', 'DebugGame')][string]$Configuration = 'Development',
    [ValidateRange(1, 2)][int]$MaxParallelActions = 2,
    [ValidateRange(60, 14400)][int]$TimeoutSeconds = 3600,
    [switch]$DryRun
)
. "$PSScriptRoot/Arcane.Common.ps1"
$operation = $null
$before = $null
$head = $null
try {
    $project = Get-ArcaneProject $ProjectRoot $ProjectFile
    $engine = Get-ArcaneEngine $project $EngineRoot
    $dotnet = @(Get-ChildItem (Join-Path $engine 'Engine/Binaries/ThirdParty/DotNet') -Filter dotnet.exe -Recurse -File |
        Where-Object { $_.Directory.Name -eq 'win-x64' } | Sort-Object FullName -Descending)
    if (!$dotnet.Count) { throw 'Runtime .NET Win64 da engine ausente.' }
    $ubt = Join-Path $engine 'Engine/Binaries/DotNET/UnrealBuildTool/UnrealBuildTool.dll'
    if (!(Test-Path -LiteralPath $ubt)) { throw 'Unreal Build Tool ausente.' }
    $runId = [guid]::NewGuid().ToString('N')
    $automationDir = Join-Path $project.Root 'Saved/Automation'
    $log = Join-Path $automationDir ("Build-$Configuration-$runId.log")
    $streamLog = Join-Path $automationDir ("Build-$Configuration-$runId.streams.log")
    $arguments = @($ubt, ($project.Name + 'Editor'), 'Win64', $Configuration,
        ('-Project=' + $project.File), '-WaitMutex', '-NoHotReloadFromIDE',
        ('-MaxParallelActions=' + $MaxParallelActions), ('-Log=' + $log))
    $patches = @(Get-ArcaneLiveCodingPatches $project)
    if ($DryRun) {
        [pscustomobject]@{
            Mode = 'DryRun'
            Label = 'SIMULAÇÃO'
            Configuration = $Configuration
            Executable = $dotnet[0].FullName
            Arguments = @($arguments | ForEach-Object { ConvertTo-ArcaneArgument $_ })
            Log = $log
            LiveCodingPatches = $patches
        } | ConvertTo-Json -Depth 5
        exit 0
    }
    $operation = Enter-ArcaneHeavyOperation $project
    [IO.Directory]::CreateDirectory($automationDir) | Out-Null
    $before = Get-ArcaneFingerprint $project
    $head = Invoke-ArcaneGit $project.Root @('rev-parse', 'HEAD')
    $result = Invoke-ArcaneNative $dotnet[0].FullName $arguments $project.Root $TimeoutSeconds
    $utf8NoBom = New-Object Text.UTF8Encoding($false)
    $streamText = "=== EXIT CODE: $($result.ExitCode) ===`n=== STDOUT ===`n$($result.StdOut)`n=== STDERR ===`n$($result.StdErr)`n"
    [IO.File]::WriteAllText($streamLog, $streamText, $utf8NoBom)
    if (!(Test-Path -LiteralPath $log)) {
        [IO.File]::WriteAllText($log, $streamText, $utf8NoBom)
    }
    $receiptPath = Get-ArcaneBuildReceiptPath $project $Configuration
    $latestPath = Join-Path $automationDir 'BuildReceipt.json'
    if ($result.ExitCode -ne 0) {
        $failedReceipt = [pscustomobject]@{
            SchemaVersion = 2; Succeeded = $false; CompletedUtc = [DateTime]::UtcNow.ToString('o')
            Head = $head; SourceFingerprint = $before; Configuration = $Configuration
            Binary = $null; BinarySha256 = $null; ExitCode = $result.ExitCode
            Log = $log; StreamLog = $streamLog; LiveCodingPatches = $patches
        }
        Write-ArcaneJson $receiptPath $failedReceipt
        Write-ArcaneJson $latestPath $failedReceipt
        [pscustomobject]@{
            Succeeded = $false; Configuration = $Configuration; ExitCode = $result.ExitCode
            Log = $log; StreamLog = $streamLog; ReceiptPath = $receiptPath; LiveCodingPatches = $patches
        } | ConvertTo-Json -Depth 5
        exit $result.ExitCode
    }
    $after = Get-ArcaneFingerprint $project
    if ($before -ne $after) {
        $dirtyReceipt = [pscustomobject]@{
            SchemaVersion = 2; Succeeded = $false; CompletedUtc = [DateTime]::UtcNow.ToString('o')
            Head = $head; SourceFingerprint = $before; Configuration = $Configuration
            Binary = $null; BinarySha256 = $null; ExitCode = 2
            Reason = 'Fontes ou configurações mudaram durante o build.'
            Log = $log; StreamLog = $streamLog; LiveCodingPatches = $patches
        }
        Write-ArcaneJson $receiptPath $dirtyReceipt
        Write-ArcaneJson $latestPath $dirtyReceipt
        throw 'As fontes ou configurações mudaram durante o build. Recibo válido não emitido.'
    }
    $binaryRelative = Get-ArcaneBinaryRelativePath $project $Configuration
    $binary = Join-Path $project.Root $binaryRelative
    if (!(Test-Path -LiteralPath $binary)) { throw 'Build retornou zero, mas a DLL esperada está ausente.' }
    $receipt = [pscustomobject]@{
        SchemaVersion = 2; Succeeded = $true; CompletedUtc = [DateTime]::UtcNow.ToString('o')
        Head = $head; SourceFingerprint = $before; Configuration = $Configuration
        Binary = $binaryRelative
        BinarySha256 = (Get-FileHash -LiteralPath $binary -Algorithm SHA256).Hash.ToLowerInvariant()
        ExitCode = $result.ExitCode; Log = $log; StreamLog = $streamLog
        LiveCodingPatches = $patches
    }
    Write-ArcaneJson $receiptPath $receipt
    Write-ArcaneJson $latestPath $receipt
    [pscustomobject]@{
        Succeeded = $true; Configuration = $Configuration; ExitCode = $result.ExitCode
        Log = $log; StreamLog = $streamLog; ReceiptPath = $receiptPath
        Binary = $binaryRelative; LiveCodingPatches = $patches
    } | ConvertTo-Json -Depth 5
    exit 0
} catch {
    $failure = $_.Exception.Message
    if ($operation -and $before) {
        # Falhas de inicialização do processo e pós-validação também invalidam recibos anteriores.
        [IO.File]::AppendAllText($streamLog, "`n=== AUTOMATION ERROR ===`n$failure`n", (New-Object Text.UTF8Encoding($false)))
        if (!(Test-Path -LiteralPath $log)) {
            [IO.File]::WriteAllText($log, $failure, (New-Object Text.UTF8Encoding($false)))
        }
        $failedReceipt = [pscustomobject]@{
            SchemaVersion = 2; Succeeded = $false; CompletedUtc = [DateTime]::UtcNow.ToString('o')
            Head = $head; SourceFingerprint = $before; Configuration = $Configuration
            Binary = $null; BinarySha256 = $null; ExitCode = 2; Reason = $failure
            Log = $log; StreamLog = $streamLog; LiveCodingPatches = $patches
        }
        Write-ArcaneJson (Get-ArcaneBuildReceiptPath $project $Configuration) $failedReceipt
        Write-ArcaneJson (Join-Path $automationDir 'BuildReceipt.json') $failedReceipt
    }
    [pscustomobject]@{ Succeeded = $false; Error = $failure; ExitCode = 2 } | ConvertTo-Json -Depth 4
    exit 2
} finally { if ($operation) { $operation.Dispose() } }
