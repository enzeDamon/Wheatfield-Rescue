param(
    [string]$GodotVersion = "4.1.3-stable",
    [string]$SourceDir = "$PSScriptRoot\godot-src",
    [int]$Jobs = [Math]::Max(1, [Environment]::ProcessorCount - 1),
    [switch]$Build
)

$ErrorActionPreference = "Stop"

function Test-CommandAvailable {
    param([string]$Name)
    return $null -ne (Get-Command $Name -ErrorAction SilentlyContinue)
}

function Get-VsDevCmdPath {
    $vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
    if (-not (Test-Path -LiteralPath $vswhere)) {
        return $null
    }

    $installPath = & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
    if ([string]::IsNullOrWhiteSpace($installPath)) {
        return $null
    }

    $candidate = Join-Path $installPath "Common7\Tools\VsDevCmd.bat"
    if (Test-Path -LiteralPath $candidate) {
        return $candidate
    }
    return $null
}

function Test-PythonSConsAvailable {
    if (-not ((Test-CommandAvailable "python") -or (Test-CommandAvailable "py"))) {
        return $false
    }

    $previousPreference = $ErrorActionPreference
    $ErrorActionPreference = "SilentlyContinue"
    python -m SCons --version *> $null
    $ok = $LASTEXITCODE -eq 0
    $ErrorActionPreference = $previousPreference
    return $ok
}

function Get-SConsCommandForPowerShell {
    if (Test-CommandAvailable "scons") {
        return "scons"
    }
    if (Test-PythonSConsAvailable) {
        return "python -m SCons"
    }
    return $null
}

function Write-Check {
    param(
        [string]$Name,
        [bool]$Ok,
        [string]$Hint
    )

    if ($Ok) {
        Write-Host "[ok] $Name"
    } else {
        Write-Host "[missing] $Name - $Hint"
    }
}

$gitOk = Test-CommandAvailable "git"
$pythonOk = (Test-CommandAvailable "python") -or (Test-CommandAvailable "py")
$sconsCommand = Get-SConsCommandForPowerShell
$sconsOk = $null -ne $sconsCommand
$clOk = Test-CommandAvailable "cl"
$vsDevCmd = Get-VsDevCmdPath
$msvcOk = $clOk -or ($null -ne $vsDevCmd)

Write-Host "Checking Godot source build prerequisites..."
Write-Check "Git" $gitOk "Install Git for Windows and reopen the shell."
Write-Check "Python" $pythonOk "Install Python 3 and ensure it is on PATH."
Write-Check "SCons" $sconsOk "Run: python -m pip install scons"
Write-Check "MSVC build tools" $msvcOk "Install Visual Studio Build Tools with the C++ workload."

if ($sconsOk) {
    Write-Host "[info] SCons command: $sconsCommand"
}
if ($msvcOk -and -not $clOk) {
    Write-Host "[info] Found Visual Studio developer environment: $vsDevCmd"
}

if (-not ($gitOk -and $pythonOk -and $sconsOk -and $msvcOk)) {
    Write-Host ""
    Write-Host "Prerequisites are incomplete. The gameplay project can still run on the installed Godot editor."
    exit 2
}

if (-not (Test-Path -LiteralPath $SourceDir)) {
    Write-Host "Cloning Godot $GodotVersion into $SourceDir ..."
    git clone --branch $GodotVersion --depth 1 https://github.com/godotengine/godot.git $SourceDir
} else {
    Write-Host "Using existing Godot source at $SourceDir"
}

if (-not $Build) {
    Write-Host "Dependencies and source are ready. Re-run with -Build to compile."
    exit 0
}

Push-Location $SourceDir
try {
    Write-Host "Building Godot editor for Windows x86_64..."
    $sconsArgs = "platform=windows target=editor arch=x86_64 -j$Jobs"
    if ($clOk) {
        Invoke-Expression "$sconsCommand $sconsArgs"
    } else {
        $sourceDirForCmd = (Resolve-Path -LiteralPath $SourceDir).Path
        $command = "`"$vsDevCmd`" -arch=x64 -host_arch=x64 && cd /d `"$sourceDirForCmd`" && $sconsCommand $sconsArgs"
        cmd.exe /c $command
    }
} finally {
    Pop-Location
}
