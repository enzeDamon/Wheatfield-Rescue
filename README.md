# 拖拉机救火小游戏

这是一个 Godot 4.1.3 的 3D 原型项目。玩家驾驶拖拉机在麦田火灾中开出隔离带，用尽量少的麦田损失阻止火势扩散。

## 运行方式

最简单方式：

```powershell
.\run_game.ps1
```

也可以双击：

```text
run_game.bat
```

推荐使用本次自编译的 Godot：

```powershell
.\engine_build\godot-src\bin\godot.windows.editor.x86_64.console.exe --path .
```

如果要直接打开图形编辑器：

```powershell
.\engine_build\godot-src\bin\godot.windows.editor.x86_64.exe --path .
```

也可以使用你原本的本机 Godot：

```powershell
D:\下载\dcce5734-f865-41fc-8fec-5d647ea3e387\Godot_v4.1.3-stable_win64_console.exe --path .
```

## 操作

- `Enter`：开始游戏 / 胜利后进入下一关
- `W / S`：前进 / 后退
- `A / D`：转向
- `Shift`：加速
- `Space`：手刹降速
- `Tab / M`：切换小地图大小
- `R`：重开当前关
- `N`：胜利后进入下一关
- `Esc / P`：暂停 / 继续

## MVP 内容

- 开始菜单
- 三个固定农场关卡
- 第三人称 3D 拖拉机驾驶
- 麦田火势自动扩散
- 拖拉机开出隔离带
- 小地图显示火势、隔离带、道路、水渠和玩家位置
- HUD 显示关卡、目标、剩余麦田比例和当前火点数
- 胜利、失败、重开、下一关和全通流程

## 架构

项目按三层组织：

- `src/engine`：引擎层。放可复用工具和纯逻辑，例如火势网格、隔离带切割、材质和坐标换算工具。
- `src/render`：渲染层。决定把麦田、火、烧毁地、隔离带、拖拉机和小地图画成什么。
- `src/presentation`：表现层。读取策划配置，处理输入、HUD、关卡启动和胜负流程。

策划调关卡优先改：

`src/presentation/config/level_catalog.gd`

## 测试

用自编译 Godot 跑逻辑和加载测试：

```powershell
.\engine_build\godot-src\bin\godot.windows.editor.x86_64.console.exe --headless --path . --script res://tests/run_tests.gd
```

跑主场景 120 帧 smoke test：

```powershell
.\engine_build\godot-src\bin\godot.windows.editor.x86_64.console.exe --headless --path . --script res://tests/smoke_run_main.gd
```

验证本地启动脚本：

```powershell
.\run_game.ps1 -SmokeTest -Headless
```

## Godot 源码编译

源码在：

`engine_build/godot-src`

自编译产物：

`engine_build/godot-src/bin/godot.windows.editor.x86_64.console.exe`

图形编辑器：

`engine_build/godot-src/bin/godot.windows.editor.x86_64.exe`

重新编译：

```powershell
.\engine_build\build_godot_windows.ps1 -Build -Jobs 4
```

官方编译文档：

- https://docs.godotengine.org/en/stable/contributing/development/compiling/index.html
- https://docs.godotengine.org/en/stable/contributing/development/compiling/compiling_for_windows.html
