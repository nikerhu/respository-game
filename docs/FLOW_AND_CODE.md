# 流程与代码对应关系

| 游戏阶段 | 场景 | 脚本 |
|---|---|---|
| 启动页 | `Boot.tscn` | `Boot.gd` |
| 登录选人 | `LoginScene.tscn` | `LoginScene.gd` |
| 六格漫画 | `ComicScene.tscn` | `ComicScene.gd` |
| 唯一乡村地图 | `VillageMap.tscn` | `VillageMap.gd` |
| 玩家 | `Player.tscn` | `Player.gd` |

## 修改人物移动
`scripts/player/Player.gd`

## 修改父亲对话
`scripts/world/VillageMap.gd` → `_start_father_dialog()`

## 修改人物默认姓名
`scripts/ui/LoginScene.gd` → `_refresh_selection()`

## 修改六格剧情文字
`scripts/ui/ComicScene.gd` → `_get_story_lines()`
