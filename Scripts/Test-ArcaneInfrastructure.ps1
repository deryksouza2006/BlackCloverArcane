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
    foreach ($script in Get-ChildItem $PSScriptRoot -Filter '*.ps1') {
        $tokens = $null
        $errors = $null
        [Management.Automation.Language.Parser]::ParseFile($script.FullName, [ref]$tokens, [ref]$errors) | Out-Null
        Assert-Check ('Sintaxe ' + $script.Name) (@($errors).Count -eq 0)
    }
    $preflight = Invoke-Script 'Test-ArcanePreflight.ps1' @('-ProjectRoot', $project.Root)
    Assert-Check 'Pré-validação real somente leitura' ($preflight.ExitCode -eq 0)
    foreach ($name in 'Build-Arcane.ps1', 'Test-ArcaneNative.ps1') {
        $dry = Invoke-Script $name @('-ProjectRoot', $project.Root, '-EngineRoot', $engine, '-DryRun')
        Assert-Check ('Simulação ' + $name) ($dry.ExitCode -eq 0 -and $dry.StdOut -match 'SIMULAÇÃO')
    }
    $docs = Invoke-Script 'Test-ArcaneDocs.ps1' @('-ProjectRoot', $project.Root)
    Assert-Check 'Links, roadmap, rastreabilidade e perfis' ($docs.ExitCode -eq 0)
    $fixtures = Join-Path $directory 'Docs fixture'
    [IO.Directory]::CreateDirectory($fixtures) | Out-Null
    Set-Content -LiteralPath (Join-Path $fixtures 'A.md') -Encoding UTF8 -Value "# A`n[[Ausente]]"
    $badDocs = Invoke-Script 'Test-ArcaneDocs.ps1' @('-ProjectRoot', $project.Root, '-DocsRoot', $fixtures, '-LinksOnly')
    Assert-Check 'Destino ausente é detectado, incluindo caminho com espaços' ($badDocs.ExitCode -eq 1)
    Set-Content -LiteralPath (Join-Path $fixtures 'A.md') -Encoding UTF8 -Value "# A`n[[A#Ausente]]"
    $badHeading = Invoke-Script 'Test-ArcaneDocs.ps1' @('-ProjectRoot', $project.Root, '-DocsRoot', $fixtures, '-LinksOnly')
    Assert-Check 'Título ausente é detectado' ($badHeading.ExitCode -eq 1)
    $historical = Join-Path $project.Root 'Saved/Logs/Sprint02-Recovery-Automation-Final.log'
    $logCheck = Invoke-Script 'Test-ArcaneNative.ps1' @('-AnalyzeLog', $historical)
    Assert-Check 'Análise da evidência histórica, sem executar testes' ($logCheck.ExitCode -eq 0)
    $fakeLog = Join-Path $directory 'Incomplete.log'
    Set-Content -LiteralPath $fakeLog -Encoding UTF8 -Value 'LogWindows: RequestExitWithStatus(1, 0, Test)'
    $incomplete = Invoke-Script 'Test-ArcaneNative.ps1' @('-AnalyzeLog', $fakeLog)
    Assert-Check 'Saída zero sem testes é rejeitada' ($incomplete.ExitCode -eq 1)
    $failedLog = @(
        'Test Completed. Result={Fail} Name={Bad} Path={ProjectArcane.Prototype.Bad}',
        'Automation Test Queue Empty 1 tests performed.',
        'RequestExitWithStatus(1, 0, Test)')
    Set-Content -LiteralPath $fakeLog -Encoding UTF8 -Value $failedLog
    $failed = Invoke-Script 'Test-ArcaneNative.ps1' @('-AnalyzeLog', $fakeLog, '-MinimumTests', '1')
    Assert-Check 'Falha de teste é rejeitada com processo zero' ($failed.ExitCode -eq 1)
    $filter = Invoke-Script 'Select-ArcaneLog.ps1' @('-Path', $historical, '-MaxEntries', '2', '-Context', '0')
    Assert-Check 'Filtro limitado de log histórico' ($filter.ExitCode -eq 0 -and $filter.StdOut -match 'Limite exibido 2')
    $lfs = Invoke-Script 'Test-ArcaneLfs.ps1' @('-ProjectRoot', $project.Root)
    Assert-Check 'LFS local e regras de assets' ($lfs.ExitCode -eq 0)
    $checkpoint = Invoke-Script 'Save-ArcaneCheckpoint.ps1' @('-ProjectRoot', $project.Root, '-TaskId', 'S025-test',
        '-Owner', 'principal', '-Summary', 'Verificação local do checkpoint', '-Files', 'Docs/Indice.md')
    Assert-Check 'Checkpoint com cópia e conferência de hash' ($checkpoint.ExitCode -eq 0)
    $outside = Invoke-Script 'Save-ArcaneCheckpoint.ps1' @('-ProjectRoot', $project.Root, '-TaskId', 'S025-outside',
        '-Owner', 'principal', '-Summary', 'Fixture de rejeição', '-Files', '../outside.txt')
    Assert-Check 'Checkpoint rejeita arquivo fora do projeto' ($outside.ExitCode -eq 2)
    $metricsPath = Join-Path $directory 'Metrics.jsonl'
    $records = @(
        @{ type = 'session_meta'; payload = @{ cli_version = '0.179.0' } },
        @{ type = 'turn_context'; payload = @{ turn_id = 'turn1'; model = 'fixture-model'; effort = 'medium' } },
        @{ type = 'event_msg'; payload = @{ type = 'task_started'; turn_id = 'turn1' } },
        @{ type = 'token_usage_record'; timestamp = '2026-12-24T00:00:00Z'; payload = @{ response_id = 'r1'; turn_id = 'turn1'; usage = @{ input_tokens = 10; cached_input_tokens = 3; output_tokens = 2; reasoning_output_tokens = 0; total_tokens = 12 } } },
        @{ type = 'token_usage_record'; timestamp = '2026-12-24T00:00:01Z'; payload = @{ response_id = 'r1'; turn_id = 'turn1'; usage = @{ input_tokens = 10; cached_input_tokens = 3; output_tokens = 2; reasoning_output_tokens = 0; total_tokens = 12 } } },
        @{ type = 'token_usage_record'; timestamp = '2026-12-24T00:00:02Z'; payload = @{ response_id = 'r2'; turn_id = 'turn1'; usage = @{ input_tokens = 20; cached_input_tokens = 5; output_tokens = 4; reasoning_output_tokens = 1; total_tokens = 24 } } },
        @{ type = 'event_msg'; payload = @{ type = 'token_count'; info = @{ total_token_usage = @{ input_tokens = 999999 } } } },
        @{ type = 'event_msg'; payload = @{ type = 'task_complete'; turn_id = 'turn1'; duration_ms = 123; last_agent_message = 'PRIVATE_FIXTURE_TEXT' } })
    $records | ForEach-Object { $_ | ConvertTo-Json -Depth 8 -Compress } | Set-Content -LiteralPath $metricsPath -Encoding UTF8
    $metrics = Invoke-Script 'Measure-ArcaneAIUsage.ps1' @('-SessionPath', $metricsPath, '-TaskId', 'S025-fixture')
    $values = $metrics.StdOut | ConvertFrom-Json
    Assert-Check 'Métricas deduplicam respostas e ignoram acumuladores' ($metrics.ExitCode -eq 0 -and $values.UniqueResponses -eq 2 -and $values.Tokens.input_tokens -eq 30)
    Assert-Check 'Métricas conservam tokens ausentes e duração registrada' ($null -eq $values.Tokens.cache_write_input_tokens -and $values.Turns[0].DurationMs -eq 123)
    Assert-Check 'Métricas omitem conteúdo privado e aprovação presumida' ($metrics.StdOut -notmatch 'PRIVATE_FIXTURE_TEXT' -and $null -eq $values.TaskOutcome)
    Add-Content -LiteralPath $metricsPath -Encoding UTF8 -Value '{invalid json'
    $invalid = Invoke-Script 'Measure-ArcaneAIUsage.ps1' @('-SessionPath', $metricsPath, '-TaskId', 'S025-fixture')
    Assert-Check 'JSONL inválido sinaliza incompletude' ($invalid.ExitCode -eq 1)
    Assert-Check 'Fontes e descritor preservados' ($before -eq (Get-ArcaneFingerprint $project))
    Write-ArcaneJson (Join-Path $directory 'Validation.json') ([pscustomobject]@{
        DateUtc = [DateTime]::UtcNow.ToString('o'); Checks = $results.ToArray(); ExitCode = 0
        Scope = 'Infraestrutura leve. Builds e testes Unreal somente simulados ou analisados de logs históricos.'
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
