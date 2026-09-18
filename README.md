# 《古文村桃园》 (Chinese Rural Village Game)

一款基于 **Godot Engine 4.7.2** 开发的高品质古风田园像素风格 RPG 游戏。

---

## 🌟 核心特色与架构

- **标准模块化架构**：严格遵循高内聚、实体独立的目录规范，场景、角色、道具、地图、UI 分层清晰。
- **星露谷原版标准农场地貌**：忠实还原 64×52（2048×1664 px）经典田园布局，包含自家庭院中式农舍、先祖神龛、温室废墟、双自然池塘及茂密微地貌植被。
- **16-bit 像素艺术树木与道具**：包含圆树冠、银杏、枫树、红枫、水蜜桃树、高山松与老橡树，支持受击震颤晃动、玩家遮挡半透明与掉落物收集。
- **全局单例系统**：`GameManager`（时间与数值）、`EventBus`（解耦信号总线）、`AudioManager`（音频管理）、`SceneRouter`（平滑路由）。

---

## 📂 项目目录规范与全文件说明

本项目实行严格的文件目录规范。关于全工程每一级目录及每个文件的详细说明，请参阅：

👉 **[项目目录结构与全文件说明规范文档 (docs/PROJECT_DIRECTORY_STRUCTURE.md)](docs/PROJECT_DIRECTORY_STRUCTURE.md)**

> [!IMPORTANT]
> **维护规范：每次新增、修改、重命名或删除文件，都必须同步更新 `docs/PROJECT_DIRECTORY_STRUCTURE.md`！**

---

## 🚀 快速启动

1. 使用 **Godot 4.7.2** 或更高兼容版本打开工程目录。
2. 主入口场景位于：`res://scenes/ui/menus/login_menu.tscn`（或通过 `res://scenes/boot/Boot.tscn` 引导）。
3. 按 `F5` 即可运行游戏，体验从开场全景画卷、角色创建、剧情分镜漫画到进入 64×52 主农场大世界的完整游戏流程。
