[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Path,
    [ValidateSet('All', 'Fatal', 'Assertion', 'Ensure', 'ProjectError', 'EngineError', 'Warning', 'UnknownError', 'TestResult', 'BuildResult', 'Project', 'Engine', 'Unknown')][string]$Category = 'All',
    [ValidateRange(0, 10)][int]$Context = 1,
    [ValidateRange(1, 10000)][int]$MaxEntries = 40
)
. "$PSScriptRoot/Arcane.Common.ps1"
try {
    $lines = @(Get-Content -LiteralPath $Path -Encoding UTF8)
    $counts = [ordered]@{
        Fatal = 0; Assertion = 0; Ensure = 0; ProjectError = 0
        EngineError = 0; Warning = 0; UnknownError = 0; TestResult = 0; BuildResult = 0
    }
    $found = New-Object 'Collections.Generic.List[object]'
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $kind = ConvertTo-ArcaneLogCategory $lines[$i]
        if ($kind -eq 'Info') { continue }
        $counts[$kind]++
        $match = $false
        if ($Category -eq 'All') { $match = $true }
        elseif ($Category -eq $kind) { $match = $true }
        elseif ($Category -eq 'Project' -and $kind -in 'Fatal', 'Assertion', 'ProjectError', 'TestResult') { $match = $true }
        elseif ($Category -eq 'Engine' -and $kind -in 'Ensure', 'EngineError') { $match = $true }
        elseif ($Category -eq 'Unknown' -and $kind -eq 'UnknownError') { $match = $true }
        if ($match) {
            $found.Add([pscustomobject]@{ Line = ($i + 1); Category = $kind; Text = $lines[$i] })
        }
    }
    Write-Output "Resumo: Fatal=$($counts.Fatal) Assertion=$($counts.Assertion) Ensure=$($counts.Ensure) ProjectError=$($counts.ProjectError) EngineError=$($counts.EngineError) Warning=$($counts.Warning) UnknownError=$($counts.UnknownError) TestResult=$($counts.TestResult) BuildResult=$($counts.BuildResult)"
    Write-Output "Entradas encontradas $($found.Count). Limite exibido $MaxEntries. Categorias são triagem heurística."
    foreach ($entry in ($found | Select-Object -First $MaxEntries)) {
        Write-Output ('Categoria ' + $entry.Category)
        $start = [Math]::Max(0, ($entry.Line - 1) - $Context)
        $end = [Math]::Min($lines.Count - 1, ($entry.Line - 1) + $Context)
        for ($i = $start; $i -le $end; $i++) {
            Write-Output ('{0} {1}' -f ($i + 1), $lines[$i])
        }
    }
    exit 0
} catch {
    [pscustomobject]@{ Error = $_.Exception.Message; ExitCode = 2 } | ConvertTo-Json -Depth 4
    exit 2
}
