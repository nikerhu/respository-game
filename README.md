# 归乡田园 v0.4 — 按最新反馈重新整理

本版专门修复你截图里指出的 4 个问题。

## 已修改

### 1. 登录页面
- 仅展示唯一个人主角形象（纯正像素风），删除旧版男女多选卡片。
- 主角默认姓名：`阿山`，玩家可直接在输入框中按需修改。
- 界面居中展示角色，点击“登录游戏”直接进入流程。

### 2. 漫画改成真正的“一画面一画面播放”
不再把 6 格漫画整张显示出来。

现在流程：

`画面1 → 下一画面 → 画面2 → ... → 画面6 → 进入乡村`

资源已经拆成：

```text
assets/comics/male_panels/panel_1.png ~ panel_6.png
```

### 3. 玩家角色标准 Sprite Sheet
人物统一使用标准像素风精灵表及动作序列图：

```text
assets/sprites/player/player_sprite_sheet.png
assets/sprites/player/player_sprite_frames.tres
assets/sprites/player/walk/ (walk_down, walk_up, walk_left, walk_right)
assets/sprites/player/idle/ (idle_down, idle_up, idle_left, idle_right)
assets/sprites/player/tools/ (hoe, watering, fishing)
```

- 标准 AnimatedSprite2D SpriteFrames 配置
- 单帧 32×32，透明背景，横向排列
- 最近邻像素缩放
- 严格纠正左右行走与待机朝向
- 四方向行走与待机状态机驱动，支持农具扩展动作

### 4. 删除地图原来自带的人物
地图中央原先印在背景图上的女角色已经从 `village_map.png` 中清除，游戏里只显示真正可移动的玩家角色。

地图位置：

```text
assets/maps/village_map.png
```

## 运行

Godot 4.x：

1. 解压 ZIP。
2. Godot 项目管理器 → 导入。
3. 选择 `project.godot`。
4. 运行。

## 操作
- WASD / 方向键：移动
- E：交互 / 进入家中 / 继续爸爸对话
- Enter：漫画下一画面 / 对话继续

## 当前流程

```text
启动
 ↓
创建角色
 ↓
女 / 男二选一
 ↓
一个姓名输入框（默认姓名，可修改）
 ↓
登录游戏
 ↓
漫画画面1
 ↓
画面2
 ↓
画面3
 ↓
画面4
 ↓
画面5
 ↓
画面6
 ↓
唯一乡村地图
 ↓
移动寻找自己的家
 ↓
门口按 E
 ↓
进入家中剧情层
 ↓
与爸爸第一次沟通
```

目录继续使用英文，主要 GDScript 均有中文注释。
