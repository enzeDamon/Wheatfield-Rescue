# Godot Source Build Track

The playable prototype targets the local installed editor:

`D:\下载\dcce5734-f865-41fc-8fec-5d647ea3e387\Godot_v4.1.3-stable_win64_console.exe`

Version confirmed by CLI:

`4.1.3.stable.official.f06b6836a`

The local custom editor built from source is:

`engine_build\godot-src\bin\godot.windows.editor.x86_64.console.exe`

Graphical editor:

`engine_build\godot-src\bin\godot.windows.editor.x86_64.exe`

Version:

`4.1.3.stable.custom_build.fc7920185`

## Why This Is Separate

The game code is intentionally portable to stock Godot first. Rendering optimization that truly needs engine changes should live in a custom Godot source build, but gameplay, level data, and render-layer scripts should continue to run on the official editor while engine work is in progress.

This separation keeps the project usable even when a custom engine build is temporarily broken.

## Build Prerequisites

For a Windows editor build, the local machine needs:

- Git
- Python 3
- SCons (`scons` on PATH or `python -m SCons`)
- Microsoft Visual C++ build tools exposed in the current shell

Official Godot build documentation:

- https://docs.godotengine.org/en/stable/contributing/development/compiling/index.html
- https://docs.godotengine.org/en/stable/contributing/development/compiling/compiling_for_windows.html

## Helper Script

Run a dependency check:

```powershell
.\engine_build\build_godot_windows.ps1
```

Clone and build after prerequisites are available:

```powershell
.\engine_build\build_godot_windows.ps1 -Build
```

The helper targets `4.1.3-stable` by default so it matches the local installed editor. Change `-GodotVersion` only when the project is ready to migrate. Use `-Jobs 4` or another value to control parallel compilation.
