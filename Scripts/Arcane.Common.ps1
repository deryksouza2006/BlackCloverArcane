Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = New-Object Text.UTF8Encoding($false)

function Get-ArcaneProperty($Object, [string]$Name) {
    if ($null -ne $Object -and $null -ne $Object.PSObject.Properties[$Name]) {
        return $Object.$Name
    }
    return $null
}

function Get-ArcaneProject([string]$ProjectRoot, [string]$ProjectFile) {
    if (!$ProjectRoot) { $ProjectRoot = Split-Path $PSScriptRoot -Parent }
    $root = (Resolve-Path -LiteralPath $ProjectRoot).Path
    if (!$ProjectFile) {
        $projects = @(Get-ChildItem -LiteralPath $root -Filter '*.uproject' -File)
        if ($projects.Count -ne 1) { throw 'Informe -ProjectFile para selecionar um único .uproject.' }
        $ProjectFile = $projects[0].FullName
    }
    $file = (Resolve-Path -LiteralPath $ProjectFile).Path
    $descriptor = Get-Content -LiteralPath $file -Raw -Encoding UTF8 | ConvertFrom-Json
    $modules = @($descriptor.Modules | Where-Object { $_.Type -eq 'Runtime' })
    if (!$modules.Count) { throw 'Descritor sem módulo de runtime.' }
    [pscustomobject]@{
        Root = Split-Path $file -Parent
        File = $file
        Name = [IO.Path]::GetFileNameWithoutExtension($file)
        Module = $modules[0].Name
        EngineAssociation = $descriptor.EngineAssociation
    }
}

function Get-ArcaneEngine($Project, [string]$EngineRoot) {
    if (!$EngineRoot) { $EngineRoot = $env:ARCANE_ENGINE_ROOT }
    $local = Join-Path $Project.Root 'Scripts/Arcane.local.json'
    if (!$EngineRoot -and (Test-Path -LiteralPath $local)) {
        $EngineRoot = Get-ArcaneProperty (Get-Content -LiteralPath $local -Raw | ConvertFrom-Json) 'EngineRoot'
    }
    if (!$EngineRoot) {
        $key = 'HKLM:\SOFTWARE\EpicGames\Unreal Engine\' + $Project.EngineAssociation
        if (Test-Path -LiteralPath $key) { $EngineRoot = (Get-ItemProperty -LiteralPath $key).InstalledDirectory }
    }
    if (!$EngineRoot) { throw 'Informe -EngineRoot, ARCANE_ENGINE_ROOT ou Scripts/Arcane.local.json.' }
    $root = (Resolve-Path -LiteralPath $EngineRoot).Path
    $versionFile = Join-Path $root 'Engine/Build/Build.version'
    $version = Get-Content -LiteralPath $versionFile -Raw | ConvertFrom-Json
    if ($version.MajorVersion -ne 5 -or $version.MinorVersion -ne 9 -or $version.PatchVersion -ne 0) {
        throw 'Esta configuração do projeto exige Unreal Engine 5.9.0.'
    }
    return $root
}

function ConvertTo-ArcaneArgument([string]$Value) {
    if ($Value -notmatch '[\s"]' -and $Value.Length) { return $Value }
    $escaped = [regex]::Replace($Value, '(\\*)"', '$1$1\"')
    $escaped = [regex]::Replace($escaped, '(\\+)$', '$1$1')
    return '"' + $escaped + '"'
}

function Invoke-ArcaneNative([string]$File, [string[]]$Arguments, [string]$WorkingDirectory, [int]$TimeoutSeconds = 120) {
    $info = New-Object Diagnostics.ProcessStartInfo
    $info.FileName = $File
    $info.Arguments = ($Arguments | ForEach-Object { ConvertTo-ArcaneArgument $_ }) -join ' '
    $info.WorkingDirectory = $WorkingDirectory
    $info.UseShellExecute = $false
    $info.CreateNoWindow = $true
    $info.RedirectStandardOutput = $true
    $info.RedirectStandardError = $true
    $info.EnvironmentVariables['GIT_OPTIONAL_LOCKS'] = '0'
    $info.StandardOutputEncoding = [Text.Encoding]::UTF8
    $info.StandardErrorEncoding = [Text.Encoding]::UTF8
    $process = New-Object Diagnostics.Process
    $process.StartInfo = $info
    try {
        if (!$process.Start()) { throw "Falha ao iniciar $File" }
        $stdout = $process.StandardOutput.ReadToEndAsync()
        $stderr = $process.StandardError.ReadToEndAsync()
        if (!$process.WaitForExit($TimeoutSeconds * 1000)) {
            $process.Kill()
            throw "Tempo limite excedido em $File. Confira processos filhos antes de tentar novamente."
        }
        $process.WaitForExit()
        [pscustomobject]@{ ExitCode = $process.ExitCode; StdOut = $stdout.Result; StdErr = $stderr.Result }
    } finally { $process.Dispose() }
}

