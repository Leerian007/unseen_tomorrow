# 暮钟镇 · 原型美术 v1

用 Aseprite 打开 preview_intact.aseprite 和 preview_broken.aseprite 查看相同机位的两种组合。预览将森林桥、锚点和暮钟镇集中展示，便于比较。游戏内的修钟、桥梁和房屋状态可分别组合。

## 接入 Godot

- 画面 640×360，建议按 2 倍整数放大，纹理过滤选 Nearest。town_far 和 town_near 分层摆放。
- 角色单格 48×48，横向依次排帧，脚底参考点 (24,44)。主角和守卫面朝右，莉安面朝左。保留独立碰撞体，当前场景的 12×16 碰撞体需另行实测。
- 每帧毫秒数按顺序记录在 assets/licenses/asset_manifest.csv 的 notes 列。主角攻击第 3、4 帧有效，守卫前两帧为前摇。受击、死亡、攻击和切换特效播放一次。死亡末帧为跪倒，播完可隐藏。
- town_16px 使用 16×16 网格，首行是地表，第二行是墙体。platform 是 64×16 的独立平台。桥面顶边在本地 y=32，完整跨度 160，破损时仅保留左右各 32 像素。碰撞需由关卡配置。
- 房屋已包含门窗和灯。恢复时复用 home_intact，移除单独摆放的信与白花。血量图为满血样稿，书和对话框预留文字空间。
- 当前仅交付美术资源。发布前请复核 AI 辅助素材的授权及平台要求。

## 源文件

每张 PNG 对应同名 Aseprite 工程。预览使用绘制时的图层快照。手修前请备份，重跑 build.lua 会覆盖同名源文件、PNG 和清单。脚本从项目根目录运行，需已存在 assets/licenses 目录。

```powershell
& 'D:\SteamLibrary\steamapps\common\Aseprite\aseprite.exe' -b --script art_source/town_v1/build.lua
& 'D:\SteamLibrary\steamapps\common\Aseprite\aseprite.exe' -b --script art_source/town_v1/verify.lua
```

verify.lua 重新打开清单中的源文件，检查尺寸、非空帧、帧时长和导出像素。结果见 verify.log。
