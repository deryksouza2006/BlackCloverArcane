[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$TaskFile,
    [string]$ProjectRoot,
    [switch]$SkipGitChecks
)
$ErrorActionPreference = 'Stop'
if (!$ProjectRoot) { $ProjectRoot = Split-Path $PSScriptRoot -Parent }
$scriptPath = Join-Path $PSScriptRoot 'validate_task_closure.py'
$python = $null
foreach ($candidate in @('python', 'py', 'python3')) {
    $cmd = Get-Command $candidate -ErrorAction SilentlyContinue
    if ($cmd) { $python = $cmd.Source; break }
}
if (!$python) {
    [pscustomobject]@{
        Verdict = 'INCONSISTENT'; ExitCode = 2
        Error = 'Python 3 não encontrado no PATH para executar validate_task_closure.py.'
    } | ConvertTo-Json -Depth 4
    exit 2
}
$argsList = @()
if ([IO.Path]::GetFileNameWithoutExtension($python).ToLowerInvariant() -eq 'py') {
    $argsList += '-3'
}
$argsList += @($scriptPath, '--task', $TaskFile, '--project-root', $ProjectRoot)
if ($SkipGitChecks) { $argsList += '--skip-git' }
& $python @argsList
exit $LASTEXITCODE
