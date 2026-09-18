class_name CharacterCustomizer
extends RefCounted

# =============================================================================
# 16/32位 经典高质量复古农场角色引擎（星露谷风格：3/4 倾斜透视、自然有机身形）
# 核心特性：
# 1. 3/4 俯视倾斜透视侧面：身体倾斜约 35°，胸膛/领口朝向斜前方，前后双肩双臂双腿层次分明。
# 2. 有机圆润人体曲线：肩部柔和斜向滑落（告别90°方块硬拐角），自然收腰与臀腿轮廓。
# 3. 具象生动手脚：双手带有手腕收口、圆润掌心与指节微光；双脚配备立体工装皮靴（鞋帮、圆头、后跟与耐磨底）。
# 4. 动态立体行走大跨步：侧行时前挥手臂与后拉肘部交替，踏步靴与后翘离地靴大幅开合；前后行交错抬腿与重心起伏。
# 5. 全面适配 5 款男发、5 款女发、5 种上衣、5 种下装与 5 种配饰在三维视角下的质感呈现。
# =============================================================================

# 1. 皮肤肤色预设
const SKIN_PALETTES = [
	{"name": "自然米白", "base": Color("#f8be9e"), "shadow": Color("#d69272"), "dark": Color("#4a1e14"), "blush": Color("#f07468")},
	{"name": "星露蜂蜜", "base": Color("#e8a678"), "shadow": Color("#c47a4e"), "dark": Color("#441a10"), "blush": Color("#de6652")},
	{"name": "阳光古铜", "base": Color("#c88a5e"), "shadow": Color("#9c623a"), "dark": Color("#38160c"), "blush": Color("#b6523e")},
	{"name": "质朴黝黑", "base": Color("#8c5632"), "shadow": Color("#60361a"), "dark": Color("#261004"), "blush": Color("#763a26")}
]

# 2. 发型款式（男女各 5 款经典复古发型）
const HAIR_STYLES_MALE = [
	{"name": "经典碎发刺猬头", "id": "spikey"},
	{"name": "阳光微卷侧分",   "id": "sidepart"},
	{"name": "潇洒短发平头",   "id": "crop"},
	{"name": "阳光中分蓬蓬发", "id": "centerpart"},
	{"name": "农夫田园草帽发", "id": "strawhat"}
]

const HAIR_STYLES_FEMALE = [
	{"name": "蓬松及肩波波头", "id": "bob"},
	{"name": "可爱元气双马尾", "id": "pigtails"},
	{"name": "高耸饱满大丸子", "id": "bun"},
	{"name": "披肩田园大卷发", "id": "wavy"},
	{"name": "复古报童遮阳帽", "id": "cap"}
]

const HAIR_STYLES = HAIR_STYLES_MALE

static func get_hair_styles(gender: String = "male") -> Array:
	if gender == "female":
		return HAIR_STYLES_FEMALE
	return HAIR_STYLES_MALE

# 发色预设
const HAIR_PALETTES = [
	{"name": "质朴深栗", "dark": Color("#200c06"), "shadow": Color("#441a0a"), "base": Color("#763616"), "highlight": Color("#b05c2a")},
	{"name": "酒红深紫", "dark": Color("#16041a"), "shadow": Color("#3c0a34"), "base": Color("#7e1a66"), "highlight": Color("#b83a96")},
	{"name": "乌黑发色", "dark": Color("#120e14"), "shadow": Color("#242028"), "base": Color("#423c4a"), "highlight": Color("#6c6478")},
	{"name": "阳光金棕", "dark": Color("#382206"), "shadow": Color("#6e4612"), "base": Color("#b07c28"), "highlight": Color("#e8b046")},
	{"name": "墨绿森林", "dark": Color("#0a180e"), "shadow": Color("#143820"), "base": Color("#245e3c"), "highlight": Color("#449c68")},
	{"name": "烈火橙红", "dark": Color("#260402"), "shadow": Color("#5c1206"), "base": Color("#a0280e"), "highlight": Color("#dc5422")}
]

# 3. 衣服款式
const SHIRT_STYLES = [
	{"name": "经典圆领短袖", "id": "tee"},
	{"name": "工装牛仔背带裤", "id": "overalls"},
	{"name": "三粒扣工装衬衫", "id": "button"},
	{"name": "质朴条纹长袖", "id": "striped"},
	{"name": "叠穿农夫马甲", "id": "vest"}
]

const SHIRT_PALETTES = [
	{"name": "落日赭红", "dark": Color("#400808"), "shadow": Color("#8c1818"), "base": Color("#ce2a2a"), "highlight": Color("#f06e6e")},
	{"name": "薄荷草绿", "dark": Color("#10280c"), "shadow": Color("#24641c"), "base": Color("#48a032"), "highlight": Color("#74cc58")},
	{"name": "经典纯白", "dark": Color("#202632"), "shadow": Color("#6c788e"), "base": Color("#c8d0dc"), "highlight": Color("#ffffff")},
	{"name": "粗布青蓝", "dark": Color("#0e1a38"), "shadow": Color("#1c3c7c"), "base": Color("#3268be"), "highlight": Color("#689eec")},
	{"name": "玄墨灰黑", "dark": Color("#14161c"), "shadow": Color("#2a2e3a"), "base": Color("#484e5e"), "highlight": Color("#727a8e")}
]

# 4. 裤子款式
const PANTS_STYLES = [
	{"name": "经典牛仔蓝裤", "id": "jeans"},
	{"name": "深褐耐磨工装", "id": "trousers"},
	{"name": "玄黑修身长裤", "id": "slacks"},
	{"name": "酒红工装长裤", "id": "burgundy"},
	{"name": "清爽农忙短裤", "id": "shorts"}
]

const PANTS_PALETTES = [
	{"name": "经典牛仔蓝", "dark": Color("#0a0c28"), "shadow": Color("#18225e"), "base": Color("#2c3e9a"), "highlight": Color("#506ad0")},
	{"name": "深褐耐磨",   "dark": Color("#201206"), "shadow": Color("#3e2610"), "base": Color("#6e4822"), "highlight": Color("#9a7042")},
	{"name": "玄黑工装",   "dark": Color("#0a0c10"), "shadow": Color("#161a22"), "base": Color("#28303e"), "highlight": Color("#445068")},
	{"name": "酒红工装",   "dark": Color("#1c040e"), "shadow": Color("#3e0c1e"), "base": Color("#761a38"), "highlight": Color("#aa305a")},
	{"name": "田园草绿",   "dark": Color("#0e1c0c"), "shadow": Color("#20401a"), "base": Color("#3a6e30"), "highlight": Color("#629e52")}
]

# 5. 配饰款式
const ACCESSORY_STYLES = [
	{"name": "清爽无配饰", "id": "none"},
	{"name": "文艺圆框眼镜", "id": "glasses"},
	{"name": "精致金色耳饰", "id": "earrings"},
	{"name": "温暖红棉围巾", "id": "scarf"},
	{"name": "田园草编草帽", "id": "straw_hat"}
]

# 皮革工装靴专用色彩
const BD := Color("#200e04") # 鞋底与阴影
const BS := Color("#461c0a") # 鞋身暗线
const BB := Color("#7e3812") # 皮革基础原色
const BH := Color("#b45c26") # 皮革鞋面高光

