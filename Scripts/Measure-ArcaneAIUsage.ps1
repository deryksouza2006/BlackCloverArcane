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
    $invalidUsage = 0
    $warnings = New-Object 'Collections.Generic.List[string]'
    foreach ($path in $SessionPath) {
        $resolved = (Resolve-Path -LiteralPath $path).Path
        $reader = [IO.File]::OpenText($resolved)
        try {
            while ($null -ne ($line = $reader.ReadLine())) {
                if (!$line.Trim()) { continue }
                $event = $null
                try { $event = $line | ConvertFrom-Json } catch { $malformed++; continue }
                if ($null -eq $event) { $malformed++; continue }
                $payload = Get-ArcaneProperty $event 'payload'
                $type = Get-ArcaneProperty $event 'type'
                if ($null -eq $payload -or $null -eq $type) { $malformed++; continue }
                if ($type -eq 'session_meta') {
                    $version = Get-ArcaneProperty $payload 'cli_version'
                    if ($version) { $versions[[string]$version] = $true }
                    continue
                }
                $turn = Get-ArcaneProperty $payload 'turn_id'
                if ($TurnId -and [string]$turn -ne $TurnId) { continue }
                if ($type -eq 'turn_context' -and $turn) {
                    $contexts[[string]$turn] = [pscustomobject]@{
                        Model = Get-ArcaneProperty $payload 'model'
                        Reasoning = Get-ArcaneProperty $payload 'effort'
                    }
                }
                if ($type -eq 'token_usage_record') {
                    $id = Get-ArcaneProperty $payload 'response_id'
                    $usage = Get-ArcaneProperty $payload 'usage'
                    $rawTs = Get-ArcaneProperty $event 'timestamp'
                    if (!$id -or $null -eq $usage -or !($usage -is [pscustomobject])) {
                        $invalidUsage++
                        continue
                    }
                    $timestamp = [DateTimeOffset]::MinValue
                    $hasTs = $false
                    if ($null -ne $rawTs -and [string]$rawTs -ne '') {
                        $hasTs = [DateTimeOffset]::TryParse([string]$rawTs, [ref]$timestamp)
                    }
                    if (!$hasTs) {
                        $invalidUsage++
                        if (!$responses.ContainsKey([string]$id)) {
                            $responses[[string]$id] = [pscustomobject]@{
                                Timestamp = [DateTimeOffset]::MinValue; HasTimestamp = $false
                                Turn = $turn; Model = Get-ArcaneProperty $payload 'model'; Usage = $usage
                            }
                        }
                        continue
                    }
                    if (!$responses.ContainsKey([string]$id) -or !$responses[[string]$id].HasTimestamp -or $timestamp -ge $responses[[string]$id].Timestamp) {
                        $responses[[string]$id] = [pscustomobject]@{
                            Timestamp = $timestamp; HasTimestamp = $true
                            Turn = $turn; Model = Get-ArcaneProperty $payload 'model'; Usage = $usage
                        }
                    }
                }
                if ($type -eq 'event_msg' -and $turn) {
                    $eventType = Get-ArcaneProperty $payload 'type'
                    if ($eventType -in 'task_started', 'task_complete', 'turn_aborted', 'task_failed', 'error') {
                        $turnKey = [string]$turn
                        if (!$turns.ContainsKey($turnKey)) { $turns[$turnKey] = @{} }
                        $turns[$turnKey][[string]$eventType] = $payload
                    }
                }
            }
        } finally { $reader.Dispose() }
    }
    $fields = @('input_tokens', 'cached_input_tokens', 'cache_write_input_tokens', 'output_tokens', 'reasoning_output_tokens', 'total_tokens')
    $totals = [ordered]@{}
    foreach ($field in $fields) {
        $values = @($responses.Values | ForEach-Object { Get-ArcaneProperty $_.Usage $field })
        $known = @($values | Where-Object { $null -ne $_ -and ($_ -is [int] -or $_ -is [long] -or $_ -is [double] -or $_ -is [decimal]) })
        $sum = $null
        if ($responses.Count -gt 0 -and $known.Count -eq $responses.Count) {
            $sum = ($known | Measure-Object -Sum).Sum
        }
        $totals[$field] = $sum
    }
    $turnReports = @($turns.Keys | Sort-Object | ForEach-Object {
        $turnKey = $_
        $state = $turns[$turnKey]
        $duration = $null
        $result = 'Unknown'
        if ($state.ContainsKey('task_complete')) {
            $duration = Get-ArcaneProperty $state['task_complete'] 'duration_ms'
            $result = 'Completed'
        }
        if ($state.ContainsKey('turn_aborted')) { $result = 'Aborted' }
        if ($state.ContainsKey('task_failed') -or $state.ContainsKey('error')) { $result = 'Failed' }
        [pscustomobject]@{ TurnId = $turnKey; DurationMs = $duration; RecordedResult = $result }
    })
    $models = @(@($contexts.Values | ForEach-Object { $_.Model }) + @($responses.Values | ForEach-Object { $_.Model }) | Where-Object { $_ } | Sort-Object -Unique)
    if (!$responses.Count) {
        $warnings.Add('Sem registros incrementais (token_usage_record). Tokens desconhecidos — cliente pode usar outro schema.')
    }
    if ($invalidUsage -gt 0) {
        $warnings.Add("Registros de usage com propriedades ou timestamps ausentes/inválidos: $invalidUsage.")
    }
    if ($malformed -gt 0) {
        $warnings.Add("Linhas JSON inválidas ou sem payload/type: $malformed.")
    }
    $report = [pscustomobject]@{
        TaskId = $TaskId
        Scope = 'Arquivos explicitamente selecionados, com filtro opcional de turno'
        ClientVersions = @($versions.Keys | Sort-Object)
        Models = $models
        Reasoning = @($contexts.Values | ForEach-Object { $_.Reasoning } | Where-Object { $_ } | Sort-Object -Unique)
        UniqueResponses = $responses.Count
        Tokens = $totals
        Turns = $turnReports
        RecordedAttempts = @($turns.Values | Where-Object { $_.ContainsKey('task_started') }).Count
        RecordedErrors = @($turnReports | Where-Object { $_.RecordedResult -in 'Failed', 'Aborted' }).Count
        ReworkEvents = $null
        TaskOutcome = $null
        ManualMetadataRequired = @('TaskOutcome', 'ReworkEvents')
        MalformedLines = $malformed
        InvalidUsageRecords = $invalidUsage
        Warnings = @($warnings)
        Accounting = 'Somente usage incremental por response_id. Sem soma de acumuladores. Resultado humano e custo monetário ausentes.'
    }
    if ($OutputPath) { Write-ArcaneJson $OutputPath $report }
    $report | ConvertTo-Json -Depth 8
    if ($malformed -gt 0 -or $invalidUsage -gt 0) { exit 1 }
    exit 0
} catch {
    [pscustomobject]@{ Error = $_.Exception.Message; ExitCode = 2 } | ConvertTo-Json -Depth 4
    exit 2
}
