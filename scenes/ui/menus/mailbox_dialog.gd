class_name MailboxDialog
extends Control

signal closed()

var panel: PanelContainer
var content_container: VBoxContainer
var tab_letters_btn: Button
var tab_quests_btn: Button
var current_tab: int = 0 # 0: letters, 1: quests

const QUESTS: Array[Dictionary] = [
	{
		"id": "quest_clean_field",
		"title": "【初入田园：清理农场】",
		"desc": "将农舍前院的荒地稍作清理，收集 5 份木材与 5 份纤维干草。",
		"req_items": {"wood": 5, "fiber": 5},
		"reward_money": 150
	},
	{
		"id": "quest_break_rocks",
		"title": "【采矿碎石：修整院落】",
		"desc": "用铁镐敲碎庭院散落的石块，收集 3 份石头。",
		"req_items": {"stone": 3},
		"reward_money": 150
	},
	{
		"id": "quest_farm_expand",
		"title": "【资源富集：伐木进阶】",
		"desc": "劈开硬木落木或树桩，收集 2 份优质硬木与 5 份木材。",
		"req_items": {"hardwood": 2, "wood": 5},
		"reward_money": 200
	}
]

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
	visible = false

func _build_ui() -> void:
	var dimmer := ColorRect.new()
	dimmer.color = Color(0, 0, 0, 0.45)
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	dimmer.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed:
			close()
	)
	add_child(dimmer)

	panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(740, 480)
	panel.position = Vector2((1280 - 740) / 2.0, (720 - 480) / 2.0)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.14, 0.10, 0.07, 0.97)
	style.border_color = Color("#d4af37")
	style.set_border_width_all(3)
	style.set_corner_radius_all(8)
	style.content_margin_left = 22
	style.content_margin_right = 22
	style.content_margin_top = 16
	style.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	# 标题栏
	var top_row := HBoxContainer.new()
	vbox.add_child(top_row)

	var title := Label.new()
	title.text = "📬 古文村信箱与告示"
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color("#ffd700"))
	top_row.add_child(title)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_child(spacer)

	var close_btn := Button.new()
	close_btn.text = " ✕ "
	close_btn.add_theme_font_size_override("font_size", 16)
	close_btn.pressed.connect(close)
	top_row.add_child(close_btn)

	# 选项卡切换行
	var tab_row := HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 12)
	vbox.add_child(tab_row)

	tab_letters_btn = Button.new()
	tab_letters_btn.text = " 📜 村务来信 "
	tab_letters_btn.custom_minimum_size = Vector2(140, 36)
	tab_letters_btn.pressed.connect(func(): _switch_tab(0))
	tab_row.add_child(tab_letters_btn)

	tab_quests_btn = Button.new()
	tab_quests_btn.text = " 📋 村务委托任务 "
	tab_quests_btn.custom_minimum_size = Vector2(160, 36)
	tab_quests_btn.pressed.connect(func(): _switch_tab(1))
	tab_row.add_child(tab_quests_btn)

	var sep := HSeparator.new()
	vbox.add_child(sep)

	# 内容容器
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(690, 310)
	vbox.add_child(scroll)

	content_container = VBoxContainer.new()
	content_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_container.add_theme_constant_override("separation", 12)
	scroll.add_child(content_container)

	_switch_tab(0)

func open() -> void:
	visible = true
	_render_content()

func close() -> void:
	visible = false
	closed.emit()

func _switch_tab(idx: int) -> void:
	current_tab = idx
	_render_content()

func _render_content() -> void:
	if not content_container:
		return
	for c in content_container.get_children():
		c.queue_free()

	if current_tab == 0:
		_render_letters()
	else:
		_render_quests()

func _render_letters() -> void:
	var letters = [
		{
			"sender": "村长伯伯",
			"title": "《开荒赠言与出货指引》",
			"text": "阿山，见字如面！很高兴看到你回到古文村定居。你门前的大片田地多年未曾打理，杂草丛生，散落着不少石头、树桩与枯木。\n\n你可以善用手中的 🪓 铁斧、⛏️ 铁镐、🌾 镰刀逐步将庭院规整出来。整理出的原木、石料与干草都不要丢弃，可以直接投入屋旁的【出货大木桶】售卖，换取开荒起步的铜钱！\n\n赚到铜钱后，记得打开背包点击【扩容】，可以拓展更多格位！"
		},
		{
			"sender": "老农阿伯",
			"title": "《农事秘诀：翻土与浇水》",
			"text": "小伙子，耕田可是门细致活！\n\n【第一则】：如果土地上有石头、杂草阻碍，铁锄是刨不动的，必须先用铁镐把石头敲碎、用镰刀割除杂草，地皮干净了才能挥锄翻垄。\n\n【第二则】：翻出干农田后，记得换上 💧 喷壶仔细浇水。充分湿润的深褐色土地才是播种育苗的最好温床！"
		}
	]

	for l in letters:
		var card := PanelContainer.new()
		var card_style := StyleBoxFlat.new()
		card_style.bg_color = Color(0.20, 0.14, 0.10, 0.9)
		card_style.border_color = Color("#8c6239")
		card_style.set_border_width_all(1)
		card_style.set_corner_radius_all(6)
		card_style.content_margin_left = 16
		card_style.content_margin_right = 16
		card_style.content_margin_top = 12
		card_style.content_margin_bottom = 12
		card.add_theme_stylebox_override("panel", card_style)
		content_container.add_child(card)

		var cvbox := VBoxContainer.new()
		cvbox.add_theme_constant_override("separation", 6)
		card.add_child(cvbox)

		var head := Label.new()
		head.text = "%s —— 发件人：%s" % [l["title"], l["sender"]]
		head.add_theme_font_size_override("font_size", 16)
		head.add_theme_color_override("font_color", Color("#ffd700"))
		cvbox.add_child(head)

		var body := Label.new()
		body.text = l["text"]
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.add_theme_font_size_override("font_size", 13)
		body.add_theme_color_override("font_color", Color("#e6dacd"))
		cvbox.add_child(body)

