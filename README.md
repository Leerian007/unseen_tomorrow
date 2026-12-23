# 未曾发生的明日

Windows 单机 2D 冒险原型。工程使用 Godot **4.8.stable.official** 普通版（GDScript），主场景为 `res://scenes/rooms/r_town.tscn`。

## 运行

用 Godot 项目管理器导入根目录的 `project.godot`，打开后按 **F5**。**A/D** 或 **←/→** 移动，**空格/W/↑** 跳跃，**J/鼠标左键** 攻击。到暮钟镇东边按 **E** 进入训练场，可练习三阶平台和残律守卫战斗。在训练场西侧按 **E** 回镇。当前内部画布为 **640×360**，默认游戏窗口为 **1280×720**。

在暮钟镇东侧的森林入口按 **E** 去断桥。初次进入时桥处于 B 轨迹，沿断口下方进入地下遗迹。在遗迹按 **E** 拾取时晶碎片后，可在锚点按 **Q** 切到 A 轨迹。经遗迹东侧捷径抵达断桥东岸，从完整的桥面回镇。轨迹和能力在本次运行中保留。

## 暮钟镇回归

在工程根目录打开 PowerShell，将变量设为本机 Godot 控制台程序的路径。首次检出或资源有变化时，先导入资源。

```powershell
$godotExe = 'D:/AppFiles/GameProject/godot/Godot_v4.8-stable_win64.exe/Godot_v4.8-stable_win64_console.exe'
& $godotExe --headless --path . --import
& $godotExe --headless --path . --script res://tests/verify_town.gd
```

测试检查出生、移动、转向、边界碰撞、相机和跳跃。退出码 0 表示通过。

训练场回归覆盖 CT-01 至 CT-04，包括三阶平台、连续 50 次跳跃、攻击时序、躲避守卫攻击、重叠受击与检查点复活。用以下命令分别检查不同帧率下的表现，全程不打开游戏窗口。

```powershell
foreach ($testFps in 30, 60, 120) {
    & $godotExe --headless --path . --fixed-fps $testFps --script res://tests/verify_m1.gd
    if ($LASTEXITCODE -ne 0) { throw "M1 regression failed at $testFps FPS" }
}
```

双轨回归覆盖初始下路、能力解锁、碰撞拒绝、隐藏层停用、跨桥回镇及检查点恢复。

```powershell
& $godotExe --headless --path . --fixed-fps 60 --script res://tests/verify_m2.gd
```

## Windows x86_64 测试包

在 Godot 的 **Editor → Manage Export Templates** 中安装与引擎版本一致的模板。随后在工程根目录运行以下命令，或在编辑器的 **Project → Export** 中选择 `Windows x86_64 Test`。引擎和模板来自 [Godot 4.8-stable](https://github.com/godotengine/godot-builds/releases/tag/4.8-stable)。

```powershell
New-Item -ItemType Directory -Force build/windows | Out-Null
& $godotExe --headless --path . --export-debug 'Windows x86_64 Test'
```

双击 `build/windows/unseen_tomorrow.exe` 启动。该测试预设将游戏数据内嵌在 EXE 中，可把它单独复制到其他文件夹运行。关闭窗口退出。

工程保留导出包中的文本场景格式。实测 Godot 4.8 转换暮钟镇场景时会丢失玩家相机子节点的边界覆盖，保留文本格式可让导出包与编辑器保持一致。

实施和验收进度见[开发计划](docs/DevelopmentPlan.md)。
