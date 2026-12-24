[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Path,
    [ValidateSet('All', 'Project', 'Engine', 'Unknown')][string]$Category = 'All',
    [ValidateRange(0, 10)][int]$Context = 1,
    [ValidateRange(1, 10000)][int]$MaxEntries = 40
)
$ErrorActionPreference = 'Stop'
try {
    $lines = @(Get-Content -LiteralPath $Path -Encoding UTF8)
    $found = New-Object 'Collections.Generic.List[object]'
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -notmatch ': (?:Error|Warning|Fatal):|Unhandled Exception|Test Completed\.|Result: Succeeded') { continue }
        $kind = 'Unknown'
        if ($lines[$i] -match 'LogArcane|ProjectArcane\.|Source[/\\]MeuProjeto') { $kind = 'Project' }
        elseif ($lines[$i] -match 'LogAutomationTest: Error: Condition failed|LogAIAssistant:|NVAPI') { $kind = 'Engine' }
        if ($Category -ne 'All' -and $Category -ne $kind) { continue }
        $found.Add([pscustomobject]@{ Index = $i; Category = $kind })
    }
    Write-Output "Entradas encontradas $($found.Count). Limite exibido $MaxEntries. Categorias são triagem e exigem diagnóstico."
    foreach ($entry in ($found | Select-Object -First $MaxEntries)) {
        Write-Output ('Categoria ' + $entry.Category)
        $start = [Math]::Max(0, $entry.Index - $Context)
        $end = [Math]::Min($lines.Count - 1, $entry.Index + $Context)
        for ($i = $start; $i -le $end; $i++) { Write-Output ('{0} {1}' -f ($i + 1), $lines[$i]) }
    }
    exit 0
} catch { Write-Error $_ -ErrorAction Continue; exit 2 }
