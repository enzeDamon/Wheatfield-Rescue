# Tractor Firebreak Godot Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a playable 3D Godot prototype for the tractor firebreak game described in `docs/gameplay-design.md`.

**Architecture:** The project is split into three explicit layers. `src/engine` contains reusable data, simulation, and rendering tools with no level-specific content. `src/render` contains Godot nodes that visualize farm cells, fire, tractor meshes, camera, and minimap state. `src/presentation` wires simple designer-facing settings into a playable level, input, HUD, and win/loss flow.

**Tech Stack:** Godot 4.1.3 stable, GDScript, built-in 3D primitives, headless Godot script tests, optional Godot source build scripts under `engine_build/`.

---

## File Structure

- `project.godot`: Godot project entry point and render settings.
- `scenes/main/Main.tscn`: Root 3D scene.
- `tests/run_tests.gd`: Lightweight headless test runner.
- `tests/test_farm_simulation.gd`: Gameplay logic tests for fire spread, firebreaks, tractor cutting, and settlement ratio.
- `src/engine/simulation/farm_grid.gd`: Grid data model and wheat/fire state accounting.
- `src/engine/simulation/fire_simulation.gd`: Deterministic fire spread and containment logic.
- `src/engine/simulation/tractor_field_cutter.gd`: Converts tractor world position into firebreak cells.
- `src/engine/rendering/material_palette.gd`: Shared material factory for 3D farm visuals.
- `src/engine/rendering/grid_mesh_tools.gd`: Shared helpers for converting grid cells to world positions.
- `src/render/farm_grid_renderer.gd`: Renders wheat, fire, burned ground, and firebreaks.
- `src/render/tractor_view.gd`: Procedural tractor model.
- `src/render/minimap_view.gd`: HUD minimap drawn from grid state.
- `src/presentation/config/level_definition.gd`: Designer-facing level resource.
- `src/presentation/config/level_catalog.gd`: Simple level definitions as editable GDScript data.
- `src/presentation/input/input_actions.gd`: Registers default controls in code.
- `src/presentation/tractor_controller.gd`: Third-person tractor movement.
- `src/presentation/hud_controller.gd`: HUD labels and minimap updates.
- `src/presentation/main_game.gd`: Main gameplay orchestration.
- `engine_build/README.md`: Local Godot source build notes.
- `engine_build/build_godot_windows.ps1`: Dependency-aware build helper that does not run a full build unless dependencies exist.

## Tasks

### Task 1: Test Harness

**Files:**
- Create: `project.godot`
- Create: `tests/run_tests.gd`
- Create: `tests/test_farm_simulation.gd`

- [ ] Create a Godot project file targeting Godot 4.1.3 and `scenes/main/Main.tscn`.
- [ ] Create a test runner that loads each test script, executes methods beginning with `test_`, prints pass/fail lines, and exits non-zero on failure.
- [ ] Create failing tests that define the desired API for `FarmGrid`, `FireSimulation`, and `TractorFieldCutter`.
- [ ] Run `D:\下载\dcce5734-f865-41fc-8fec-5d647ea3e387\Godot_v4.1.3-stable_win64_console.exe --headless --path D:\救火小游戏 --script res://tests/run_tests.gd`.
- [ ] Expected result before implementation: tests fail because engine-layer scripts do not exist yet.

### Task 2: Engine Simulation Layer

**Files:**
- Create: `src/engine/simulation/farm_grid.gd`
- Create: `src/engine/simulation/fire_simulation.gd`
- Create: `src/engine/simulation/tractor_field_cutter.gd`

- [ ] Implement `FarmGrid.new(width, height)` with cell state constants for wheat, burning, burned, firebreak, road, and water.
- [ ] Implement grid indexing, `get_cell`, `set_cell`, `count_state`, `get_saved_wheat_ratio`, and `is_flammable`.
- [ ] Implement `FireSimulation.step(grid, wind_direction)` so burning cells become burned after spreading to adjacent flammable wheat, blocked by firebreaks, roads, water, and burned cells.
- [ ] Implement `FireSimulation.is_fire_contained(grid)` so contained fire returns true when no burning cell can reach adjacent healthy wheat.
- [ ] Implement `TractorFieldCutter.cut_at_world_position(grid, position, cell_size, radius_cells)` so tractor movement creates firebreak cells from healthy wheat.
- [ ] Re-run the headless tests and keep changes minimal until all tests pass.

