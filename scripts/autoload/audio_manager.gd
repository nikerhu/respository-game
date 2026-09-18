extends Node

# 全局音频播放管理器 (AudioManager)
# 统一管理背景音乐 (BGM)、环境音效 (Ambiance) 和各类动作音效 (SFX)

var bgm_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []
const SFX_POOL_SIZE: int = 8
var current_sfx_index: int = 0

var bgm_volume_db: float = 0.0
var sfx_volume_db: float = 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# 初始化 BGM 播放器
	bgm_player = AudioStreamPlayer.new()
	bgm_player.bus = "Master"
	add_child(bgm_player)
	
	# 初始化 SFX 播放器池
	for i in range(SFX_POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		sfx_players.append(p)

func play_bgm(stream: AudioStream, fade_in_sec: float = 1.0) -> void:
	if not stream:
		return
	if bgm_player.playing and bgm_player.stream == stream:
		return
	
	if fade_in_sec > 0.0 and bgm_player.playing:
		var tween := create_tween()
		tween.tween_property(bgm_player, "volume_db", -40.0, fade_in_sec * 0.5)
		tween.tween_callback(func():
			bgm_player.stream = stream
			bgm_player.play()
			var tween_in := create_tween()
			tween_in.tween_property(bgm_player, "volume_db", bgm_volume_db, fade_in_sec * 0.5)
		)
	else:
		bgm_player.stream = stream
		bgm_player.volume_db = bgm_volume_db
		bgm_player.play()

func stop_bgm(fade_out_sec: float = 1.0) -> void:
	if not bgm_player.playing:
		return
	if fade_out_sec > 0.0:
		var tween := create_tween()
		tween.tween_property(bgm_player, "volume_db", -40.0, fade_out_sec)
		tween.tween_callback(Callable(bgm_player, "stop"))
	else:
		bgm_player.stop()

func play_sfx(stream: AudioStream, pitch_scale_range: Vector2 = Vector2(0.95, 1.05)) -> void:
	if not stream:
		return
	var player := sfx_players[current_sfx_index]
	current_sfx_index = (current_sfx_index + 1) % SFX_POOL_SIZE
	
	player.stream = stream
	player.volume_db = sfx_volume_db
	player.pitch_scale = randf_range(pitch_scale_range.x, pitch_scale_range.y)
	player.play()

func play_ui_click() -> void:
	# 占位或读取默认点击音效
	pass

func play_chop() -> void:
	pass

func play_mine() -> void:
	pass
