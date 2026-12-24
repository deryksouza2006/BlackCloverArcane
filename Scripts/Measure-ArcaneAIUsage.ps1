[CmdletBinding()]
param(
    [Parameter(Mandatory)][string[]]$SessionPath,
    [Parameter(Mandatory)][ValidatePattern('^[A-Za-z0-9_.-]+$')][string]$TaskId,
    [string]$TurnId, [string]$OutputPath
)
. "$PSScriptRoot/Arcane.Common.ps1"
try {
    $responses = @{}
    $contexts = @{}
    $turns = @{}
    $versions = @{}
    $malformed = 0
    foreach ($path in $SessionPath) {
        $reader = [IO.File]::OpenText((Resolve-Path -LiteralPath $path).Path)
        try {
            while ($null -ne ($line = $reader.ReadLine())) {
                if (!$line.Trim()) { continue }
                try { $event = $line | ConvertFrom-Json } catch { $malformed++; continue }
                $payload = Get-ArcaneProperty $event 'payload'
                $type = Get-ArcaneProperty $event 'type'
                if ($type -eq 'session_meta') {
                    $version = Get-ArcaneProperty $payload 'cli_version'
                    if ($version) { $versions[$version] = $true }
                    continue
                }
                $turn = Get-ArcaneProperty $payload 'turn_id'
                if ($TurnId -and $turn -ne $TurnId) { continue }
                if ($type -eq 'turn_context' -and $turn) {
                    $contexts[$turn] = [pscustomobject]@{ Model = Get-ArcaneProperty $payload 'model'; Reasoning = Get-ArcaneProperty $payload 'effort' }
                }
                if ($type -eq 'token_usage_record') {
                    $id = Get-ArcaneProperty $payload 'response_id'
                    $usage = Get-ArcaneProperty $payload 'usage'
                    if ($id -and $usage) {
                        $timestamp = [DateTimeOffset]::Parse($event.timestamp)
                        if (!$responses.ContainsKey($id) -or $timestamp -ge $responses[$id].Timestamp) {
                            $responses[$id] = [pscustomobject]@{ Timestamp = $timestamp; Turn = $turn; Model = Get-ArcaneProperty $payload 'model'; Usage = $usage }
                        }
                    }
                }
                if ($type -eq 'event_msg' -and $turn) {
                    $eventType = Get-ArcaneProperty $payload 'type'
                    if ($eventType -in 'task_started', 'task_complete', 'turn_aborted', 'task_failed', 'error') {
                        if (!$turns.ContainsKey($turn)) { $turns[$turn] = @{} }
                        $turns[$turn][$eventType] = $payload
                    }
                }
            }
        } finally { $reader.Dispose() }
    }
    $fields = @('input_tokens', 'cached_input_tokens', 'cache_write_input_tokens', 'output_tokens', 'reasoning_output_tokens', 'total_tokens')
    $totals = [ordered]@{}
    foreach ($field in $fields) {
        $values = @($responses.Values | ForEach-Object { Get-ArcaneProperty $_.Usage $field })
        $known = @($values | Where-Object { $null -ne $_ })
        $sum = $null
        if ($responses.Count -gt 0 -and $known.Count -eq $responses.Count) { $sum = ($known | Measure-Object -Sum).Sum }
        $totals[$field] = $sum
    }
    $turnReports = @($turns.Keys | Sort-Object | ForEach-Object {
        $turn = $_
        $state = $turns[$turn]
        $duration = $null
        $result = 'Unknown'
        if ($state.ContainsKey('task_complete')) {
            $duration = Get-ArcaneProperty $state['task_complete'] 'duration_ms'
            $result = 'Completed'
        }
        if ($state.ContainsKey('turn_aborted')) { $result = 'Aborted' }
        if ($state.ContainsKey('task_failed') -or $state.ContainsKey('error')) { $result = 'Failed' }
        [pscustomobject]@{ TurnId = $turn; DurationMs = $duration; RecordedResult = $result }
    })
    $models = @(@($contexts.Values | ForEach-Object { $_.Model }) + @($responses.Values | ForEach-Object { $_.Model }) | Where-Object { $_ } | Sort-Object -Unique)
    $report = [pscustomobject]@{
        TaskId = $TaskId; Scope = 'Arquivos explicitamente selecionados, com filtro opcional de turno'
        ClientVersions = @($versions.Keys | Sort-Object); Models = $models
        Reasoning = @($contexts.Values | ForEach-Object { $_.Reasoning } | Where-Object { $_ } | Sort-Object -Unique)
        UniqueResponses = $responses.Count; Tokens = $totals; Turns = $turnReports
        RecordedAttempts = @($turns.Values | Where-Object { $_.ContainsKey('task_started') }).Count
        RecordedErrors = @($turnReports | Where-Object { $_.RecordedResult -in 'Failed', 'Aborted' }).Count
        TaskOutcome = $null; MalformedLines = $malformed
        Warnings = @($(if (!$responses.Count) { 'Sem registros incrementais. Tokens desconhecidos.' }))
        Accounting = 'Somente usage incremental por response_id. Sem soma de acumuladores. Resultado humano e custo monetário ausentes.'
    }
    if ($OutputPath) { Write-ArcaneJson $OutputPath $report }
    $report | ConvertTo-Json -Depth 8
    if ($malformed) { exit 1 }
    exit 0
} catch { Write-Error $_ -ErrorAction Continue; exit 2 }