### Task 3: Engine Rendering Tools

**Files:**
- Create: `src/engine/rendering/material_palette.gd`
- Create: `src/engine/rendering/grid_mesh_tools.gd`

- [ ] Implement stable material creation for wheat, burning fire, burned soil, firebreak dirt, roads, water, tractor body, and UI accents.
- [ ] Implement grid-to-world and world-to-grid helpers shared by renderers and gameplay cutting.
- [ ] Add a small script-level smoke check through the existing test runner if helper behavior becomes non-trivial.

### Task 4: Render Layer

**Files:**
- Create: `src/render/farm_grid_renderer.gd`
- Create: `src/render/tractor_view.gd`
- Create: `src/render/minimap_view.gd`

- [ ] Implement `FarmGridRenderer.set_grid(grid)` and `refresh()` to display each cell state with simple 3D meshes.
- [ ] Implement `TractorView` as a procedural low-poly tractor using box and cylinder meshes.
- [ ] Implement `MinimapView.set_grid(grid, tractor_cell, target_ratio)` using `Control._draw()`.
- [ ] Keep renderers data-driven: renderers read grid/controller state but do not own gameplay rules.

### Task 5: Presentation Layer

**Files:**
- Create: `src/presentation/config/level_definition.gd`
- Create: `src/presentation/config/level_catalog.gd`
- Create: `src/presentation/input/input_actions.gd`
- Create: `src/presentation/tractor_controller.gd`
- Create: `src/presentation/hud_controller.gd`
- Create: `src/presentation/main_game.gd`
- Create: `scenes/main/Main.tscn`

- [ ] Define one playable level using simple arrays: width, height, roads, water, initial fires, wind, and target saved ratio.
- [ ] Register default controls: `drive_forward`, `drive_backward`, `steer_left`, `steer_right`, `handbrake`, `boost`, `toggle_map`.
- [ ] Implement third-person tractor motion and camera follow.
- [ ] Implement `MainGame` to load the level, tick fire spread, cut firebreaks under the tractor, refresh renderers, update HUD, and detect win/loss.
- [ ] Implement HUD labels for saved wheat percentage, target percentage, status, and a minimap.

### Task 6: Engine Source Build Preparation

**Files:**
- Create: `engine_build/README.md`
- Create: `engine_build/build_godot_windows.ps1`

- [ ] Document that the playable prototype targets the installed Godot `4.1.3.stable.official.f06b6836a`.
- [ ] Add a build helper that checks for Git, Python, SCons, and MSVC before attempting to clone or build Godot.
- [ ] Clone Godot source only when dependencies are present or when the user explicitly runs the helper.
- [ ] Keep custom engine source outside the gameplay layers so game code remains portable to stock Godot while rendering optimization work evolves.

### Task 7: Verification

**Files:**
- Read/execute project files.

- [ ] Run the GDScript logic tests through Godot headless.
- [ ] Run Godot once in headless mode against `scenes/main/Main.tscn` long enough to confirm the project loads without script errors.
- [ ] Inspect command output for errors and warnings.
- [ ] Summarize what is playable, what is prepared for engine-source compilation, and what remains for future polish.

## Self-Review

- The plan covers the explicit 3D requirement with a 3D root scene, third-person tractor controller, camera, and 3D farm renderer.
- The plan enforces the requested architecture with clear `engine`, `render`, and `presentation` directories.
- The first playable scope implements the design document's core loop: wheat fire spreads, tractor cuts firebreaks, minimap shows state, and saved wheat percentage determines win/loss.
- Godot source compilation is treated as an engine build track, not as a prerequisite for game logic, because the current local shell is missing SCons and an exposed MSVC compiler.