function Invoke-ArcaneGit([string]$Root, [string[]]$Arguments) {
    $result = Invoke-ArcaneNative 'git' (@('-c', 'core.quotepath=false', '-C', $Root) + $Arguments) $Root
    if ($result.ExitCode -ne 0) { throw "Git falhou ($($result.ExitCode)). $($result.StdErr.Trim())" }
    return $result.StdOut.TrimEnd("`r", "`n")
}

function Get-ArcaneFingerprint($Project) {
    $files = @(Get-ChildItem (Join-Path $Project.Root 'Source') -Recurse -File |
        Where-Object { $_.Extension -in '.h', '.cpp', '.cs', '.inl' }) + @(Get-Item -LiteralPath $Project.File)
    $entries = @($files | Sort-Object FullName | ForEach-Object {
        [pscustomobject]@{
            Path = $_.FullName.Substring($Project.Root.Length + 1).Replace('\', '/')
            Sha256 = (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
        }
    })
    $bytes = [Text.Encoding]::UTF8.GetBytes(($entries | ConvertTo-Json -Compress))
    $hash = [Security.Cryptography.SHA256]::Create()
    try { return ([BitConverter]::ToString($hash.ComputeHash($bytes))).Replace('-', '').ToLowerInvariant() }
    finally { $hash.Dispose() }
}

function Write-ArcaneJson([string]$Path, $Value) {
    $full = [IO.Path]::GetFullPath($Path)
    [IO.Directory]::CreateDirectory((Split-Path $full -Parent)) | Out-Null
    $temp = $full + '.' + [guid]::NewGuid().ToString('N') + '.tmp'
    try {
        $Value | ConvertTo-Json -Depth 12 | Set-Content -LiteralPath $temp -Encoding UTF8
        Move-Item -LiteralPath $temp -Destination $full -Force
    } finally { if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp } }
}

function Enter-ArcaneHeavyOperation($Project) {
    $busy = @(Get-CimInstance Win32_Process | Where-Object {
        $_.Name -match '^(UnrealEditor(?:-Cmd)?|UnrealBuildTool|ShaderCompileWorker|LiveCodingConsole|cl|link|MSBuild)\.exe$' -or
        ($_.Name -eq 'dotnet.exe' -and $_.CommandLine -match 'UnrealBuildTool|MSBuild')
    })
    if ($busy.Count) { throw ('Feche ou aguarde as operações existentes. Processos ' + (($busy.Name | Sort-Object -Unique) -join ', ')) }
    $directory = Join-Path $Project.Root 'Saved/Automation'
    [IO.Directory]::CreateDirectory($directory) | Out-Null
    return [IO.File]::Open((Join-Path $directory 'heavy-operation.lock'), 'OpenOrCreate', 'ReadWrite', 'None')
}

function Get-ArcaneTestLog([string]$Path, [string]$Filter, [int]$MinimumTests) {
    $text = Get-Content -LiteralPath $Path -Raw -Encoding UTF8
    $pattern = 'Test Completed\. Result=\{([^}]+)\} Name=\{[^}]*\} Path=\{([^}]+)\}'
    $tests = @([regex]::Matches($text, $pattern) | ForEach-Object {
        if ($_.Groups[2].Value -eq $Filter -or $_.Groups[2].Value.StartsWith($Filter + '.')) {
            [pscustomobject]@{ Name = $_.Groups[2].Value; Result = $_.Groups[1].Value }
        }
    })
    $unique = @($tests | ForEach-Object { $_.Name } | Sort-Object -Unique)
    $exitMatches = [regex]::Matches($text, 'RequestExitWithStatus\(\d+,\s*(\d+),')
    $exitCode = $null
    if ($exitMatches.Count) { $exitCode = [int]$exitMatches[$exitMatches.Count - 1].Groups[1].Value }
    $queueMatches = [regex]::Matches($text, 'Automation Test Queue Empty (\d+) tests performed')
    $queueCount = $null
    if ($queueMatches.Count) { $queueCount = [int]$queueMatches[$queueMatches.Count - 1].Groups[1].Value }
    $fatal = $text -match 'Fatal error:|Unhandled Exception:|LogArcane\w*:\s*(?:Error|Fatal):'
    $passed = $unique.Count -ge $MinimumTests -and $queueCount -eq $unique.Count -and
        $exitCode -eq 0 -and @($tests | Where-Object Result -ne 'Success').Count -eq 0 -and !$fatal
    [pscustomobject]@{
        Passed = $passed; Tests = $tests; UniqueTests = $unique.Count; QueueCount = $queueCount
        EngineExitCode = $exitCode; BlockingError = $fatal
        OtherErrorLines = @($text -split "`n" | Where-Object { $_ -match ': Error:' }).Count
    }
}
