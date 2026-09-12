# 美术替换位置

## 玩家角色 (Player)
标准规范目录：
`assets/sprites/player/`

包含资源：
- 精灵总表：`assets/sprites/player/player_sprite_sheet.png` (128×128, 4×4 格子，单帧 32×32)
  - 第 0 行：向下行走 (walk_down, 4帧)
  - 第 1 行：向左行走 (walk_left, 4帧)
  - 第 2 行：向右行走 (walk_right, 4帧)
  - 第 3 行：向上行走 (walk_up, 4帧)
- 待机动作 (`assets/sprites/player/idle/`)：
  - `idle_down.png`, `idle_up.png`, `idle_left.png`, `idle_right.png` (32×32, 单帧)
- 行走动作 (`assets/sprites/player/walk/`)：
  - `walk_down.png`, `walk_up.png`, `walk_left.png`, `walk_right.png` (128×32, 4帧横向排列)
- 工具动作 (`assets/sprites/player/tools/`)：
  - `hoe.png` (锄地, 128×32, 4帧)
  - `watering.png` (浇水, 128×32, 4帧)
  - `fishing.png` (钓鱼, 128×32, 4帧)
- 动画配置文件：`assets/sprites/player/player_sprite_frames.tres` (Godot 4 标准 SpriteFrames，直接供 AnimatedSprite2D 使用)


## 地图
`assets/maps/village_map.png`

如果只换画面风格但建筑位置不变，可以直接覆盖。
如果房屋、池塘、农田、围栏位置改变，需要同步调整：

`scripts/world/VillageMap.gd`

中的碰撞坐标与 `HOME_DOOR` 坐标。

## 漫画
- `assets/comics/female_intro.png`
- `assets/comics/male_intro.png`

## 室内剧情层
`assets/interior/home_interior.png`

室内剧情层不是第二个世界地图，只用于进入家门后的画面。