# 绘图辅助函数
static func _pset(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and x < 32 and y >= 0 and y < 32 and c.a > 0.0:
		img.set_pixel(x, y, c)

static func _pfill(img: Image, x1: int, x2: int, y: int, c: Color) -> void:
	for x in range(x1, x2 + 1):
		_pset(img, x, y, c)

# =============================================================================
# 核心帧渲染器（星露谷 3/4 俯视视角与自然体态）
# =============================================================================
static func generate_character_frame(
	skin_idx: int,
	hair_idx: int,
	hair_col_idx: int,
	shirt_idx: int,
	shirt_col_idx: int,
	pants_idx: int,
	pants_col_idx: int,
	acc_idx: int,
	dir: String = "down",
	step: int = 0,
	gender: String = "male"
) -> Image:
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	var is_left = (dir == "left")
	var render_dir = "right" if is_left else dir
	var is_female = (gender == "female")

	var skin_p = SKIN_PALETTES[skin_idx % SKIN_PALETTES.size()]
	var hair_p = HAIR_PALETTES[hair_col_idx % HAIR_PALETTES.size()]
	var shirt_p = SHIRT_PALETTES[shirt_col_idx % SHIRT_PALETTES.size()]
	var pants_p = PANTS_PALETTES[pants_col_idx % PANTS_PALETTES.size()]

	var sb: Color = skin_p["base"]
	var ss: Color = skin_p["shadow"]
	var sd: Color = skin_p["dark"]
	var blush: Color = skin_p["blush"]

	var td: Color = shirt_p["dark"]
	var ts: Color = shirt_p["shadow"]
	var tb: Color = shirt_p["base"]
	var th: Color = shirt_p["highlight"]

	var pd: Color = pants_p["dark"]
	var ps: Color = pants_p["shadow"]
	var pb: Color = pants_p["base"]
	var ph: Color = pants_p["highlight"]

	var bob = 1 if (step == 1 or step == 3) else 0

	# -------------------------------------------------------------------------
	# 3/4 俯视倾斜侧面 (RIGHT)
	# -------------------------------------------------------------------------
	if render_dir == "right":
		# 地面柔和接触阴影
		for x in range(9, 21): _pset(img, x, 29, Color(0, 0, 0, 0.35))
		for x in range(8, 22): _pset(img, x, 30, Color(0, 0, 0, 0.18))

		# 1. 远侧手臂 (身体远端，后景绘制)
		if step == 1:
			# 远臂向前摆动揮出
			_pset(img, 17, 15 + bob, ts); _pset(img, 18, 15 + bob, td)
			_pset(img, 18, 16 + bob, ts); _pset(img, 19, 16 + bob, td)
			_pset(img, 19, 17 + bob, ss); _pset(img, 20, 17 + bob, sb); _pset(img, 21, 17 + bob, sd)
			_pset(img, 19, 18 + bob, sd); _pset(img, 20, 18 + bob, sb); _pset(img, 21, 18 + bob, sd)
			_pset(img, 20, 19 + bob, sd)
		elif step == 3:
			# 远臂向后微缩
			_pset(img, 16, 16 + bob, td); _pset(img, 16, 17 + bob, sd)
		else:
			# 远臂站姿微露在身侧前方
			_pset(img, 17, 16, ts); _pset(img, 18, 16, td)
			_pset(img, 17, 17, ss); _pset(img, 18, 17, sd)
			_pset(img, 17, 18, sd)

		# 2. 裤子与立体皮靴
		var is_shorts = (pants_idx == 4 and is_female)

		if step == 0 or step == 2:
			# 站姿：前后双腿双靴错落可见
			if is_shorts:
				# 远腿短裤与露腿
				_pfill(img, 15, 17, 21, pd); _pfill(img, 15, 17, 22, pb)
				for y in range(23, 26):
					_pset(img, 15, y, ss); _pfill(img, 16, 17, y, sb); _pset(img, 18, y, sd)
				# 近腿短裤与露腿
				_pfill(img, 11, 13, 21, pd); _pfill(img, 11, 13, 22, pb)
				for y in range(23, 26):
					_pset(img, 11, y, sd); _pfill(img, 12, 13, y, sb); _pset(img, 14, y, ss)
			else:
				# 经典长裤
				for y in range(21, 26):
					_pset(img, 15, y, pd); _pfill(img, 16, 17, y, pb); _pset(img, 18, y, ps)
				for y in range(21, 26):
					_pset(img, 11, y, pd); _pfill(img, 12, 13, y, ph if y in [22, 23] else pb); _pset(img, 14, y, ps)

			# 远靴 (稍靠右上方)
			_pfill(img, 15, 19, 28, BD)
			_pset(img, 15, 27, BD); _pfill(img, 16, 18, 27, BB); _pset(img, 19, 27, BH)
			_pset(img, 15, 26, BD); _pfill(img, 16, 17, 26, BS); _pset(img, 18, 26, BD)

			# 近靴 (稍靠左近景)
			_pfill(img, 11, 15, 28, BD)
			_pset(img, 11, 27, BD); _pfill(img, 12, 14, 27, BB); _pset(img, 15, 27, BH)
			_pset(img, 11, 26, BD); _pfill(img, 12, 14, 26, BS); _pset(img, 15, 26, BD)

		elif step == 1:
			# 跨步 A: 远腿向前跨出着地，近腿向后扬起离地
			for y in range(21, 24):
				_pset(img, 15, y + bob, pd); _pfill(img, 16, 18, y + bob, pb); _pset(img, 19, y + bob, ps)
			for y in range(24, 26):
				_pset(img, 17, y, pd); _pfill(img, 18, 19, y, pb); _pset(img, 20, y, ps)
			_pfill(img, 17, 21, 28, BD)
			_pset(img, 17, 27, BD); _pfill(img, 18, 20, 27, BB); _pset(img, 21, 27, BH)
			_pset(img, 17, 26, BD); _pfill(img, 18, 19, 26, BS); _pset(img, 20, 26, BD)

			for y in range(21, 24):
				_pset(img, 11, y + bob, pd); _pfill(img, 12, 14, y + bob, pb); _pset(img, 15, y + bob, ps)
			# 后扬靴抬高 2px
			_pset(img, 8, 26, BD); _pfill(img, 9, 12, 26, BD); _pset(img, 13, 26, BS)
			_pset(img, 8, 25, BD); _pfill(img, 9, 11, 25, BB); _pset(img, 12, 25, BH); _pset(img, 13, 25, BD)
			_pset(img, 9, 24, BD); _pfill(img, 10, 11, 24, BS); _pset(img, 12, 24, BD)

		elif step == 3:
			# 跨步 B: 近腿向前大跨步，远腿向后扬起离地
			for y in range(21, 24):
				_pset(img, 13, y + bob, pd); _pfill(img, 14, 16, y + bob, pb); _pset(img, 17, y + bob, ps)
			for y in range(24, 26):
				_pset(img, 15, y, pd); _pfill(img, 16, 18, y, pb); _pset(img, 19, y, ps)
			_pfill(img, 15, 20, 28, BD)
			_pset(img, 15, 27, BD); _pfill(img, 16, 19, 27, BB); _pset(img, 20, 27, BH)
			_pset(img, 15, 26, BD); _pfill(img, 16, 18, 26, BS); _pset(img, 19, 26, BD)

			for y in range(21, 24):
				_pset(img, 11, y + bob, pd); _pfill(img, 12, 13, y + bob, pb); _pset(img, 14, y + bob, ps)
			_pset(img, 9, 26, BD); _pfill(img, 10, 13, 26, BD)
			_pset(img, 9, 25, BD); _pfill(img, 10, 12, 25, BB); _pset(img, 13, 25, BH)
			_pset(img, 10, 24, BD); _pfill(img, 11, 12, 24, BS); _pset(img, 13, 24, BD)

		# 3. 3/4 躯干与 V 领胸口
		# 腰带与金属扣 (Row 20)
		_pset(img, 11, 20 + bob, pd); _pfill(img, 12, 17, 20 + bob, pb); _pset(img, 18, 20 + bob, pd)
		_pset(img, 15, 20 + bob, Color("#fcd048"))

		# 收腰 (Rows 18..19)
		for y in range(18, 20):
			_pset(img, 11, y + bob, td); _pfill(img, 12, 14, y + bob, th); _pfill(img, 15, 17, y + bob, tb); _pset(img, 18, y + bob, td)
		# 胸前亮色高光带 (Row 17)
		_pset(img, 11, 17 + bob, td); _pfill(img, 12, 15, 17 + bob, th); _pfill(img, 16, 17, 17 + bob, tb); _pset(img, 18, 17 + bob, td)

		# 上胸与斜肩、V 领露肤 (Rows 14..16)
		_pset(img, 11, 16 + bob, td); _pfill(img, 12, 14, 16 + bob, tb); _pset(img, 15, 16 + bob, ss); _pfill(img, 16, 17, 16 + bob, tb); _pset(img, 18, 16 + bob, td)
		_pset(img, 11, 15 + bob, td); _pfill(img, 12, 13, 15 + bob, th); _pset(img, 14, 15 + bob, ss); _pfill(img, 15, 16, 15 + bob, sb); _pset(img, 17, 15 + bob, tb); _pset(img, 18, 15 + bob, td)
		_pset(img, 12, 14 + bob, td); _pset(img, 13, 14 + bob, th); _pfill(img, 14, 16, 14 + bob, ss); _pset(img, 17, 14 + bob, td)

		# 款式特性覆盖 (3/4 视角)
		if shirt_idx == 1: # 背带裤
			_pset(img, 13, 16 + bob, pb); _pset(img, 16, 16 + bob, pb)
			_pset(img, 13, 15 + bob, Color("#fcd048")); _pset(img, 16, 15 + bob, Color("#fcd048"))
		elif shirt_idx == 2: # 三粒扣衬衫
			_pset(img, 15, 17 + bob, td); _pset(img, 15, 19 + bob, td)
		elif shirt_idx == 3: # 条纹长袖
			_pfill(img, 12, 17, 18 + bob, Color("#ffffff"))
		elif shirt_idx == 4: # 马甲
			_pset(img, 11, 16 + bob, Color("#44220e")); _pset(img, 12, 16 + bob, Color("#6a3818"))
			_pset(img, 17, 16 + bob, Color("#6a3818")); _pset(img, 18, 16 + bob, Color("#44220e"))

		# 4. 近侧手臂与手掌 (前景覆盖)
		if step == 1:
			_pset(img, 10, 15 + bob, td); _pfill(img, 11, 12, 15 + bob, th); _pset(img, 13, 15 + bob, td)
			_pset(img, 9, 16 + bob, td); _pfill(img, 10, 11, 16 + bob, tb); _pset(img, 12, 16 + bob, td)
			_pset(img, 8, 17 + bob, sd); _pset(img, 9, 17 + bob, sb); _pset(img, 10, 17 + bob, sd)
			_pset(img, 7, 18 + bob, sd); _pset(img, 8, 18 + bob, sb); _pset(img, 9, 18 + bob, sd)
			_pset(img, 6, 19 + bob, sd); _pset(img, 7, 19 + bob, sb); _pset(img, 8, 19 + bob, sd)
			_pset(img, 7, 20 + bob, sd)
		elif step == 3:
			_pset(img, 12, 15 + bob, td); _pfill(img, 13, 14, 15 + bob, th); _pset(img, 15, 15 + bob, td)
			_pset(img, 13, 16 + bob, td); _pfill(img, 14, 15, 16 + bob, tb); _pset(img, 16, 16 + bob, td)
			_pset(img, 15, 17 + bob, sd); _pset(img, 16, 17 + bob, sb); _pset(img, 17, 17 + bob, sd)
			_pset(img, 16, 18 + bob, sd); _pset(img, 17, 18 + bob, sb); _pset(img, 18, 18 + bob, sd)
			_pset(img, 16, 19 + bob, sd); _pset(img, 17, 19 + bob, sd)
		else:
			for y in range(15, 18):
				_pset(img, 10, y + bob, td); _pset(img, 11, y + bob, th); _pset(img, 12, y + bob, td)
			for y in range(18, 20):
				_pset(img, 10, y + bob, sd); _pset(img, 11, y + bob, sb); _pset(img, 12, y + bob, sd)
			_pset(img, 10, 20 + bob, sd); _pset(img, 11, 20 + bob, sb); _pset(img, 12, 20 + bob, sd)
			_pset(img, 10, 21 + bob, sd); _pset(img, 11, 21 + bob, sd)

		# 5. 3/4 头部与精致五官 (圆润下巴，绝无尖锐鸟嘴)
		_pset(img, 13, 13 + bob, sd); _pfill(img, 14, 16, 13 + bob, ss); _pset(img, 17, 13 + bob, sd)
		for y in range(6, 11): _pfill(img, 11, 17, y + bob, sb)
		for y in range(5, 10): _pset(img, 10, y + bob, sd)
		_pset(img, 11, 11 + bob, sd); _pfill(img, 12, 16, 11 + bob, sb); _pset(img, 17, 11 + bob, sd)
		_pset(img, 12, 12 + bob, sd); _pfill(img, 13, 15, 12 + bob, sb); _pset(img, 16, 12 + bob, sd)

		# 额头曲线与微俏鼻尖
		_pset(img, 17, 7 + bob, sb); _pset(img, 17, 8 + bob, sb)
		_pset(img, 17, 9 + bob, sb); _pset(img, 17, 10 + bob, sb)
		_pset(img, 18, 10 + bob, ss); _pset(img, 18, 11 + bob, sd)

		# 眼睛
		_pset(img, 14, 8 + bob, Color("#24140c")); _pset(img, 15, 8 + bob, Color("#24140c"))
		_pset(img, 14, 9 + bob, Color("#181022")); _pset(img, 15, 9 + bob, Color("#181022"))
		_pset(img, 14, 10 + bob, Color("#ffffff")); _pset(img, 15, 10 + bob, Color("#3a68c4"))
		if is_female:
			_pset(img, 16, 9 + bob, Color("#3a1020"))
			_pset(img, 16, 11 + bob, blush)

		# 耳朵与侧鬓
		_pset(img, 11, 9 + bob, sd); _pset(img, 12, 9 + bob, ss)
		_pset(img, 11, 10 + bob, sd); _pset(img, 12, 10 + bob, sb)

		_draw_hair_3_4(img, hair_idx, hair_p, gender, bob)

		# 配饰 3/4
		if acc_idx == 1: # 眼镜
			_pset(img, 13, 9 + bob, Color("#1c3880")); _pset(img, 14, 9 + bob, Color("#1c3880")); _pset(img, 15, 9 + bob, Color("#1c3880"))
			_pset(img, 13, 11 + bob, Color("#1c3880")); _pset(img, 14, 11 + bob, Color("#1c3880")); _pset(img, 15, 11 + bob, Color("#1c3880"))
			_pset(img, 12, 10 + bob, Color("#1c3880")); _pset(img, 16, 10 + bob, Color("#1c3880"))
		elif acc_idx == 2: # 耳饰
			_pset(img, 11, 11 + bob, Color("#fcd048"))
		elif acc_idx == 3: # 围巾
			_pfill(img, 12, 17, 13 + bob, Color("#c82020"))
			_pfill(img, 13, 16, 14 + bob, Color("#a01414"))
			_pset(img, 12, 15 + bob, Color("#800c0c"))
		elif acc_idx == 4: # 草帽
			_pfill(img, 11, 17, 2 + bob, Color("#c89832"))
			_pfill(img, 7, 21, 3 + bob, Color("#fcd058"))
			_pfill(img, 6, 22, 4 + bob, Color("#8a6018"))

	# -------------------------------------------------------------------------
	# 正面 (DOWN) - 圆润肩颈、收腰身形、立体工装靴与自然双手
	# -------------------------------------------------------------------------
	elif render_dir == "down":
		_render_down_view(img, skin_p, hair_p, shirt_p, pants_p, gender, bob, step, hair_idx, shirt_idx, pants_idx, acc_idx)

	# -------------------------------------------------------------------------
	# 背面 (UP) - 柔和肩背光影、分立双腿与自然后背折痕
	# -------------------------------------------------------------------------
	elif render_dir == "up":
		_render_up_view(img, skin_p, hair_p, shirt_p, pants_p, gender, bob, step, hair_idx, shirt_idx, pants_idx, acc_idx)

	if is_left:
		img.flip_x()

	return img

# =============================================================================
# 正面 (DOWN) 渲染详情
# =============================================================================
static func _render_down_view(
	img: Image, skin_p, hair_p, shirt_p, pants_p, gender: String,
	bob: int, step: int, h_idx: int, s_idx: int, p_idx: int, a_idx: int
) -> void:
	var sb: Color = skin_p["base"]; var ss: Color = skin_p["shadow"]; var sd: Color = skin_p["dark"]; var blush: Color = skin_p["blush"]
	var td: Color = shirt_p["dark"]; var ts: Color = shirt_p["shadow"]; var tb: Color = shirt_p["base"]; var th: Color = shirt_p["highlight"]
	var pd: Color = pants_p["dark"]; var ps: Color = pants_p["shadow"]; var pb: Color = pants_p["base"]; var ph: Color = pants_p["highlight"]

	for x in range(8, 24): _pset(img, x, 29, Color(0, 0, 0, 0.25))
	for x in range(9, 23): _pset(img, x, 30, Color(0, 0, 0, 0.12))

	# 1. 精致立体工装皮靴与双腿行走跨步 (星露谷 1:1 外撇圆头靴与交替蹬地/高抬)
	if step == 0 or step == 2:
		# 站立：圆头工装靴向外撇开 (\ / 站姿)，皮革高光与深色耐磨厚底
		# 左靴 (向左侧外展至 x=10)
		_pset(img, 11, 26, BD); _pfill(img, 12, 13, 26, BD); _pset(img, 14, 26, BD)
		_pset(img, 11, 27, BD); _pfill(img, 12, 13, 27, BB); _pset(img, 14, 27, BD)
		_pset(img, 10, 28, BD); _pfill(img, 11, 13, 28, BB); _pset(img, 14, 28, BD)
		_pset(img, 10, 29, BD); _pfill(img, 11, 12, 29, BH); _pset(img, 13, 29, BB); _pset(img, 14, 29, BD)
		_pfill(img, 10, 14, 30, BD)
		
		# 右靴 (向右侧外展至 x=21)
		_pset(img, 17, 26, BD); _pfill(img, 18, 19, 26, BD); _pset(img, 20, 26, BD)
		_pset(img, 17, 27, BD); _pfill(img, 18, 19, 27, BB); _pset(img, 20, 27, BD)
		_pset(img, 17, 28, BD); _pfill(img, 18, 20, 28, BB); _pset(img, 21, 28, BD)
		_pset(img, 17, 29, BD); _pset(img, 18, 29, BB); _pfill(img, 19, 20, 29, BH); _pset(img, 21, 29, BD)
		_pfill(img, 17, 21, 30, BD)
		
		# 裤子站姿 (中间深色分腿中缝 x=15..16，两侧立体折痕)
		if p_idx == 4 and gender == "female": # 短裤
			_pfill(img, 11, 14, 21 + bob, pb); _pfill(img, 17, 20, 21 + bob, pb)
			_pfill(img, 11, 14, 22 + bob, pd); _pfill(img, 17, 20, 22 + bob, pd)
			for y in range(23, 26):
				_pset(img, 11, y, sd); _pfill(img, 12, 13, y, sb); _pset(img, 14, y, ss)
				_pset(img, 17, y, ss); _pfill(img, 18, 19, y, sb); _pset(img, 20, y, sd)
		else:
			_pfill(img, 12, 19, 22 + bob, pb)
			for y in range(23, 26):
				_pset(img, 11, y + bob, pd); _pfill(img, 12, 13, y + bob, pb); _pset(img, 14, y + bob, ps)
				_pset(img, 15, y + bob, pd); _pset(img, 16, y + bob, ps)
				_pfill(img, 17, 18, y + bob, pb); _pset(img, 19, y + bob, ps); _pset(img, 20, y + bob, pd)

	elif step == 1:
		# Step 1: 左腿前踏踩实 (y=30)，右腿屈膝抬起离地 (y=25..27)
		_pset(img, 10, 28, BD); _pfill(img, 11, 13, 28, BB); _pset(img, 14, 28, BD)
		_pset(img, 10, 29, BD); _pfill(img, 11, 12, 29, BH); _pset(img, 13, 29, BB); _pset(img, 14, 29, BD)
		_pfill(img, 10, 14, 30, BD)
		for y in range(23, 26):
			_pset(img, 11, y, pd); _pfill(img, 12, 13, y, pb); _pset(img, 14, y, pd)
			
		# 右靴明显抬起离地悬空
		_pset(img, 17, 25, BD); _pfill(img, 18, 19, 25, BB); _pset(img, 20, 25, BD)
		_pset(img, 17, 26, BD); _pfill(img, 18, 19, 26, BH); _pset(img, 20, 26, BD)
		_pfill(img, 17, 20, 27, BD)
		for y in range(23, 25):
			_pset(img, 16, y, pd); _pfill(img, 17, 18, y, pb); _pset(img, 19, y, pd)

	elif step == 3:
		# Step 3: 右腿前踏踩实 (y=30)，左腿屈膝抬起离地 (y=25..27)
		_pset(img, 11, 25, BD); _pfill(img, 12, 13, 25, BB); _pset(img, 14, 25, BD)
		_pset(img, 11, 26, BD); _pfill(img, 12, 13, 26, BH); _pset(img, 14, 26, BD)
		_pfill(img, 11, 14, 27, BD)
		for y in range(23, 25):
			_pset(img, 12, y, pd); _pfill(img, 13, 14, y, pb); _pset(img, 15, y, pd)
			
		_pset(img, 17, 28, BD); _pfill(img, 18, 20, 28, BB); _pset(img, 21, 28, BD)
		_pset(img, 17, 29, BD); _pset(img, 18, 29, BB); _pfill(img, 19, 20, 29, BH); _pset(img, 21, 29, BD)
		_pfill(img, 17, 21, 30, BD)
		for y in range(23, 26):
			_pset(img, 16, y, pd); _pfill(img, 17, 18, y, pb); _pset(img, 20, y, pd)

	# 2. 上衣与 V 领胸口与弧形下摆
	# Row 21: 深色下摆阴影
	_pset(img, 12, 21 + bob, ts); _pfill(img, 13, 18, 21 + bob, ts); _pset(img, 19, 21 + bob, ts)
	# Row 20: 弧形亮色高光带
	_pset(img, 11, 20 + bob, td); _pset(img, 12, 20 + bob, tb); _pfill(img, 13, 18, 20 + bob, th); _pset(img, 19, 20 + bob, tb); _pset(img, 20, 20 + bob, td)
	# Row 19: 收腰两侧高光
	_pset(img, 10, 19 + bob, td); _pset(img, 11, 19 + bob, ts); _pset(img, 12, 19 + bob, th); _pfill(img, 13, 18, 19 + bob, tb); _pset(img, 19, 19 + bob, th); _pset(img, 20, 19 + bob, ts); _pset(img, 21, 19 + bob, td)
	# Row 18: 主躯干
	_pset(img, 10, 18 + bob, td); _pset(img, 11, 18 + bob, tb); _pfill(img, 12, 19, 18 + bob, tb); _pset(img, 20, 18 + bob, tb); _pset(img, 21, 18 + bob, td)
	# Row 17: 上胸
	_pset(img, 10, 17 + bob, td); _pfill(img, 11, 12, 17 + bob, ts); _pfill(img, 13, 14, 17 + bob, tb); _pset(img, 15, 17 + bob, td); _pset(img, 16, 17 + bob, ts); _pfill(img, 17, 18, 17 + bob, tb); _pfill(img, 19, 20, 17 + bob, ts); _pset(img, 21, 17 + bob, td)
	# Row 16: 斜肩与 V 领胸前露肤
	_pset(img, 11, 16 + bob, td); _pfill(img, 12, 14, 16 + bob, tb); _pset(img, 15, 16 + bob, sb); _pset(img, 16, 16 + bob, td); _pfill(img, 17, 19, 16 + bob, tb); _pset(img, 20, 16 + bob, td)
	# Row 15: 肩部收口
	_pset(img, 11, 15 + bob, td); _pfill(img, 12, 13, 15 + bob, tb); _pfill(img, 14, 17, 15 + bob, td); _pfill(img, 18, 19, 15 + bob, tb); _pset(img, 20, 15 + bob, td)
	# Row 14: 脖颈阴影连接
	_pfill(img, 14, 17, 14 + bob, ss)

	# 服装款式细节覆盖
	if s_idx == 1: # 背带裤
		for y in range(16, 21): _pset(img, 13, y + bob, pb); _pset(img, 18, y + bob, pb)
		for y in range(18, 21): _pfill(img, 14, 17, y + bob, pb)
		_pset(img, 13, 16 + bob, Color("#fcd048")); _pset(img, 18, 16 + bob, Color("#fcd048"))
	elif s_idx == 2: # 三粒扣衬衫
		_pset(img, 15, 16 + bob, td); _pset(img, 15, 18 + bob, td); _pset(img, 15, 20 + bob, td)
	elif s_idx == 3: # 条纹长袖
		_pfill(img, 12, 19, 16 + bob, Color("#ffffff")); _pfill(img, 12, 19, 18 + bob, Color("#ffffff"))
	elif s_idx == 4: # 马甲
		for y in range(15, 20):
			_pset(img, 11, y + bob, Color("#361c0c")); _pset(img, 12, y + bob, Color("#603416"))
			_pset(img, 19, y + bob, Color("#603416")); _pset(img, 20, y + bob, Color("#361c0c"))

	# 3. 双手与手臂 (星露谷 1:1：2px 宽饱满肤色，清清楚楚垂在腰胯两侧)
	if step == 0 or step == 2:
		# 站立：双手垂于身侧
		# 左手
		_pset(img, 9, 20 + bob, sd); _pset(img, 10, 20 + bob, sb)
		_pset(img, 8, 21 + bob, sd); _pfill(img, 9, 10, 21 + bob, sb); _pset(img, 11, 21 + bob, ss)
		_pset(img, 8, 22 + bob, sd); _pfill(img, 9, 10, 22 + bob, sb); _pset(img, 11, 22 + bob, sd)
		_pfill(img, 9, 10, 23 + bob, sd)
		# 右手
		_pset(img, 21, 20 + bob, sb); _pset(img, 22, 20 + bob, sd)
		_pset(img, 20, 21 + bob, ss); _pfill(img, 21, 22, 21 + bob, sb); _pset(img, 23, 21 + bob, sd)
		_pset(img, 20, 22 + bob, sd); _pfill(img, 21, 22, 22 + bob, sb); _pset(img, 23, 22 + bob, sd)
		_pfill(img, 21, 22, 23 + bob, sd)

	elif step == 1:
		# Step 1: 右手向前挥出 (伸展至身前侧腹)，左手向后抬起收起
		_pset(img, 8, 19 + bob, sd); _pfill(img, 9, 10, 19 + bob, sb); _pset(img, 11, 19 + bob, sd)
		_pset(img, 8, 20 + bob, sd); _pfill(img, 9, 10, 20 + bob, sb); _pset(img, 11, 20 + bob, sd)
		_pfill(img, 9, 10, 21 + bob, sd)
		
		_pset(img, 21, 21 + bob, sb); _pset(img, 22, 21 + bob, sd)
		_pset(img, 20, 22 + bob, sd); _pfill(img, 21, 22, 22 + bob, sb); _pset(img, 23, 22 + bob, sd)
		_pset(img, 20, 23 + bob, sd); _pfill(img, 21, 22, 23 + bob, sb); _pset(img, 23, 23 + bob, sd)
		_pfill(img, 21, 22, 24 + bob, sd)

	elif step == 3:
		# Step 3: 左手向前挥出，右手向后抬起收起
		_pset(img, 9, 21 + bob, sd); _pset(img, 10, 21 + bob, sb)
		_pset(img, 8, 22 + bob, sd); _pfill(img, 9, 10, 22 + bob, sb); _pset(img, 11, 22 + bob, sd)
		_pset(img, 8, 23 + bob, sd); _pfill(img, 9, 10, 23 + bob, sb); _pset(img, 11, 23 + bob, sd)
		_pfill(img, 9, 10, 24 + bob, sd)
		
		_pset(img, 21, 19 + bob, sd); _pfill(img, 22, 23, 19 + bob, sb)
		_pset(img, 21, 20 + bob, sd); _pfill(img, 22, 23, 20 + bob, sb)
		_pfill(img, 22, 23, 21 + bob, sd)

	# 4. 星露谷 1:1 五官与脸颊 (2px 宽立体眼睛 + 粗眉 + 饱满下巴)
	_pset(img, 12, 13 + bob, sd); _pfill(img, 13, 18, 13 + bob, sb); _pset(img, 19, 13 + bob, sd)
	_pset(img, 11, 12 + bob, sd); _pfill(img, 12, 19, 12 + bob, sb); _pset(img, 20, 12 + bob, sd)
	_pset(img, 10, 11 + bob, sd); _pfill(img, 11, 20, 11 + bob, sb); _pset(img, 21, 11 + bob, sd)
	for y in range(8, 11):
		_pset(img, 10, y + bob, sd); _pfill(img, 11, 20, y + bob, sb); _pset(img, 21, y + bob, sd)
	for y in range(5, 8):
		_pfill(img, 11, 20, y + bob, sb)

	# 眉毛 (Row 8..9)
	_pfill(img, 12, 14, 8 + bob, Color("#936060"))
	_pfill(img, 17, 19, 8 + bob, Color("#936060"))
	_pfill(img, 12, 13, 9 + bob, Color("#0f0a08"))
	_pfill(img, 18, 19, 9 + bob, Color("#0f0a08"))

	# 眼睛 (Row 10: 瞳孔与角膜阴影; Row 11: 亮白高光反光点与深色瞳孔)
	_pset(img, 12, 10 + bob, Color("#bea8a8")); _pset(img, 13, 10 + bob, Color("#0f0a08"))
	_pset(img, 18, 10 + bob, Color("#0f0a08")); _pset(img, 19, 10 + bob, Color("#bea8a8"))
	_pset(img, 12, 11 + bob, Color("#fffdfc")); _pset(img, 13, 11 + bob, Color("#0f0a08"))
	_pset(img, 18, 11 + bob, Color("#0f0a08")); _pset(img, 19, 11 + bob, Color("#fffdfc"))

	# 耳朵
	_pset(img, 10, 11 + bob, sd); _pset(img, 21, 11 + bob, sd)

	if gender == "female":
		_pset(img, 11, 12 + bob, blush); _pset(img, 20, 12 + bob, blush)
		_pset(img, 15, 12 + bob, Color("#c05c54")); _pset(img, 16, 12 + bob, Color("#c05c54"))
	else:
		_pset(img, 15, 12 + bob, Color("#b05a48")); _pset(img, 16, 12 + bob, Color("#b05a48"))

	_draw_hair_front(img, h_idx, hair_p, gender, bob)

	# 6. 配饰正面
	if a_idx == 1: # 文艺圆框眼镜
		for x in [11, 12, 13, 18, 19, 20]:
			_pset(img, x, 9 + bob, Color("#1c3880")); _pset(img, x, 11 + bob, Color("#1c3880"))
		_pset(img, 10, 10 + bob, Color("#1c3880")); _pset(img, 14, 10 + bob, Color("#1c3880"))
		_pset(img, 17, 10 + bob, Color("#1c3880")); _pset(img, 21, 10 + bob, Color("#1c3880"))
		_pset(img, 15, 10 + bob, Color("#1c3880")); _pset(img, 16, 10 + bob, Color("#1c3880"))
	elif a_idx == 2: # 金色耳饰
		_pset(img, 8, 11 + bob, Color("#fcd048")); _pset(img, 23, 11 + bob, Color("#fcd048"))
	elif a_idx == 3: # 红色棉围巾
		_pfill(img, 11, 20, 13 + bob, Color("#c82020")); _pfill(img, 12, 19, 14 + bob, Color("#a01414"))
		_pset(img, 13, 15 + bob, Color("#800c0c")); _pset(img, 13, 16 + bob, Color("#800c0c"))
	elif a_idx == 4: # 草帽
		_pfill(img, 12, 19, 1 + bob, Color("#fcd048"))
		_pfill(img, 10, 21, 2 + bob, Color("#c89830"))
		_pfill(img, 4, 27, 3 + bob, Color("#fcd048"))
		_pfill(img, 3, 28, 4 + bob, Color("#8a6018"))

# =============================================================================
# 背面 (UP) 渲染详情
# =============================================================================
static func _render_up_view(
	img: Image, skin_p, hair_p, shirt_p, pants_p, gender: String,
	bob: int, step: int, h_idx: int, s_idx: int, p_idx: int, a_idx: int
) -> void:
	var sb: Color = skin_p["base"]; var sd: Color = skin_p["dark"]
	var td: Color = shirt_p["dark"]; var tb: Color = shirt_p["base"]; var th: Color = shirt_p["highlight"]; var ts: Color = shirt_p["shadow"]
	var pd: Color = pants_p["dark"]; var pb: Color = pants_p["base"]; var ps: Color = pants_p["shadow"]

	for x in range(8, 24): _pset(img, x, 29, Color(0, 0, 0, 0.25))
	for x in range(9, 23): _pset(img, x, 30, Color(0, 0, 0, 0.12))

	# 1. 背面鞋靴与步态 (外撇站姿与后踢露鞋底)
	if step == 0 or step == 2:
		# 站立：两靴外撇 (/ \)
		_pfill(img, 11, 14, 26, BD)
		_pset(img, 10, 27, BD); _pfill(img, 11, 13, 27, BB); _pset(img, 14, 27, BS)
		_pset(img, 10, 28, BD); _pfill(img, 11, 14, 28, BD)
		
		_pfill(img, 17, 20, 26, BD)
		_pset(img, 17, 27, BS); _pfill(img, 18, 20, 27, BB); _pset(img, 21, 27, BD)
		_pfill(img, 17, 20, 28, BD); _pset(img, 21, 28, BD)
		
		for y in range(21, 26):
			_pset(img, 11, y, pd); _pfill(img, 12, 14, y, pb); _pset(img, 15, y, pd)
			_pset(img, 16, y, pd); _pfill(img, 17, 19, y, pb); _pset(img, 20, y, pd)

	elif step == 1:
		# Step 1: 左脚向上蹬步稳踏，右脚向后扬起屈膝踢步 (完全展现鞋跟与鞋底！)
		_pset(img, 10, 27, BD); _pfill(img, 11, 14, 27, BB); _pset(img, 10, 28, BD); _pfill(img, 11, 14, 28, BD)
		for y in range(22, 27):
			_pset(img, 11, y + bob, pd); _pfill(img, 12, 14, y + bob, pb); _pset(img, 15, y + bob, pd)
			
		# 右脚后踢高抬，清晰展现抬高鞋底
		_pfill(img, 17, 20, 24, BD)
		_pset(img, 17, 25, BD); _pfill(img, 18, 19, 25, BB); _pset(img, 20, 25, BD)
		_pfill(img, 17, 20, 26, BD)
		for y in range(21, 24):
			_pset(img, 16, y + bob, pd); _pfill(img, 17, 19, y + bob, pb); _pset(img, 20, y + bob, pd)

	elif step == 3:
		# Step 3: 右脚向上蹬步稳踏，左脚向后扬起屈膝踢步
		_pfill(img, 11, 14, 24, BD)
		_pset(img, 11, 25, BD); _pfill(img, 12, 13, 25, BB); _pset(img, 14, 25, BD)
		_pfill(img, 11, 14, 26, BD)
		for y in range(21, 24):
			_pset(img, 11, y + bob, pd); _pfill(img, 12, 14, y + bob, pb); _pset(img, 15, y + bob, pd)
			
		_pset(img, 17, 27, BS); _pfill(img, 18, 20, 27, BB); _pset(img, 21, 27, BD)
		_pfill(img, 17, 20, 28, BD); _pset(img, 21, 28, BD)
		for y in range(22, 27):
			_pset(img, 16, y + bob, pd); _pfill(img, 17, 19, y + bob, pb); _pset(img, 20, y + bob, pd)

	# 2. 裤腰与背面上衣 (收腰设计)
	_pset(img, 11, 20 + bob, pd); _pfill(img, 12, 19, 20 + bob, pb); _pset(img, 20, 20 + bob, pd)
	for y in range(17, 20):
		_pset(img, 11, y + bob, td); _pfill(img, 12, 19, y + bob, tb); _pset(img, 20, y + bob, td)
	
	_pset(img, 10, 15 + bob, td); _pfill(img, 11, 13, 15 + bob, th); _pfill(img, 14, 17, 15 + bob, tb); _pfill(img, 18, 20, 15 + bob, th); _pset(img, 21, 15 + bob, td)
	_pset(img, 11, 14 + bob, td); _pfill(img, 12, 19, 14 + bob, tb); _pset(img, 20, 14 + bob, td)
	_pfill(img, 13, 18, 13 + bob, td)

	# 3. 短袖袖管与背面大幅摆臂 (还原星露谷实机：摆出侧前方的大面积肤色小臂与手背)
	_pset(img, 9, 15 + bob, td); _pset(img, 10, 15 + bob, th)
	_pset(img, 9, 16 + bob, td); _pset(img, 10, 16 + bob, th)
	_pset(img, 21, 15 + bob, tb); _pset(img, 22, 15 + bob, td)
	_pset(img, 21, 16 + bob, tb); _pset(img, 22, 16 + bob, td)

	if step == 0 or step == 2:
		# 站立：双手垂于身侧，两边清晰露出明亮肤色
		for y in range(17, 21):
			_pset(img, 8, y + bob, sd); _pfill(img, 9, 10, y + bob, sb)
		_pset(img, 9, 21 + bob, sd); _pset(img, 10, 21 + bob, sd)
		for y in range(17, 21):
			_pfill(img, 21, 22, y + bob, sb); _pset(img, 23, y + bob, sd)
		_pset(img, 21, 21 + bob, sd); _pset(img, 22, 21 + bob, sd)

	elif step == 1:
		# Step 1: 右臂向前挥出 (大幅探出身侧，形成极度醒目的亮肤色手腕手背！)，左臂微收
		for y in range(17, 19):
			_pset(img, 8, y + bob, sd); _pfill(img, 9, 10, y + bob, sb)
		_pfill(img, 8, 10, 19 + bob, sd)
		
		# 右臂向前挥出
		_pfill(img, 21, 23, 16 + bob, sb); _pset(img, 24, 16 + bob, sd)
		_pfill(img, 21, 23, 17 + bob, sb); _pset(img, 24, 17 + bob, sd)
		_pfill(img, 22, 23, 18 + bob, sb); _pset(img, 24, 18 + bob, sd)
		_pfill(img, 22, 24, 19 + bob, sd)

	elif step == 3:
		# Step 3: 左臂向前挥出 (大幅探出身侧，形成极度醒目的亮肤色手腕手背！)，右臂微收
		_pset(img, 7, 16 + bob, sd); _pfill(img, 8, 10, 16 + bob, sb)
		_pset(img, 7, 17 + bob, sd); _pfill(img, 8, 10, 17 + bob, sb)
		_pset(img, 7, 18 + bob, sd); _pfill(img, 8, 9, 18 + bob, sb)
		_pfill(img, 7, 9, 19 + bob, sd)
		
		for y in range(17, 19):
			_pfill(img, 21, 22, y + bob, sb); _pset(img, 23, y + bob, sd)
		_pfill(img, 21, 23, 19 + bob, sd)

	_draw_hair_back(img, h_idx, hair_p, gender, bob)

# =============================================================================
# 发型渲染：3/4 视角 (立体饱满包裹感)
# =============================================================================
static func _draw_hair_3_4(img: Image, h_idx: int, p: Dictionary, gender: String, bob: int) -> void:
	var hd = p["dark"]; var hs = p["shadow"]; var hb = p["base"]; var hh = p["highlight"]
	if gender == "female":
		match h_idx % 5:
			0: # 波波头 3/4
				_pfill(img, 11, 17, 3 + bob, hd)
				_pset(img, 9, 4 + bob, hd); _pfill(img, 10, 17, 4 + bob, hb); _pset(img, 18, 4 + bob, hd)
				for y in range(5, 8):
					_pset(img, 8, y + bob, hd); _pfill(img, 9, 17, y + bob, hh if y == 5 else hb); _pset(img, 18, y + bob, hd)
				_pfill(img, 13, 17, 7 + bob, hh); _pset(img, 17, 8 + bob, hb); _pset(img, 17, 9 + bob, hd)
				for y in range(8, 12):
					_pset(img, 8, y + bob, hd); _pset(img, 9, y + bob, hb); _pset(img, 10, y + bob, hs)
				_pset(img, 9, 12 + bob, hd); _pset(img, 10, 12 + bob, hd)
			1: # 双马尾 3/4
				_pfill(img, 11, 17, 3 + bob, hd)
				_pset(img, 9, 4 + bob, hd); _pfill(img, 10, 17, 4 + bob, hh); _pset(img, 18, 4 + bob, hd)
				for y in range(5, 7): _pset(img, 9, y + bob, hd); _pfill(img, 10, 17, y + bob, hb); _pset(img, 18, y + bob, hd)
				_pfill(img, 13, 16, 7 + bob, hb); _pset(img, 16, 8 + bob, hb); _pset(img, 16, 9 + bob, hd)
				_pset(img, 7, 6 + bob, Color("#fcd048")); _pset(img, 8, 6 + bob, Color("#fcd048"))
				for y in range(7, 12):
					_pset(img, 6, y + bob, hd); _pset(img, 7, y + bob, hb); _pset(img, 8, y + bob, hd)
				_pset(img, 7, 12 + bob, hd)
			2: # 大丸子 3/4
				_pfill(img, 13, 16, 1 + bob, hd); _pfill(img, 13, 16, 2 + bob, hb); _pfill(img, 13, 16, 3 + bob, Color("#fcd048"))
				_pfill(img, 11, 17, 4 + bob, hd)
				for y in range(5, 8): _pset(img, 9, y + bob, hd); _pfill(img, 10, 17, y + bob, hb); _pset(img, 18, y + bob, hd)
				_pfill(img, 13, 17, 7 + bob, hh); _pset(img, 17, 8 + bob, hb); _pset(img, 17, 9 + bob, hd)
			3: # 披肩长卷发 3/4
				_pfill(img, 11, 17, 3 + bob, hd)
				_pset(img, 9, 4 + bob, hd); _pfill(img, 10, 17, 4 + bob, hh); _pset(img, 18, 4 + bob, hd)
				for y in range(5, 8): _pset(img, 8, y + bob, hd); _pfill(img, 9, 17, y + bob, hb); _pset(img, 18, y + bob, hd)
				_pfill(img, 13, 17, 7 + bob, hh); _pset(img, 17, 8 + bob, hb); _pset(img, 17, 9 + bob, hd)
				for y in range(8, 18):
					var wave = 1 if ((y / 2) % 2 == 0) else 0
					_pset(img, 7 + wave, y + bob, hd); _pset(img, 8 + wave, y + bob, hb); _pset(img, 9 + wave, y + bob, hs)
				_pset(img, 8, 18 + bob, hd)
			4: # 报童帽 3/4
				var cd = Color("#381a08"); var cs = Color("#6c3614"); var cb = Color("#a65824"); var ch = Color("#d8823c")
				_pfill(img, 11, 17, 2 + bob, cd)
				_pset(img, 9, 3 + bob, cd); _pfill(img, 10, 18, 3 + bob, ch); _pset(img, 19, 3 + bob, cd)
				_pfill(img, 8, 20, 4 + bob, cb)
				_pfill(img, 7, 21, 5 + bob, cs)
				for y in range(6, 12): _pset(img, 8, y + bob, hd); _pset(img, 9, y + bob, hb)
	else:
		match h_idx % 5:
			0: # 碎发刺猬头
				_pset(img, 12, 1 + bob, hd); _pset(img, 14, 1 + bob, hd); _pset(img, 16, 1 + bob, hd)
				_pfill(img, 11, 16, 2 + bob, hd)
				_pset(img, 10, 3 + bob, hd); _pfill(img, 11, 16, 3 + bob, hh); _pset(img, 17, 3 + bob, hd)
				_pset(img, 9, 4 + bob, hd); _pfill(img, 10, 17, 4 + bob, hb); _pset(img, 18, 4 + bob, hd)
				for y in range(5, 8): _pset(img, 9, y + bob, hd); _pfill(img, 10, 17, y + bob, hb); _pset(img, 18, y + bob, hd)
				_pfill(img, 13, 17, 7 + bob, hh); _pset(img, 17, 8 + bob, hb); _pset(img, 17, 9 + bob, hd)
				for y in range(8, 11): _pset(img, 9, y + bob, hd); _pset(img, 10, y + bob, hb); _pset(img, 11, y + bob, hd)
				_pset(img, 10, 11 + bob, hd)
			1: # 侧分微卷
				_pfill(img, 11, 17, 3 + bob, hd)
				_pset(img, 10, 4 + bob, hd); _pfill(img, 11, 16, 4 + bob, hh); _pset(img, 17, 4 + bob, hd)
				for y in range(5, 7): _pset(img, 9, y + bob, hd); _pfill(img, 10, 17, y + bob, hb); _pset(img, 18, y + bob, hd)
				_pfill(img, 13, 17, 7 + bob, hh); _pset(img, 17, 8 + bob, hd)
				for y in range(8, 10): _pset(img, 9, y + bob, hd); _pset(img, 10, y + bob, hb)
			2: # 潇洒平头
				_pfill(img, 12, 16, 3 + bob, hd)
				_pset(img, 10, 4 + bob, hd); _pfill(img, 11, 16, 4 + bob, hb); _pset(img, 17, 4 + bob, hd)
				for y in range(5, 7): _pset(img, 9, y + bob, hd); _pfill(img, 10, 17, y + bob, hb); _pset(img, 18, y + bob, hd)
				_pfill(img, 13, 17, 7 + bob, hb)
			3: # 中分蓬蓬发
				_pfill(img, 11, 17, 3 + bob, hd)
				_pset(img, 10, 4 + bob, hd); _pfill(img, 11, 16, 4 + bob, hh); _pset(img, 17, 4 + bob, hd)
				for y in range(5, 7): _pset(img, 9, y + bob, hd); _pfill(img, 10, 17, y + bob, hb); _pset(img, 18, y + bob, hd)
				_pfill(img, 12, 15, 7 + bob, hh); _pset(img, 16, 7 + bob, hd); _pset(img, 17, 7 + bob, hb)
			4: # 草帽发
				var sd_hat = Color("#4a3006"); var sb_hat = Color("#c89832"); var sh_hat = Color("#fcd058")
				_pfill(img, 12, 16, 2 + bob, sd_hat)
				_pset(img, 10, 3 + bob, sd_hat); _pfill(img, 11, 17, 3 + bob, sh_hat); _pset(img, 18, 3 + bob, sd_hat)
				_pfill(img, 10, 18, 4 + bob, Color("#d42c2c"))
				_pfill(img, 6, 22, 5 + bob, sh_hat); _pfill(img, 6, 22, 6 + bob, sd_hat)
				_pfill(img, 12, 16, 7 + bob, hb); _pset(img, 16, 8 + bob, hd)

# =============================================================================
# 发型渲染：正面
# =============================================================================
static func _draw_hair_front(img: Image, h_idx: int, p: Dictionary, gender: String, bob: int) -> void:
	var hd = p["dark"]; var hs = p["shadow"]; var hb = p["base"]; var hh = p["highlight"]
	if gender == "female":
		match h_idx % 5:
			0: # 波波头
				_pfill(img, 12, 19, 3 + bob, hd)
				_pset(img, 10, 4 + bob, hd); _pfill(img, 11, 13, 4 + bob, hb); _pfill(img, 14, 17, 4 + bob, hh); _pfill(img, 18, 20, 4 + bob, hb); _pset(img, 21, 4 + bob, hd)
				_pset(img, 9, 5 + bob, hd); _pfill(img, 10, 12, 5 + bob, hb); _pfill(img, 13, 18, 5 + bob, hh); _pfill(img, 19, 21, 5 + bob, hb); _pset(img, 22, 5 + bob, hd)
				for y in range(6, 8): _pset(img, 8, y + bob, hd); _pfill(img, 9, 22, y + bob, hb); _pset(img, 23, y + bob, hd)
				_pfill(img, 9, 13, 7 + bob, hb); _pset(img, 13, 8 + bob, hb); _pset(img, 13, 9 + bob, hd)
				_pfill(img, 14, 17, 7 + bob, hh); _pset(img, 15, 8 + bob, hb)
				_pfill(img, 18, 22, 7 + bob, hb); _pset(img, 18, 8 + bob, hb); _pset(img, 18, 9 + bob, hd)
				for y in range(8, 11):
					_pset(img, 8, y + bob, hd); _pset(img, 9, y + bob, hb); _pset(img, 10, y + bob, hs)
					_pset(img, 21, y + bob, hs); _pset(img, 22, y + bob, hb); _pset(img, 23, y + bob, hd)
				_pset(img, 9, 11 + bob, hd); _pset(img, 10, 11 + bob, hb); _pset(img, 21, 11 + bob, hb); _pset(img, 22, 11 + bob, hd)
				_pset(img, 10, 12 + bob, hd); _pset(img, 21, 12 + bob, hd)
			1: # 双马尾
				_pfill(img, 12, 19, 3 + bob, hd)
				_pset(img, 10, 4 + bob, hd); _pfill(img, 11, 20, 4 + bob, hb); _pset(img, 21, 4 + bob, hd)
				_pset(img, 9, 5 + bob, hd); _pfill(img, 10, 21, 5 + bob, hh); _pset(img, 22, 5 + bob, hd)
				_pfill(img, 9, 22, 6 + bob, hb)
				_pset(img, 10, 7 + bob, hb); _pset(img, 13, 7 + bob, hb); _pset(img, 14, 7 + bob, hd); _pset(img, 17, 7 + bob, hd); _pset(img, 18, 7 + bob, hb); _pset(img, 21, 7 + bob, hb)
				_pset(img, 7, 6 + bob, Color("#fcd048")); _pset(img, 8, 6 + bob, Color("#fcd048"))
				_pset(img, 23, 6 + bob, Color("#fcd048")); _pset(img, 24, 6 + bob, Color("#fcd048"))
				for y in range(7, 11):
					_pset(img, 5, y + bob, hd); _pset(img, 6, y + bob, hb); _pset(img, 7, y + bob, hh); _pset(img, 8, y + bob, hd)
					_pset(img, 23, y + bob, hd); _pset(img, 24, y + bob, hh); _pset(img, 25, y + bob, hb); _pset(img, 26, y + bob, hd)
				_pset(img, 6, 11 + bob, hd); _pset(img, 7, 11 + bob, hb); _pset(img, 8, 11 + bob, hd)
				_pset(img, 7, 12 + bob, hd); _pset(img, 23, 11 + bob, hd); _pset(img, 24, 11 + bob, hb); _pset(img, 25, 11 + bob, hd); _pset(img, 24, 12 + bob, hd)
			2: # 大丸子
				_pfill(img, 14, 17, 1 + bob, hd)
				_pset(img, 13, 2 + bob, hd); _pfill(img, 14, 15, 2 + bob, hh); _pfill(img, 16, 17, 2 + bob, hb); _pset(img, 18, 2 + bob, hd)
				_pfill(img, 14, 17, 3 + bob, hd); _pfill(img, 13, 18, 4 + bob, Color("#fcd048"))
				_pfill(img, 10, 21, 5 + bob, hb); _pset(img, 9, 5 + bob, hd); _pset(img, 22, 5 + bob, hd)
				_pfill(img, 9, 22, 6 + bob, hb); _pset(img, 8, 6 + bob, hd); _pset(img, 23, 6 + bob, hd)
				_pset(img, 10, 7 + bob, hb); _pset(img, 13, 7 + bob, hb); _pset(img, 18, 7 + bob, hb); _pset(img, 21, 7 + bob, hb)
				for y in range(8, 11): _pset(img, 8, y + bob, hd); _pset(img, 9, y + bob, hb); _pset(img, 22, y + bob, hb); _pset(img, 23, y + bob, hd)
				_pset(img, 9, 11 + bob, hd); _pset(img, 22, 11 + bob, hd)
			3: # 披肩长卷发
				_pfill(img, 12, 19, 3 + bob, hd)
				_pset(img, 10, 4 + bob, hd); _pfill(img, 11, 20, 4 + bob, hh); _pset(img, 21, 4 + bob, hd)
				_pset(img, 9, 5 + bob, hd); _pfill(img, 10, 21, 5 + bob, hb); _pset(img, 22, 5 + bob, hd)
				_pfill(img, 9, 22, 6 + bob, hb)
				_pfill(img, 11, 15, 7 + bob, hb); _pset(img, 15, 8 + bob, hb); _pset(img, 15, 9 + bob, hd)
				for y in range(7, 18):
					var wave = 1 if ((y / 2) % 2 == 0) else 0
					var lx = 7 + wave; var rx = 24 - wave
					_pset(img, lx - 1, y + bob, hd); _pset(img, lx, y + bob, hh if wave == 1 else hb); _pset(img, lx + 1, y + bob, hs)
					_pset(img, rx - 1, y + bob, hs); _pset(img, rx, y + bob, hh if wave == 0 else hb); _pset(img, rx + 1, y + bob, hd)
				_pset(img, 7, 18 + bob, hd); _pset(img, 8, 18 + bob, hb); _pset(img, 9, 18 + bob, hd); _pset(img, 8, 19 + bob, hd)
				_pset(img, 22, 18 + bob, hd); _pset(img, 23, 18 + bob, hb); _pset(img, 24, 18 + bob, hd); _pset(img, 23, 19 + bob, hd)
			4: # 报童帽
				var cd = Color("#381a08"); var cs = Color("#6c3614"); var cb = Color("#a65824"); var ch = Color("#d8823c")
				_pfill(img, 12, 19, 2 + bob, cd)
				_pset(img, 10, 3 + bob, cd); _pfill(img, 11, 20, 3 + bob, ch); _pset(img, 21, 3 + bob, cd)
				_pset(img, 9, 4 + bob, cd); _pfill(img, 10, 21, 4 + bob, cb); _pset(img, 22, 4 + bob, cd)
				_pset(img, 7, 5 + bob, cd); _pfill(img, 8, 23, 5 + bob, ch); _pset(img, 24, 5 + bob, cd)
				_pfill(img, 7, 24, 6 + bob, cs)
				for y in range(7, 14): _pset(img, 8, y + bob, hd); _pset(img, 9, y + bob, hb); _pset(img, 22, y + bob, hb); _pset(img, 23, y + bob, hd)
				_pset(img, 9, 14 + bob, hd); _pset(img, 22, 14 + bob, hd)
				_pset(img, 13, 7 + bob, hb); _pset(img, 14, 7 + bob, hb); _pset(img, 14, 8 + bob, hd)
	else:
		match h_idx % 5:
			0: # 碎发刺猬头
				_pset(img, 13, 2 + bob, hd); _pset(img, 15, 2 + bob, hd); _pset(img, 16, 2 + bob, hd); _pset(img, 18, 2 + bob, hd)
				_pset(img, 13, 3 + bob, hh); _pfill(img, 14, 17, 3 + bob, hb); _pset(img, 18, 3 + bob, hh)
				_pset(img, 10, 4 + bob, hd); _pfill(img, 11, 20, 4 + bob, hb); _pset(img, 21, 4 + bob, hd)
				_pset(img, 9, 5 + bob, hd); _pfill(img, 10, 21, 5 + bob, hh); _pset(img, 22, 5 + bob, hd)
				_pfill(img, 9, 22, 6 + bob, hb)
				_pset(img, 11, 7 + bob, hb); _pset(img, 12, 7 + bob, hb); _pset(img, 12, 8 + bob, hd)
				_pset(img, 15, 7 + bob, hh); _pset(img, 16, 7 + bob, hb); _pset(img, 16, 8 + bob, hd)
				_pset(img, 19, 7 + bob, hb); _pset(img, 20, 7 + bob, hb); _pset(img, 20, 8 + bob, hd)
				_pset(img, 8, 7 + bob, hd); _pset(img, 9, 7 + bob, hb); _pset(img, 22, 7 + bob, hb); _pset(img, 23, 7 + bob, hd)
				_pset(img, 8, 8 + bob, hd); _pset(img, 9, 8 + bob, hs); _pset(img, 22, 8 + bob, hs); _pset(img, 23, 8 + bob, hd)
				_pset(img, 9, 9 + bob, hd); _pset(img, 22, 9 + bob, hd)
			1: # 侧分微卷
				_pfill(img, 12, 19, 3 + bob, hd)
				_pset(img, 10, 4 + bob, hd); _pfill(img, 11, 20, 4 + bob, hh); _pset(img, 21, 4 + bob, hd)
				_pset(img, 9, 5 + bob, hd); _pfill(img, 10, 21, 5 + bob, hb); _pset(img, 22, 5 + bob, hd)
				_pfill(img, 9, 22, 6 + bob, hb)
				_pfill(img, 11, 16, 7 + bob, hh)
				_pfill(img, 17, 20, 7 + bob, hb); _pset(img, 17, 8 + bob, hb); _pset(img, 18, 8 + bob, hd)
				_pset(img, 8, 7 + bob, hd); _pset(img, 9, 7 + bob, hb); _pset(img, 22, 7 + bob, hb); _pset(img, 23, 7 + bob, hd)
				_pset(img, 8, 8 + bob, hd); _pset(img, 9, 8 + bob, hs); _pset(img, 22, 8 + bob, hs); _pset(img, 23, 8 + bob, hd)
				_pset(img, 9, 9 + bob, hd); _pset(img, 22, 9 + bob, hd)
			2: # 潇洒短平头
				_pfill(img, 12, 19, 3 + bob, hd)
				_pset(img, 10, 4 + bob, hd); _pfill(img, 11, 20, 4 + bob, hh); _pset(img, 21, 4 + bob, hd)
				_pset(img, 9, 5 + bob, hd); _pfill(img, 10, 21, 5 + bob, hb); _pset(img, 22, 5 + bob, hd)
				_pfill(img, 9, 22, 6 + bob, hb)
				_pfill(img, 10, 13, 7 + bob, hb); _pset(img, 14, 7 + bob, hd); _pfill(img, 17, 21, 7 + bob, hb)
				_pset(img, 9, 7 + bob, hd); _pset(img, 22, 7 + bob, hd); _pset(img, 9, 8 + bob, hd); _pset(img, 22, 8 + bob, hd)
			3: # 中分蓬蓬发
				_pfill(img, 11, 14, 3 + bob, hd); _pset(img, 15, 4 + bob, hd); _pset(img, 16, 4 + bob, hd); _pfill(img, 17, 20, 3 + bob, hd)
				_pset(img, 10, 4 + bob, hd); _pfill(img, 11, 14, 4 + bob, hh); _pfill(img, 17, 20, 4 + bob, hh); _pset(img, 21, 4 + bob, hd)
				_pset(img, 9, 5 + bob, hd); _pfill(img, 10, 21, 5 + bob, hb); _pset(img, 22, 5 + bob, hd)
				_pfill(img, 9, 22, 6 + bob, hb)
				_pset(img, 11, 7 + bob, hb); _pfill(img, 12, 13, 7 + bob, hb); _pset(img, 13, 8 + bob, hd)
				_pset(img, 18, 8 + bob, hd); _pfill(img, 18, 19, 7 + bob, hb); _pset(img, 20, 7 + bob, hb)
				for y in range(7, 10): _pset(img, 8, y + bob, hd); _pset(img, 9, y + bob, hb); _pset(img, 10, y + bob, hs); _pset(img, 21, y + bob, hs); _pset(img, 22, y + bob, hb); _pset(img, 23, y + bob, hd)
				_pset(img, 9, 10 + bob, hd); _pset(img, 22, 10 + bob, hd)
			4: # 草帽发
				var sd_hat = Color("#4a3006"); var sb_hat = Color("#c89832"); var sh_hat = Color("#fcd058")
				_pfill(img, 13, 18, 2 + bob, sd_hat)
				_pset(img, 11, 3 + bob, sd_hat); _pfill(img, 12, 19, 3 + bob, sh_hat); _pset(img, 20, 3 + bob, sd_hat)
				_pset(img, 10, 4 + bob, Color("#801414")); _pfill(img, 11, 20, 4 + bob, Color("#d42c2c")); _pset(img, 21, 4 + bob, Color("#801414"))
				_pset(img, 5, 5 + bob, sd_hat); _pfill(img, 6, 25, 5 + bob, sh_hat); _pset(img, 26, 5 + bob, sd_hat)
				_pfill(img, 5, 26, 6 + bob, sd_hat)
				_pfill(img, 11, 13, 7 + bob, hb); _pset(img, 13, 8 + bob, hd)
				_pfill(img, 18, 20, 7 + bob, hb); _pset(img, 18, 8 + bob, hd)
				_pset(img, 9, 7 + bob, hd); _pset(img, 9, 8 + bob, hb); _pset(img, 9, 9 + bob, hd)
				_pset(img, 22, 7 + bob, hd); _pset(img, 22, 8 + bob, hb); _pset(img, 22, 9 + bob, hd)

# =============================================================================
# 发型渲染：背面
# =============================================================================
static func _draw_hair_back(img: Image, h_idx: int, p: Dictionary, gender: String, bob: int) -> void:
	var hd = p["dark"]; var hs = p["shadow"]; var hb = p["base"]; var hh = p["highlight"]
	_pfill(img, 12, 19, 3 + bob, hd)
	_pset(img, 10, 4 + bob, hd); _pfill(img, 11, 20, 4 + bob, hh); _pset(img, 21, 4 + bob, hd)
	_pset(img, 9, 5 + bob, hd); _pfill(img, 10, 21, 5 + bob, hb); _pset(img, 22, 5 + bob, hd)
	for y in range(6, 12): _pset(img, 8, y + bob, hd); _pfill(img, 9, 22, y + bob, hb); _pset(img, 23, y + bob, hd)
	_pset(img, 9, 12 + bob, hd); _pfill(img, 10, 21, 12 + bob, hb); _pset(img, 22, 12 + bob, hd)
	_pfill(img, 10, 21, 13 + bob, hd)

	if gender == "female":
		match h_idx % 5:
			1: # 双马尾背面
				for y in range(7, 12):
					_pset(img, 5, y + bob, hd); _pset(img, 6, y + bob, hb); _pset(img, 7, y + bob, hh); _pset(img, 8, y + bob, hd)
					_pset(img, 23, y + bob, hd); _pset(img, 24, y + bob, hh); _pset(img, 25, y + bob, hb); _pset(img, 26, y + bob, hd)
				_pset(img, 7, 12 + bob, hd); _pset(img, 24, 12 + bob, hd)
			2: # 大丸子背面
				_pfill(img, 14, 17, 1 + bob, hd)
				_pfill(img, 13, 18, 2 + bob, hb); _pset(img, 12, 2 + bob, hd); _pset(img, 19, 2 + bob, hd)
				_pfill(img, 13, 18, 3 + bob, Color("#fcd048"))
			3: # 长卷发背面
				for y in range(13, 19): _pset(img, 8, y + bob, hd); _pfill(img, 9, 22, y + bob, hb); _pset(img, 23, y + bob, hd)
				_pfill(img, 9, 22, 19 + bob, hd)

# =============================================================================
# 公共接口 1: 生成 Avatar 预览贴图 (140×140 正方形，角色居中，4x 整数像素缩放)
# =============================================================================
static func generate_avatar_texture(
	skin_idx: int,
	hair_idx: int,
	hair_col_idx: int,
	shirt_idx: int,
	shirt_col_idx: int,
	pants_idx: int,
	pants_col_idx: int,
	acc_idx: int,
	gender: String = "male"
) -> ImageTexture:
	var base_img = generate_character_frame(
		skin_idx, hair_idx, hair_col_idx,
		shirt_idx, shirt_col_idx,
		pants_idx, pants_col_idx,
		acc_idx, "down", 0, gender
	)
	var canvas := Image.create(140, 140, false, Image.FORMAT_RGBA8)
	canvas.fill(Color(0, 0, 0, 0))
	for y in range(32):
		for x in range(32):
			var c = base_img.get_pixel(x, y)
			if c.a > 0.0:
				for dy in range(4):
					for dx in range(4):
						canvas.set_pixel(6 + x * 4 + dx, 6 + y * 4 + dy, c)
	return ImageTexture.create_from_image(canvas)

# =============================================================================
# 公共接口 2: 生成完整 128×128 Sprite Sheet (4朝向×4步态，每帧 32×32)
# =============================================================================
static func generate_sprite_sheet(
	skin_idx: int,
	hair_idx: int,
	hair_col_idx: int,
	shirt_idx: int,
	shirt_col_idx: int,
	pants_idx: int,
	pants_col_idx: int,
	acc_idx: int,
	gender: String = "male"
) -> Image:
	var sheet := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0, 0, 0, 0))
	var dirs = ["down", "right", "up", "left"]

	for r in range(4):
		var dir = dirs[r]
		for step in range(4):
			var frame_img = generate_character_frame(
				skin_idx, hair_idx, hair_col_idx,
				shirt_idx, shirt_col_idx,
				pants_idx, pants_col_idx,
				acc_idx, dir, step, gender
			)
			sheet.blit_rect(frame_img, Rect2i(0, 0, 32, 32), Vector2i(step * 32, r * 32))

	return sheet

