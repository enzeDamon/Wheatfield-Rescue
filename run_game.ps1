param(
    [switch]$SmokeTest,
    [switch]$Headless
)

$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$CustomGodot = Join-Path $ProjectRoot "engine_build\godot-src\bin\godot.windows.editor.x86_64.console.exe"
$InstalledGodot = "D:\下载\dcce5734-f865-41fc-8fec-5d647ea3e387\Godot_v4.1.3-stable_win64_console.exe"

if (Test-Path -LiteralPath $CustomGodot) {
    $Godot = $CustomGodot
} elseif (Test-Path -LiteralPath $InstalledGodot) {
    $Godot = $InstalledGodot
} else {
    throw "No Godot executable found. Expected custom build at '$CustomGodot' or installed Godot at '$InstalledGodot'."
}

if ($SmokeTest) {
    if ($Headless) {
        & $Godot --headless --path $ProjectRoot --script "res://tests/smoke_run_main.gd"
    } else {
        & $Godot --path $ProjectRoot --script "res://tests/smoke_run_main.gd"
    }
    exit $LASTEXITCODE
}

if ($Headless) {
    & $Godot --headless --path $ProjectRoot
} else {
    & $Godot --path $ProjectRoot
}
exit $LASTEXITCODE
