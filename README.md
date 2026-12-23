# 未曾发生的明日

Windows 单机 2D 冒险原型。工程使用 Godot **4.8.stable.official** 普通版（GDScript），主场景为 `res://scenes/rooms/r_town.tscn`。

## 运行

用 Godot 项目管理器导入根目录的 `project.godot`，打开后按 **F5**。**A/D** 或 **←/→** 移动，**空格/W/↑** 跳跃。当前内部画布为 **640×360**，默认游戏窗口为 **1280×720**。

## 暮钟镇回归

在工程根目录打开 PowerShell，将变量设为本机 Godot 控制台程序的路径。首次检出或资源有变化时，先导入资源。

```powershell
$godotExe = 'D:/AppFiles/GameProject/godot/Godot_v4.8-stable_win64.exe/Godot_v4.8-stable_win64_console.exe'
& $godotExe --headless --path . --import
& $godotExe --headless --path . --script res://tests/verify_town.gd
```

测试检查出生、移动、转向、边界碰撞、相机和跳跃。退出码 0 表示通过。

## Windows x86_64 测试包

在 Godot 的 **Editor → Manage Export Templates** 中安装与引擎版本一致的模板。随后在工程根目录运行以下命令，或在编辑器的 **Project → Export** 中选择 `Windows x86_64 Test`。引擎和模板来自 [Godot 4.8-stable](https://github.com/godotengine/godot-builds/releases/tag/4.8-stable)。

```powershell
New-Item -ItemType Directory -Force build/windows | Out-Null
& $godotExe --headless --path . --export-debug 'Windows x86_64 Test'
```

双击 `build/windows/unseen_tomorrow.exe` 启动。该测试预设将游戏数据内嵌在 EXE 中，可把它单独复制到其他文件夹运行。关闭窗口退出。

工程保留导出包中的文本场景格式。实测 Godot 4.8 转换暮钟镇场景时会丢失玩家相机子节点的边界覆盖，保留文本格式可让导出包与编辑器保持一致。

实施和验收进度见[开发计划](docs/DevelopmentPlan.md)。
