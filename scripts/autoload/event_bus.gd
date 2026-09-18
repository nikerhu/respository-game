@warning_ignore("unused_signal")
extends Node

# 全局事件总线 (EventBus)
# 负责解耦游戏内各子系统（时间、背包、角色、环境、UI）之间的信号通信

# 时间与天气系统信号
signal time_tick(hour: int, minute: int)
signal day_changed(day: int, season: String, year: int)
signal weather_changed(new_weather: String)

# 玩家与数值系统信号
signal money_changed(new_amount: int)
signal stamina_changed(current: float, max_value: float)
signal health_changed(current: float, max_value: float)
signal tool_selected(tool_id: String)
signal inventory_updated()

# 对话与剧情信号
signal dialogue_started(speaker_name: String, lines: Array)
signal dialogue_advanced(current_index: int, total_lines: int)
signal dialogue_ended()

# 交互与环境信号
signal interact_prompt_shown(prompt_text: String, target_pos: Vector2)
signal interact_prompt_hidden()
signal tree_chopped(tree_pos: Vector2, tree_type: String)
signal rock_mined(rock_pos: Vector2, rock_type: String)
signal crop_harvested(crop_pos: Vector2, crop_id: String)

# 场景与导航信号
signal scene_change_requested(target_scene_path: String)
signal scene_loaded(scene_path: String)
