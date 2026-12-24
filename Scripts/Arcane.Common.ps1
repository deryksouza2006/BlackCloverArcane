Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = New-Object Text.UTF8Encoding($false)

function Get-ArcaneProperty($Object, [string]$Name) {
    if ($null -ne $Object -and $null -ne $Object.PSObject -and $null -ne $Object.PSObject.Properties[$Name]) {
        return $Object.$Name
    }
    return $null
}

function Test-ArcaneIsWindows {
    if ($env:OS -eq 'Windows_NT') { return $true }
    if ($null -ne (Get-Variable -Name IsWindows -ErrorAction SilentlyContinue)) { return [bool]$IsWindows }
    return $false
}

function Get-ArcaneRelativePath([string]$Root, [string]$FullPath) {
    $cleanRoot = $Root.TrimEnd('\', '/')
    $cleanFull = [IO.Path]::GetFullPath($FullPath)
    if ($cleanFull.Equals($cleanRoot, [StringComparison]::OrdinalIgnoreCase)) { return '' }
    $prefix = $cleanRoot + [IO.Path]::DirectorySeparatorChar
    if ($cleanFull.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase)) {
        return $cleanFull.Substring($prefix.Length).Replace('\', '/')
    }
    return $cleanFull.Replace('\', '/')
}

function Get-ArcaneNormalizedHash([string]$Path, [bool]$NormalizeLineEndings = $false) {
    if (!$NormalizeLineEndings) {
        return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
    }
    $bytes = [IO.File]::ReadAllBytes($Path)
    $text = [Text.Encoding]::UTF8.GetString($bytes).Replace("`r`n", "`n").Replace("`r", "`n")
    $normalized = [Text.Encoding]::UTF8.GetBytes($text)
    $hash = [Security.Cryptography.SHA256]::Create()
    try {
        return ([BitConverter]::ToString($hash.ComputeHash($normalized))).Replace('-', '').ToLowerInvariant()
    } finally { $hash.Dispose() }
}

function Get-ArcaneProject([string]$ProjectRoot, [string]$ProjectFile) {
    if (!$ProjectRoot) { $ProjectRoot = Split-Path $PSScriptRoot -Parent }
    $root = (Resolve-Path -LiteralPath $ProjectRoot).Path.TrimEnd('\', '/')
    if (!$ProjectFile) {
        $projects = @(Get-ChildItem -LiteralPath $root -Filter '*.uproject' -File)
        if ($projects.Count -ne 1) { throw 'Informe -ProjectFile para selecionar um único .uproject.' }
        $ProjectFile = $projects[0].FullName
    }
    $file = (Resolve-Path -LiteralPath $ProjectFile).Path
    $descriptor = Get-Content -LiteralPath $file -Raw -Encoding UTF8 | ConvertFrom-Json
    $modules = @($descriptor.Modules | Where-Object { $_.Type -eq 'Runtime' })
    if (!$modules.Count) { throw 'Descritor sem módulo de runtime.' }
    $projectRootResolved = (Split-Path $file -Parent).TrimEnd('\', '/')
    [pscustomobject]@{
        Root = $projectRootResolved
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
        $localCfg = Get-Content -LiteralPath $local -Raw -Encoding UTF8 | ConvertFrom-Json
        $EngineRoot = Get-ArcaneProperty $localCfg 'EngineRoot'
    }
    if (!$EngineRoot -and (Test-ArcaneIsWindows)) {
        $key = 'HKLM:\SOFTWARE\EpicGames\Unreal Engine\' + $Project.EngineAssociation
        if (Test-Path -LiteralPath $key) { $EngineRoot = (Get-ItemProperty -LiteralPath $key).InstalledDirectory }
    }
    if (!$EngineRoot) { throw 'Informe -EngineRoot, ARCANE_ENGINE_ROOT ou Scripts/Arcane.local.json.' }
    $root = (Resolve-Path -LiteralPath $EngineRoot).Path.TrimEnd('\', '/')
    $versionFile = Join-Path $root 'Engine/Build/Build.version'
    $version = Get-Content -LiteralPath $versionFile -Raw -Encoding UTF8 | ConvertFrom-Json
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

function Stop-ArcaneOwnedProcessTree($Process) {
    if ($null -eq $Process) { return }
    try {
        if ($Process.HasExited) { return }
    } catch { return }
    $procId = $Process.Id
    if (Test-ArcaneIsWindows) {
        $killer = New-Object Diagnostics.ProcessStartInfo
        $killer.FileName = 'taskkill.exe'
        $killer.Arguments = "/PID $procId /T /F"
        $killer.UseShellExecute = $false
        $killer.CreateNoWindow = $true
        $killer.RedirectStandardOutput = $true
        $killer.RedirectStandardError = $true
        $k = New-Object Diagnostics.Process
        $k.StartInfo = $killer
        try {
            if ($k.Start()) {
                $k.WaitForExit(10000) | Out-Null
            }
        } catch {
        } finally { $k.Dispose() }
    }
    try {
        if (!$Process.HasExited) { $Process.Kill() }
    } catch { }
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
        $timedOut = !$process.WaitForExit($TimeoutSeconds * 1000)
        if ($timedOut) {
            Stop-ArcaneOwnedProcessTree $process
            if (!$process.WaitForExit(10000)) { throw "Não foi possível encerrar o processo iniciado: $File (PID $($process.Id))." }
        }
        $process.WaitForExit()
        $exitCode = $process.ExitCode
        $errorText = $stderr.Result
        if ($timedOut) {
            $exitCode = 124
            $errorText += "`nTempo limite excedido em $File (PID $($process.Id)). Árvore iniciada pelo script encerrada."
        }
        [pscustomobject]@{ ExitCode = $exitCode; StdOut = $stdout.Result; StdErr = $errorText; TimedOut = $timedOut }
    } finally { $process.Dispose() }
}

function Invoke-ArcaneGit([string]$Root, [string[]]$Arguments) {
    $result = Invoke-ArcaneNative 'git' (@('-c', 'core.quotepath=false', '-C', $Root) + $Arguments) $Root
    if ($result.ExitCode -ne 0) { throw "Git falhou ($($result.ExitCode)). $($result.StdErr.Trim())" }
    return $result.StdOut.TrimEnd("`r", "`n")
}

function Get-ArcaneFingerprint($Project) {
    $sourceDir = Join-Path $Project.Root 'Source'
    $sourceFiles = @()
    if (Test-Path -LiteralPath $sourceDir) {
        $sourceFiles = @(Get-ChildItem -LiteralPath $sourceDir -Recurse -File |
            Where-Object { $_.Extension.ToLowerInvariant() -in '.h', '.cpp', '.cs', '.inl' })
    }
    $configDir = Join-Path $Project.Root 'Config'
    $configFiles = @()
    if (Test-Path -LiteralPath $configDir) {
        $configFiles = @(Get-ChildItem -LiteralPath $configDir -Recurse -File |
            Where-Object { $_.Extension.ToLowerInvariant() -eq '.ini' })
    }
    $allFiles = @($sourceFiles) + @($configFiles) + @(Get-Item -LiteralPath $Project.File)
    $entries = New-Object 'Collections.Generic.SortedDictionary[string,string]' ([StringComparer]::Ordinal)
    foreach ($file in $allFiles) {
        $entries.Add((Get-ArcaneRelativePath $Project.Root $file.FullName), (Get-ArcaneNormalizedHash $file.FullName $true))
    }
    # Formato compartilhado com Python: UTF-8 de caminho + NUL + SHA256 + LF, ordem ordinal.
    $canonical = New-Object Text.StringBuilder
    foreach ($entry in $entries.GetEnumerator()) {
        $canonical.Append($entry.Key).Append([char]0).Append($entry.Value).Append("`n") | Out-Null
    }
    $bytes = [Text.Encoding]::UTF8.GetBytes($canonical.ToString())
    $hash = [Security.Cryptography.SHA256]::Create()
    try { return ([BitConverter]::ToString($hash.ComputeHash($bytes))).Replace('-', '').ToLowerInvariant() }
    finally { $hash.Dispose() }
}

function Get-ArcaneBinaryRelativePath($Project, [string]$Configuration = 'Development') {
    if ($Configuration -eq 'DebugGame') {
        return 'Binaries/Win64/UnrealEditor-' + $Project.Module + '-Win64-DebugGame.dll'
    }
    return 'Binaries/Win64/UnrealEditor-' + $Project.Module + '.dll'
}

function Get-ArcaneBuildReceiptPath($Project, [string]$Configuration = 'Development') {
    return Join-Path $Project.Root ("Saved/Automation/BuildReceipt-$Configuration.json")
}

function Get-ArcaneLiveCodingPatches($Project) {
    $binariesDir = Join-Path $Project.Root 'Binaries/Win64'
    if (!(Test-Path -LiteralPath $binariesDir)) { return @() }
    return @(Get-ChildItem -LiteralPath $binariesDir -File |
        Where-Object { $_.Name -match '_patch_\d+\.(dll|pdb)$' } |
        Sort-Object Name |
        ForEach-Object { Get-ArcaneRelativePath $Project.Root $_.FullName })
}

function Write-ArcaneJson([string]$Path, $Value) {
    $full = [IO.Path]::GetFullPath($Path)
    [IO.Directory]::CreateDirectory((Split-Path $full -Parent)) | Out-Null
    $temp = $full + '.' + [guid]::NewGuid().ToString('N') + '.tmp'
    $utf8NoBom = New-Object Text.UTF8Encoding($false)
    try {
        $json = $Value | ConvertTo-Json -Depth 12
        [IO.File]::WriteAllText($temp, $json, $utf8NoBom)
        Move-Item -LiteralPath $temp -Destination $full -Force
    } finally {
        if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Force }
    }
}

function Test-ArcaneBuildReceipt($Project, [string]$Configuration, [string]$Fingerprint) {
    $receiptPath = Get-ArcaneBuildReceiptPath $Project $Configuration
    $fallbackPath = Join-Path $Project.Root 'Saved/Automation/BuildReceipt.json'
    $selectedPath = $null
    if (Test-Path -LiteralPath $receiptPath) {
        $selectedPath = $receiptPath
    } elseif (Test-Path -LiteralPath $fallbackPath) {
        $selectedPath = $fallbackPath
    }
    if (!$selectedPath) {
        return [pscustomobject]@{
            Status = 'MissingReceipt'; IsCurrent = $false; ReceiptPath = $receiptPath
            Configuration = $Configuration; Message = "Sem recibo verificável para $Configuration."
        }
    }
    $receipt = $null
    try {
        $receipt = Get-Content -LiteralPath $selectedPath -Raw -Encoding UTF8 | ConvertFrom-Json
    } catch {
        return [pscustomobject]@{
            Status = 'InvalidReceipt'; IsCurrent = $false; ReceiptPath = $selectedPath
            Configuration = $Configuration; Message = "Recibo JSON inválido ou corrompido: $selectedPath"
        }
    }
    $recConfig = Get-ArcaneProperty $receipt 'Configuration'
    $recFp = Get-ArcaneProperty $receipt 'SourceFingerprint'
    $recBinary = Get-ArcaneProperty $receipt 'Binary'
    $recHash = Get-ArcaneProperty $receipt 'BinarySha256'
    $recExit = Get-ArcaneProperty $receipt 'ExitCode'
    $recSucceeded = Get-ArcaneProperty $receipt 'Succeeded'
    $schema = Get-ArcaneProperty $receipt 'SchemaVersion'
    $validExit = ($recExit -is [int]) -or ($recExit -is [long] -and $recExit -ge [int]::MinValue -and $recExit -le [int]::MaxValue)
    $validSuccess = ($null -eq $recSucceeded -and $schema -ne 2) -or ($recSucceeded -is [bool])
    if ($recConfig -isnot [string] -or $recFp -isnot [string] -or !$validExit -or !$validSuccess) {
        return [pscustomobject]@{
            Status = 'InvalidReceipt'; IsCurrent = $false; ReceiptPath = $selectedPath
            Configuration = $Configuration; Message = 'Recibo incompleto ou campos com tipos inválidos.'
        }
    }
    if ([string]$recConfig -ne $Configuration) {
        return [pscustomobject]@{
            Status = 'ConfigurationMismatch'; IsCurrent = $false; ReceiptPath = $selectedPath
            Configuration = $Configuration
            Message = "Recibo pertence à configuração $recConfig, não $Configuration."
        }
    }
    if ($null -ne $recSucceeded -and ![bool]$recSucceeded) {
        return [pscustomobject]@{
            Status = 'BuildFailed'; IsCurrent = $false; ReceiptPath = $selectedPath
            Configuration = $Configuration; Message = "Último build $Configuration falhou (código $recExit)."
        }
    }
    if ([int]$recExit -ne 0 -or !$recBinary -or !$recHash) {
        return [pscustomobject]@{
            Status = 'BuildFailed'; IsCurrent = $false; ReceiptPath = $selectedPath
            Configuration = $Configuration; Message = "Recibo $Configuration sem build bem-sucedido verificável."
        }
    }
    $expectedRel = Get-ArcaneBinaryRelativePath $Project $Configuration
    if (([string]$recBinary).Replace('\', '/') -ne $expectedRel) {
        return [pscustomobject]@{
            Status = 'BinaryMismatch'; IsCurrent = $false; ReceiptPath = $selectedPath
            Configuration = $Configuration; Message = "Recibo aponta para binário inesperado: $recBinary"
        }
    }
    if ([string]$recFp -ne $Fingerprint) {
        return [pscustomobject]@{
            Status = 'SourceMismatch'; IsCurrent = $false; ReceiptPath = $selectedPath
            Configuration = $Configuration; Message = 'Fontes ou configurações mudaram desde o último build.'
        }
    }
    $binaryPath = Join-Path $Project.Root ([string]$recBinary)
    if (!(Test-Path -LiteralPath $binaryPath)) {
        return [pscustomobject]@{
            Status = 'MissingBinary'; IsCurrent = $false; ReceiptPath = $selectedPath
            Configuration = $Configuration; Message = "DLL esperada ausente: $recBinary"
        }
    }
    $actualHash = (Get-FileHash -LiteralPath $binaryPath -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($actualHash -ne ([string]$recHash).ToLowerInvariant()) {
        return [pscustomobject]@{
            Status = 'BinaryMismatch'; IsCurrent = $false; ReceiptPath = $selectedPath
            Configuration = $Configuration; Message = 'Hash da DLL diverge do recibo de build.'
        }
    }
    return [pscustomobject]@{
        Status = 'Valid'; IsCurrent = $true; ReceiptPath = $selectedPath
        Configuration = $Configuration; Message = "Fonte, configuração e binário $Configuration correspondem ao recibo."
    }
}

function Get-ArcanePreflightState($Project, [string]$Configuration = 'Development') {
    $branch = Invoke-ArcaneGit $Project.Root @('branch', '--show-current')
    $head = Invoke-ArcaneGit $Project.Root @('rev-parse', 'HEAD')
    $status = Invoke-ArcaneGit $Project.Root @('status', '--short', '--untracked-files=all')
    $lfs = 'Indisponível neste ambiente'
    try { $lfs = Invoke-ArcaneGit $Project.Root @('lfs', 'version') } catch { }
    $fingerprint = Get-ArcaneFingerprint $Project
    $receiptState = Test-ArcaneBuildReceipt $Project $Configuration $fingerprint
    $patches = @(Get-ArcaneLiveCodingPatches $Project)
    $warnings = New-Object 'Collections.Generic.List[string]'
    if ($patches.Count) {
        $warnings.Add("Possíveis patches residuais de Live Coding detectados (apenas diagnóstico, não removidos): $($patches -join ', ')")
    }
    [pscustomobject]@{
        Project = $Project.Name
        Configuration = $Configuration
        Branch = $branch
        Head = $head
        GitLfs = $lfs
        LocalChanges = $status
        SourceFingerprint = $fingerprint
        BinaryStatus = $receiptState.Status
        BinaryCurrent = $receiptState.IsCurrent
        BinaryState = $receiptState.Message
        ReceiptPath = $receiptState.ReceiptPath
        LiveCodingPatches = $patches
        Warnings = @($warnings)
    }
}

function Enter-ArcaneHeavyOperation($Project) {
    if (!(Test-ArcaneIsWindows)) {
        throw 'Operações pesadas do Unreal Engine só são suportadas no Windows.'
    }
    $busy = @(Get-CimInstance Win32_Process | Where-Object {
        $_.Name -match '^(UnrealEditor(?:-Cmd)?|UnrealBuildTool|ShaderCompileWorker|LiveCodingConsole|cl|link|MSBuild)\.exe$' -or
        ($_.Name -eq 'dotnet.exe' -and $_.CommandLine -match 'UnrealBuildTool|MSBuild')
    })
    if ($busy.Count) {
        throw ('Feche ou aguarde as operações existentes. Processos: ' + (($busy.Name | Sort-Object -Unique) -join ', '))
    }
    $directory = Join-Path $Project.Root 'Saved/Automation'
    [IO.Directory]::CreateDirectory($directory) | Out-Null
    return [IO.File]::Open((Join-Path $directory 'heavy-operation.lock'), 'OpenOrCreate', 'ReadWrite', 'None')
}

function ConvertTo-ArcaneLogCategory([string]$Line) {
    if ($Line -match 'Fatal error:|Unhandled Exception:|EXCEPTION_ACCESS_VIOLATION') { return 'Fatal' }
    if ($Line -match 'Assertion failed:|check\(|checkf\(') { return 'Assertion' }
    if ($Line -match 'Ensure condition failed:|NVAPI_OK') { return 'Ensure' }
    if ($Line -match 'LogArcane\w*:\s*(?:Error|Fatal):|Source[/\\]MeuProjeto[/\\]Arcane.*:\s*error\b') { return 'ProjectError' }
    if ($Line -match 'LogAIAssistant:\s*Error:|LogAutomationTest:\s*Error:\s*Condition failed') { return 'EngineError' }
    if ($Line -match ':\s*Warning:') { return 'Warning' }
    if ($Line -match ':\s*Error:') { return 'UnknownError' }
    if ($Line -match 'Test Completed\. Result=') { return 'TestResult' }
    if ($Line -match 'Result:\s*(?:Succeeded|Failed)') { return 'BuildResult' }
    return 'Info'
}

function Get-ArcaneTestLog([string]$Path, [string]$Filter, [int]$MinimumTests, [bool]$FailOnEnsure = $false, [bool]$FailOnEngineError = $false) {
    $text = Get-Content -LiteralPath $Path -Raw -Encoding UTF8
    $lines = @($text -split "`r?`n")
    $pattern = 'Test Completed\. Result=\{([^}]+)\} Name=\{[^}]*\} Path=\{([^}]+)\}'
    $allTests = @([regex]::Matches($text, $pattern) | ForEach-Object {
        [pscustomobject]@{ Name = $_.Groups[2].Value; Result = $_.Groups[1].Value }
    })
    $tests = @($allTests | Where-Object { $_.Name -eq $Filter -or $_.Name.StartsWith($Filter + '.') })
    $unique = @($tests | ForEach-Object { $_.Name } | Sort-Object -Unique)
    $totalUnique = @($allTests | ForEach-Object { $_.Name } | Sort-Object -Unique).Count
    $exitMatches = [regex]::Matches($text, 'RequestExitWithStatus\(\d+,\s*(\d+),')
    $exitCode = $null
    if ($exitMatches.Count) { $exitCode = [int]$exitMatches[$exitMatches.Count - 1].Groups[1].Value }
    $queueMatches = [regex]::Matches($text, 'Automation Test Queue Empty (\d+) tests performed')
    $queueCount = $null
    if ($queueMatches.Count) { $queueCount = [int]$queueMatches[$queueMatches.Count - 1].Groups[1].Value }

    $fatalLines = @($lines | Where-Object { (ConvertTo-ArcaneLogCategory $_) -eq 'Fatal' })
    $assertionLines = @($lines | Where-Object { (ConvertTo-ArcaneLogCategory $_) -eq 'Assertion' })
    $ensureLines = @($lines | Where-Object { (ConvertTo-ArcaneLogCategory $_) -eq 'Ensure' })
    $projectErrorLines = @($lines | Where-Object { (ConvertTo-ArcaneLogCategory $_) -eq 'ProjectError' })
    $engineErrorLines = @($lines | Where-Object { (ConvertTo-ArcaneLogCategory $_) -eq 'EngineError' })
    $warningLines = @($lines | Where-Object { (ConvertTo-ArcaneLogCategory $_) -eq 'Warning' })
    $unknownErrorLines = @($lines | Where-Object { (ConvertTo-ArcaneLogCategory $_) -eq 'UnknownError' })

    $failedTests = @($tests | Where-Object { $_.Result -ne 'Success' })
    $queueValid = ($null -ne $queueCount) -and ($queueCount -eq $totalUnique) -and ($queueCount -ge $unique.Count)
    $blocking = ($fatalLines.Count -gt 0) -or ($assertionLines.Count -gt 0) -or ($projectErrorLines.Count -gt 0) -or
        ($FailOnEnsure -and $ensureLines.Count -gt 0) -or
        ($FailOnEngineError -and ($engineErrorLines.Count -gt 0 -or $unknownErrorLines.Count -gt 0))
    $passed = ($unique.Count -ge $MinimumTests) -and $queueValid -and ($exitCode -eq 0) -and ($failedTests.Count -eq 0) -and (!$blocking)

    [pscustomobject]@{
        Passed = $passed
        Filter = $Filter
        MinimumTests = $MinimumTests
        Tests = $tests
        UniqueTests = $unique.Count
        TotalReportedTests = $allTests.Count
        TotalUniqueTests = $totalUnique
        QueueCount = $queueCount
        QueueValid = $queueValid
        EngineExitCode = $exitCode
        BlockingError = $blocking
        Counts = [pscustomobject]@{
            Fatal = $fatalLines.Count
            Assertion = $assertionLines.Count
            Ensure = $ensureLines.Count
            ProjectError = $projectErrorLines.Count
            EngineError = $engineErrorLines.Count
            Warning = $warningLines.Count
            UnknownError = $unknownErrorLines.Count
        }
        OtherErrorLines = $engineErrorLines.Count + $unknownErrorLines.Count
    }
}