func _render_quests() -> void:
	var inv: InventoryManager = GameState.inventory

	for q in QUESTS:
		var q_id: String = q["id"]
		var is_done: bool = GameState.completed_quests.get(q_id, false)

		var card := PanelContainer.new()
		var card_style := StyleBoxFlat.new()
		card_style.bg_color = Color(0.20, 0.14, 0.10, 0.9)
		card_style.border_color = Color("#ffd700") if not is_done else Color(0.3, 0.3, 0.3)
		card_style.set_border_width_all(2 if not is_done else 1)
		card_style.set_corner_radius_all(6)
		card_style.content_margin_left = 16
		card_style.content_margin_right = 16
		card_style.content_margin_top = 12
		card_style.content_margin_bottom = 12
		card.add_theme_stylebox_override("panel", card_style)
		content_container.add_child(card)

		var cvbox := VBoxContainer.new()
		cvbox.add_theme_constant_override("separation", 6)
		card.add_child(cvbox)

		# 标题与奖励
		var hrow := HBoxContainer.new()
		cvbox.add_child(hrow)

		var title_lbl := Label.new()
		title_lbl.text = q["title"]
		title_lbl.add_theme_font_size_override("font_size", 16)
		title_lbl.add_theme_color_override("font_color", Color("#ffd700") if not is_done else Color("#888888"))
		hrow.add_child(title_lbl)

		var sp := Control.new()
		sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hrow.add_child(sp)

		var rwd_lbl := Label.new()
		rwd_lbl.text = "赏金：%d 文" % q["reward_money"]
		rwd_lbl.add_theme_font_size_override("font_size", 15)
		rwd_lbl.add_theme_color_override("font_color", Color("#ffdd55"))
		hrow.add_child(rwd_lbl)

		# 描述
		var desc_lbl := Label.new()
		desc_lbl.text = q["desc"]
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.add_theme_font_size_override("font_size", 13)
		desc_lbl.add_theme_color_override("font_color", Color("#e6dacd"))
		cvbox.add_child(desc_lbl)

		# 进度与提交行
		var prog_row := HBoxContainer.new()
		prog_row.add_theme_constant_override("separation", 14)
		cvbox.add_child(prog_row)

		var can_turn_in := true
		var prog_texts: Array[String] = []
		var req: Dictionary = q.get("req_items", {})
		for item_id in req.keys():
			var needed: int = req[item_id]
			var cur: int = inv.get_item_count(item_id) if inv else 0
			var item_name: String = InventoryManager.ITEM_REGISTRY.get(item_id, {}).get("name", item_id)
			prog_texts.append("%s: %d/%d" % [item_name, cur, needed])
			if cur < needed:
				can_turn_in = false

		var prog_lbl := Label.new()
		prog_lbl.text = "收集进度：" + "，".join(prog_texts)
		prog_lbl.add_theme_font_size_override("font_size", 13)
		prog_lbl.add_theme_color_override("font_color", Color("#85e085") if can_turn_in else Color("#ff9980"))
		prog_row.add_child(prog_lbl)

		var sp2 := Control.new()
		sp2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		prog_row.add_child(sp2)

		if is_done:
			var done_lbl := Label.new()
			done_lbl.text = "✔ 已达成领赏"
			done_lbl.add_theme_font_size_override("font_size", 14)
			done_lbl.add_theme_color_override("font_color", Color("#888888"))
			prog_row.add_child(done_lbl)
		else:
			var claim_btn := Button.new()
			claim_btn.text = " 交付任务领赏 "
			claim_btn.disabled = not can_turn_in
			claim_btn.custom_minimum_size = Vector2(130, 32)
			claim_btn.pressed.connect(func():
				_on_claim_quest(q)
			)
			prog_row.add_child(claim_btn)

func _on_claim_quest(q: Dictionary) -> void:
	var q_id: String = q["id"]
	var inv: InventoryManager = GameState.inventory
	if not inv:
		return
	
	# 扣除对应材料
	var req: Dictionary = q.get("req_items", {})
	for item_id in req.keys():
		inv.remove_item(item_id, req[item_id])
	
	# 发放赏金
	GameState.add_money(q["reward_money"])
	GameState.completed_quests[q_id] = true

	_render_quests()
