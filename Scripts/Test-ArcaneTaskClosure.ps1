[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$TaskFile,
    [string]$ProjectRoot,
    [string]$PythonExecutable,
    [switch]$SkipGitChecks
)
$ErrorActionPreference = 'Stop'
if (!$ProjectRoot) { $ProjectRoot = Split-Path $PSScriptRoot -Parent }
$scriptPath = Join-Path $PSScriptRoot 'validate_task_closure.py'
$python = $null
$candidates = @('python', 'py', 'python3')
if ($PythonExecutable) { $candidates = @($PythonExecutable) }
foreach ($candidate in $candidates) {
    $cmd = Get-Command $candidate -ErrorAction SilentlyContinue
    if (!$cmd -or $cmd.Source -match '[\\/]Microsoft[\\/]WindowsApps[\\/]') { continue }
    $python = $cmd.Source
    break
}
if (!$python) {
    [pscustomobject]@{
        Verdict = 'INCONSISTENT'; ExitCode = 2
        Error = 'Python 3 não encontrado. Informe -PythonExecutable com o caminho de um interpretador válido.'
    } | ConvertTo-Json -Depth 4
    exit 2
}
$argsList = @()
if ([IO.Path]::GetFileNameWithoutExtension($python).ToLowerInvariant() -eq 'py') {
    $argsList += '-3'
}
$argsList += @($scriptPath, '--task', $TaskFile, '--project-root', $ProjectRoot)
if ($SkipGitChecks) { $argsList += '--skip-git' }
$env:PYTHONIOENCODING = 'utf-8'
& $python @argsList
exit $LASTEXITCODE
