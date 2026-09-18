class_name FarmHUD
extends CanvasLayer

# 游戏常驻 HUD (HUD)
# 包含：日期时间时钟、体力与生命条、金币计数器、快捷工具栏

@onready var stamina_bar: ProgressBar = $MarginContainer/TopRight/StatusBox/StaminaBar
@onready var gold_label: Label = $MarginContainer/TopRight/StatusBox/GoldBox/GoldLabel
@onready var time_label: Label = $MarginContainer/TopRight/StatusBox/TimeLabel
@onready var hotbar_container: HBoxContainer = $BottomCenter/HotbarContainer

var current_slot: int = 0
const SLOT_COUNT: int = 10
var slot_buttons: Array[Button] = []

func _ready() -> void:
	if EventBus:
		EventBus.money_changed.connect(_on_money_changed)
		EventBus.stamina_changed.connect(_on_stamina_changed)
		EventBus.time_tick.connect(_on_time_tick)
	
	if GameManager:
		_on_money_changed(GameManager.money)
		_on_stamina_changed(GameManager.stamina, GameManager.max_stamina)

func _on_money_changed(new_amount: int) -> void:
	if gold_label:
		gold_label.text = str(new_amount) + " 文"

func _on_stamina_changed(cur: float, max_val: float) -> void:
	if stamina_bar:
		stamina_bar.max_value = max_val
		stamina_bar.value = cur

func _on_time_tick(hour: int, minute: int) -> void:
	if time_label:
		time_label.text = "%02d:%02d" % [hour, minute]
