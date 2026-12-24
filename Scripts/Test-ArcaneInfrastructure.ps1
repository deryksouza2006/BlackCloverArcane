[CmdletBinding()]
param([string]$ProjectRoot, [string]$EngineRoot)
. "$PSScriptRoot/Arcane.Common.ps1"
$results = New-Object 'Collections.Generic.List[object]'
function Assert-Check([string]$Name, [bool]$Passed) {
    $results.Add([pscustomobject]@{ Check = $Name; Passed = $Passed })
    if (!$Passed) { throw "Verificação falhou em $Name" }
}
function Invoke-Script([string]$Name, [string[]]$Arguments) {
    $shell = (Get-Process -Id $PID).Path
    Invoke-ArcaneNative $shell (@('-NoProfile', '-File', (Join-Path $PSScriptRoot $Name)) + $Arguments) $project.Root 120
}
try {
    $project = Get-ArcaneProject $ProjectRoot ''
    $engine = Get-ArcaneEngine $project $EngineRoot
    $directory = Join-Path $project.Root ('Saved/Automation/Infrastructure-' + [guid]::NewGuid().ToString('N'))
    [IO.Directory]::CreateDirectory($directory) | Out-Null
    $before = Get-ArcaneFingerprint $project

    # 1. Sintaxe PowerShell 5.1 em todos os scripts
    foreach ($script in Get-ChildItem $PSScriptRoot -Filter '*.ps1') {
        $tokens = $null
        $errors = $null
        [Management.Automation.Language.Parser]::ParseFile($script.FullName, [ref]$tokens, [ref]$errors) | Out-Null
        Assert-Check ('Sintaxe ' + $script.Name) (@($errors).Count -eq 0)
    }

    # 2. Pré-validação real somente leitura + JSON válido único
    $preflight = Invoke-Script 'Test-ArcanePreflight.ps1' @('-ProjectRoot', $project.Root)
    $preflightJson = $preflight.StdOut | ConvertFrom-Json
    Assert-Check 'Pré-validação real retorna JSON válido' ($preflight.ExitCode -eq 0 -and $null -ne $preflightJson.BinaryStatus)

    # 3. Simulações DryRun retornam JSON válido
    foreach ($name in 'Build-Arcane.ps1', 'Test-ArcaneNative.ps1') {
        $dry = Invoke-Script $name @('-ProjectRoot', $project.Root, '-EngineRoot', $engine, '-DryRun')
        $dryJson = $dry.StdOut | ConvertFrom-Json
        Assert-Check ('Simulação JSON válido ' + $name) ($dry.ExitCode -eq 0 -and $dryJson.Mode -eq 'DryRun')
    }

    # 4. Fixture sintética de recibos Development vs DebugGame, corrompido e falha
    $fxProj = Join-Path $directory 'FixtureProject'
    [IO.Directory]::CreateDirectory((Join-Path $fxProj 'Source')) | Out-Null
    [IO.Directory]::CreateDirectory((Join-Path $fxProj 'Config')) | Out-Null
    [IO.Directory]::CreateDirectory((Join-Path $fxProj 'Binaries/Win64')) | Out-Null
    [IO.Directory]::CreateDirectory((Join-Path $fxProj 'Saved/Automation')) | Out-Null
    Set-Content -LiteralPath (Join-Path $fxProj 'Demo.uproject') -Encoding UTF8 -Value '{"Modules":[{"Name":"Demo","Type":"Runtime"}],"EngineAssociation":"5.9"}'
    Set-Content -LiteralPath (Join-Path $fxProj 'Source/Demo.cpp') -Encoding UTF8 -Value "int x = 1;`r`n"
    Set-Content -LiteralPath (Join-Path $fxProj 'Config/DefaultEngine.ini') -Encoding UTF8 -Value "Key=1`r`n"
    $fxObj = Get-ArcaneProject $fxProj ''
    $fpCrlf = Get-ArcaneFingerprint $fxObj
    [IO.File]::WriteAllText((Join-Path $fxProj 'Source/Demo.cpp'), "int x = 1;`n", (New-Object Text.UTF8Encoding($false)))
    $fpLf = Get-ArcaneFingerprint $fxObj
    Assert-Check 'Fingerprint normaliza CRLF e LF' ($fpCrlf -eq $fpLf)
    [IO.File]::WriteAllText((Join-Path $fxProj 'Config/DefaultEngine.ini'), "Key=2`n", (New-Object Text.UTF8Encoding($false)))
    $fpConfigChanged = Get-ArcaneFingerprint $fxObj
    Assert-Check 'Fingerprint detecta mudança em Config/*.ini' ($fpConfigChanged -ne $fpLf)

    # Patch residual de Live Coding (apenas diagnóstico)
    Set-Content -LiteralPath (Join-Path $fxProj 'Binaries/Win64/UnrealEditor-Demo_patch_0.dll') -Value 'fake'
    $patches = @(Get-ArcaneLiveCodingPatches $fxObj)
    Assert-Check 'Detecta patch residual Live Coding sem excluir' ($patches.Count -eq 1 -and (Test-Path -LiteralPath (Join-Path $fxProj 'Binaries/Win64/UnrealEditor-Demo_patch_0.dll')))

    # Recibo DebugGame não satisfaz Development
    $dbgDll = Join-Path $fxProj 'Binaries/Win64/UnrealEditor-Demo-Win64-DebugGame.dll'
    Set-Content -LiteralPath $dbgDll -Value 'dll-dbg'
    $dbgHash = (Get-FileHash -LiteralPath $dbgDll -Algorithm SHA256).Hash.ToLowerInvariant()
    Write-ArcaneJson (Join-Path $fxProj 'Saved/Automation/BuildReceipt.json') ([pscustomobject]@{
        SchemaVersion = 2; Succeeded = $true; Configuration = 'DebugGame'
        SourceFingerprint = $fpConfigChanged; Binary = 'Binaries/Win64/UnrealEditor-Demo-Win64-DebugGame.dll'
        BinarySha256 = $dbgHash; ExitCode = 0
    })
    $devCheck = Test-ArcaneBuildReceipt $fxObj 'Development' $fpConfigChanged
    $dbgCheck = Test-ArcaneBuildReceipt $fxObj 'DebugGame' $fpConfigChanged
    Assert-Check 'Recibo DebugGame rejeitado para Development' (!$devCheck.IsCurrent -and $devCheck.Status -eq 'ConfigurationMismatch')
    Assert-Check 'Recibo DebugGame aceito para DebugGame' ($dbgCheck.IsCurrent -and $dbgCheck.Status -eq 'Valid')

    # Recibo corrompido
    Set-Content -LiteralPath (Join-Path $fxProj 'Saved/Automation/BuildReceipt-Development.json') -Encoding UTF8 -Value '{corrompido'
    $badReceipt = Test-ArcaneBuildReceipt $fxObj 'Development' $fpConfigChanged
    Assert-Check 'Recibo corrompido retorna InvalidReceipt' (!$badReceipt.IsCurrent -and $badReceipt.Status -eq 'InvalidReceipt')

    # Recibo de falha
    Write-ArcaneJson (Join-Path $fxProj 'Saved/Automation/BuildReceipt-Development.json') ([pscustomobject]@{
        SchemaVersion = 2; Succeeded = $false; Configuration = 'Development'
        SourceFingerprint = $fpConfigChanged; ExitCode = 6
    })
    $failedReceipt = Test-ArcaneBuildReceipt $fxObj 'Development' $fpConfigChanged
    Assert-Check 'Recibo de falha preserva status BuildFailed' (!$failedReceipt.IsCurrent -and $failedReceipt.Status -eq 'BuildFailed')

    # 5. Parser de logs: Fatal, Assertion, Ensure, ProjectError, EngineError, Warning, UnknownError
    $richLog = Join-Path $directory 'Rich.log'
    @(
        'LogArcane: Error: Falha real do projeto',
        'LogD3D12RHI: Ensure condition failed: NvapiStatus == NVAPI_OK',
        'LogAIAssistant: Error: Navegador indisponivel',
        'LogTemp: Warning: Aviso comum',
        'LogFoo: Error: Erro desconhecido',
        'Test Completed. Result={Success} Name={T1} Path={ProjectArcane.Prototype.T1}',
        'Automation Test Queue Empty 1 tests performed.',
        'RequestExitWithStatus(1, 0, Test)'
    ) | Set-Content -LiteralPath $richLog -Encoding UTF8
    $richParsed = Get-ArcaneTestLog $richLog 'ProjectArcane.Prototype' 1 $false $false
    Assert-Check 'Classificação diferenciada de logs e falha em ProjectError' (!$richParsed.Passed -and $richParsed.Counts.ProjectError -eq 1 -and $richParsed.Counts.Ensure -eq 1 -and $richParsed.Counts.EngineError -eq 1 -and $richParsed.Counts.Warning -eq 1 -and $richParsed.Counts.UnknownError -eq 1)

    $ensureOnlyLog = Join-Path $directory 'EnsureOnly.log'
    @(
        'LogD3D12RHI: Ensure condition failed: NvapiStatus == NVAPI_OK',
        'LogTemp: Warning: Aviso interno',
        'Test Completed. Result={Success} Name={T1} Path={ProjectArcane.Prototype.T1}',
        'Automation Test Queue Empty 1 tests performed.',
        'RequestExitWithStatus(1, 0, Test)'
    ) | Set-Content -LiteralPath $ensureOnlyLog -Encoding UTF8
    $ensurePass = Get-ArcaneTestLog $ensureOnlyLog 'ProjectArcane.Prototype' 1 $false $false
    $ensureFail = Get-ArcaneTestLog $ensureOnlyLog 'ProjectArcane.Prototype' 1 $true $false
    Assert-Check 'Ensure e Warning não bloqueiam por padrão, mas FailOnEnsure bloqueia' ($ensurePass.Passed -and !$ensureFail.Passed)

    $assertLog = Join-Path $directory 'Assert.log'
    @(
        'Assertion failed: IsValid(World)',
        'Test Completed. Result={Success} Name={T1} Path={ProjectArcane.Prototype.T1}',
        'Automation Test Queue Empty 1 tests performed.',
        'RequestExitWithStatus(1, 0, Test)'
    ) | Set-Content -LiteralPath $assertLog -Encoding UTF8
    $assertRes = Get-ArcaneTestLog $assertLog 'ProjectArcane.Prototype' 1 $false $false
    Assert-Check 'Assertion failed bloqueia resultado' (!$assertRes.Passed -and $assertRes.Counts.Assertion -eq 1)

    # 6. Validação documental + fixtures negativas
    $docs = Invoke-Script 'Test-ArcaneDocs.ps1' @('-ProjectRoot', $project.Root)
    Assert-Check 'Validação documental real' ($docs.ExitCode -eq 0)
    $fixtures = Join-Path $directory 'Docs fixture'
    [IO.Directory]::CreateDirectory($fixtures) | Out-Null
    Set-Content -LiteralPath (Join-Path $fixtures 'A.md') -Encoding UTF8 -Value "# A`n[[Ausente]]`n[quebrado](nao-existe.md)"
    $badDocs = Invoke-Script 'Test-ArcaneDocs.ps1' @('-ProjectRoot', $project.Root, '-DocsRoot', $fixtures, '-LinksOnly')
    Assert-Check 'Wikilink e link Markdown ausentes detectados' ($badDocs.ExitCode -eq 1)

    # 7. Checkpoint leve e rejeição de caminho externo
    $ckpt = Invoke-Script 'Save-ArcaneCheckpoint.ps1' @('-ProjectRoot', $project.Root, '-TaskId', 'PRE03-test',
        '-Owner', 'principal', '-Summary', 'Fixture leve', '-Mode', 'Lightweight', '-Files', 'Docs/Indice.md')
    $ckptJson = $ckpt.StdOut | ConvertFrom-Json
    Assert-Check 'Checkpoint Lightweight válido sem cópia' ($ckpt.ExitCode -eq 0 -and $ckptJson.Complete -and $ckptJson.CopiedBytes -eq 0)
    $outside = Invoke-Script 'Save-ArcaneCheckpoint.ps1' @('-ProjectRoot', $project.Root, '-TaskId', 'PRE03-out',
        '-Owner', 'principal', '-Summary', 'Rejeição', '-Files', '../outside.txt')
    Assert-Check 'Checkpoint rejeita arquivo fora do projeto' ($outside.ExitCode -eq 2)

    # 8. Métricas com propriedades/timestamp ausentes ou inválidos
    $metricsPath = Join-Path $directory 'Metrics.jsonl'
    @(
        '{"type":"session_meta","payload":{"cli_version":"0.179.0"}}',
        '{"type":"turn_context","payload":{"turn_id":"t1","model":"m","effort":"medium"}}',
        '{"type":"token_usage_record","timestamp":"2026-12-24T00:00:00Z","payload":{"response_id":"r1","turn_id":"t1","usage":{"input_tokens":10,"output_tokens":2,"total_tokens":12}}}',
        '{"type":"token_usage_record","timestamp":"not-a-date","payload":{"response_id":"r2","turn_id":"t1","usage":{"input_tokens":5}}}',
        '{"type":"token_usage_record","payload":{"response_id":"r3"}}',
        '{invalid-json'
    ) | Set-Content -LiteralPath $metricsPath -Encoding UTF8
    $metrics = Invoke-Script 'Measure-ArcaneAIUsage.ps1' @('-SessionPath', $metricsPath, '-TaskId', 'PRE03-metrics')
    $mJson = $metrics.StdOut | ConvertFrom-Json
    Assert-Check 'Métricas tratam timestamp e usage inválidos sem crashar' ($metrics.ExitCode -eq 1 -and $mJson.InvalidUsageRecords -eq 2 -and $mJson.MalformedLines -eq 1)

    # 9. Integridade das fontes originais
    Assert-Check 'Fontes e configurações preservadas' ($before -eq (Get-ArcaneFingerprint $project))

    Write-ArcaneJson (Join-Path $directory 'Validation.json') ([pscustomobject]@{
        DateUtc = [DateTime]::UtcNow.ToString('o'); Checks = $results.ToArray(); ExitCode = 0
        Scope = 'Infraestrutura leve Windows PowerShell 5.1. Builds e testes Unreal apenas simulados.'
    })
    $results | Format-Table -AutoSize
    Write-Output "Evidência em $directory"
    exit 0
} catch {
    if (Get-Variable directory -ErrorAction SilentlyContinue) {
        Write-ArcaneJson (Join-Path $directory 'Validation.json') ([pscustomobject]@{ Checks = $results.ToArray(); ExitCode = 1; Error = $_.Exception.Message })
    }
    Write-Error $_ -ErrorAction Continue
    exit 1
}
