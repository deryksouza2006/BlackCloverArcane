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
try {
    $project = Get-ArcaneProject $ProjectRoot $ProjectFile
    $engine = Get-ArcaneEngine $project $EngineRoot
    $dotnet = @(Get-ChildItem (Join-Path $engine 'Engine/Binaries/ThirdParty/DotNet') -Filter dotnet.exe -Recurse -File |
        Where-Object { $_.Directory.Name -eq 'win-x64' } | Sort-Object FullName -Descending)
    if (!$dotnet.Count) { throw 'Runtime .NET Win64 da engine ausente.' }
    $ubt = Join-Path $engine 'Engine/Binaries/DotNET/UnrealBuildTool/UnrealBuildTool.dll'
    if (!(Test-Path -LiteralPath $ubt)) { throw 'Unreal Build Tool ausente.' }
    $log = Join-Path $project.Root ('Saved/Automation/Build-' + [guid]::NewGuid().ToString('N') + '.log')
    $arguments = @($ubt, ($project.Name + 'Editor'), 'Win64', $Configuration,
        ('-Project=' + $project.File), '-WaitMutex', '-NoHotReloadFromIDE',
        ('-MaxParallelActions=' + $MaxParallelActions), ('-Log=' + $log))
    if ($DryRun) {
        Write-Output ('SIMULAÇÃO. Executável ' + $dotnet[0].FullName)
        Write-Output ($arguments | ForEach-Object { ConvertTo-ArcaneArgument $_ })
        exit 0
    }
    $operation = Enter-ArcaneHeavyOperation $project
    $before = Get-ArcaneFingerprint $project
    $result = Invoke-ArcaneNative $dotnet[0].FullName $arguments $project.Root $TimeoutSeconds
    if ($result.ExitCode -ne 0) { throw "Build falhou com código $($result.ExitCode). Consulte $log" }
    if ($before -ne (Get-ArcaneFingerprint $project)) { throw 'As fontes mudaram durante o build. Recibo não emitido.' }
    $suffix = ''
    if ($Configuration -eq 'DebugGame') { $suffix = '-Win64-DebugGame' }
    $binaryRelative = 'Binaries/Win64/UnrealEditor-' + $project.Module + $suffix + '.dll'
    $binary = Join-Path $project.Root $binaryRelative
    if (!(Test-Path -LiteralPath $binary)) { throw 'Build retornou zero, mas a DLL esperada está ausente.' }
    $receipt = [pscustomobject]@{
        CompletedUtc = [DateTime]::UtcNow.ToString('o'); Head = Invoke-ArcaneGit $project.Root @('rev-parse', 'HEAD')
        SourceFingerprint = $before; Binary = $binaryRelative
        BinarySha256 = (Get-FileHash -LiteralPath $binary).Hash; ExitCode = $result.ExitCode
        Configuration = $Configuration; Log = $log
    }
    Write-ArcaneJson (Join-Path $project.Root 'Saved/Automation/BuildReceipt.json') $receipt
    Write-Output "Build concluído. Código 0. Evidência em $log"
    exit 0
} catch { Write-Error $_ -ErrorAction Continue; exit 2 }
finally { if ($operation) { $operation.Dispose() } }