# =============================================================================
# 公共接口 3: 动态构建 Godot SpriteFrames 动画资源
# =============================================================================
static func generate_player_frames(
	skin_idx: int,
	hair_idx: int,
	hair_col_idx: int,
	shirt_idx: int,
	shirt_col_idx: int,
	pants_idx: int,
	pants_col_idx: int,
	acc_idx: int,
	gender: String = "male"
) -> SpriteFrames:
	var frames := SpriteFrames.new()
	var dirs = ["down", "right", "up", "left"]

	for dir in dirs:
		var step_imgs: Array[ImageTexture] = []
		for step in range(4):
			var f_img = generate_character_frame(
				skin_idx, hair_idx, hair_col_idx,
				shirt_idx, shirt_col_idx,
				pants_idx, pants_col_idx,
				acc_idx, dir, step, gender
			)
			var tex = ImageTexture.create_from_image(f_img)
			step_imgs.append(tex)

		var idle_name = "idle_" + dir
		frames.add_animation(idle_name)
		frames.add_frame(idle_name, step_imgs[0])
		frames.set_animation_speed(idle_name, 5.0)
		frames.set_animation_loop(idle_name, true)

		var walk_name = "walk_" + dir
		frames.add_animation(walk_name)
		for tex in step_imgs:
			frames.add_frame(walk_name, tex)
		frames.set_animation_speed(walk_name, 6.0)
		frames.set_animation_loop(walk_name, true)

	return frames
