class_name CharacterCustomizer
extends RefCounted

# =============================================================================
# 纯正星露谷像素角色引擎 (16×32 原版解剖学与自然曲线流线造型)
# =============================================================================

# 1. 皮肤肤色预设
const SKIN_PALETTES = [
	{"name": "自然米白", "base": Color("#f6be9e"), "shadow": Color("#d89878"), "dark": Color("#411812"), "blush": Color("#e8867a")},
	{"name": "星露蜂蜜", "base": Color("#ae5f39"), "shadow": Color("#702a19"), "dark": Color("#411812"), "blush": Color("#c45230")},
	{"name": "健康小麦", "base": Color("#e5a57e"), "shadow": Color("#ba784e"), "dark": Color("#562a12"), "blush": Color("#d47060")},
	{"name": "质朴黝黑", "base": Color("#8d5028"), "shadow": Color("#5a2813"), "dark": Color("#381608"), "blush": Color("#7c3828")}
]

# 2. 发型款式 (男女独立造型，完全依照星露谷原版曲线)
const HAIR_STYLES_MALE = [
	{"name": "随性碎发短发", "id": "spikey"},
	{"name": "清爽侧分短发", "id": "sidepart"},
	{"name": "阳光微卷中发", "id": "shaggy"},
	{"name": "潇洒刺猬短发", "id": "crest"},
	{"name": "少年利落发髻", "id": "topknot"}
]

const HAIR_STYLES_FEMALE = [
	{"name": "侧分及肩短发", "id": "bob"},
	{"name": "高耸丸子头",   "id": "topknot"},
	{"name": "飘逸波浪长发", "id": "wavy"},
	{"name": "复古蓬蓬发",   "id": "bouffant"},
	{"name": "贝雷帽长发",   "id": "bonnet"}
]

const HAIR_STYLES = HAIR_STYLES_MALE

static func get_hair_styles(gender: String = "male") -> Array:
	if gender == "female":
		return HAIR_STYLES_FEMALE
	return HAIR_STYLES_MALE

# 发色预设
const HAIR_PALETTES = [
	{"name": "酒红深紫", "dark": Color("#140018"), "shadow": Color("#4e0736"), "base": Color("#980e69"), "highlight": Color("#c42288")},
	{"name": "乌黑发色", "dark": Color("#141012"), "shadow": Color("#2b2226"), "base": Color("#463a40"), "highlight": Color("#66575f")},
	{"name": "质朴深栗", "dark": Color("#130900"), "shadow": Color("#271200"), "base": Color("#431f00"), "highlight": Color("#703810")},
	{"name": "阳光金棕", "dark": Color("#563810"), "shadow": Color("#845a24"), "base": Color("#b48442"), "highlight": Color("#d8aa62")},
	{"name": "墨绿森林", "dark": Color("#04100a"), "shadow": Color("#092116"), "base": Color("#103826"), "highlight": Color("#1a5238")},
	{"name": "烈火橙红", "dark": Color("#300a00"), "shadow": Color("#701a00"), "base": Color("#c04010"), "highlight": Color("#f07030")}
]

# 3. 衣服款式
const SHIRT_STYLES = [
	{"name": "经典圆领/V领", "id": "scoop"},
	{"name": "叠穿农夫工装", "id": "layered"},
	{"name": "三粒扣休闲衫", "id": "button"},
	{"name": "优雅轻熟饰衫", "id": "necklace"},
	{"name": "质朴条纹短打", "id": "striped"}
]

const SHIRT_PALETTES = [
	{"name": "落日赭红", "dark": Color("#2d0002"), "shadow": Color("#7f0006"), "base": Color("#bc0009"), "trim": Color("#e47466")},
	{"name": "薄荷草绿", "dark": Color("#142a10"), "shadow": Color("#2e7024"), "base": Color("#5f9b44"), "trim": Color("#8cc2a4")},
	{"name": "经典纯白", "dark": Color("#323238"), "shadow": Color("#b8b8c2"), "base": Color("#eaeaea"), "trim": Color("#ffffff")},
	{"name": "粗布青蓝", "dark": Color("#122030"), "shadow": Color("#325074"), "base": Color("#4a709c"), "trim": Color("#82aae0")},
	{"name": "玄墨灰黑", "dark": Color("#16161a"), "shadow": Color("#24262c"), "base": Color("#3a3c44"), "trim": Color("#646672")}
]

# 4. 裤子款式
const PANTS_STYLES = [
	{"name": "经典牛仔蓝裤", "id": "jeans"},
	{"name": "深褐耐磨工装", "id": "trousers"},
	{"name": "玄黑修身长裤", "id": "slacks"},
	{"name": "清凉农忙短裤", "id": "shorts"},
	{"name": "田园质朴下装", "id": "green_pants"}
]

const PANTS_PALETTES = [
	{"name": "经典牛仔蓝", "dark": Color("#080526"), "shadow": Color("#100b49"), "base": Color("#1a126c"), "highlight": Color("#3b2ab8")},
	{"name": "深褐耐磨",   "dark": Color("#120a05"), "shadow": Color("#22140a"), "base": Color("#382212"), "highlight": Color("#50301a")},
	{"name": "玄黑工装",   "dark": Color("#040505"), "shadow": Color("#080b0a"), "base": Color("#0d1210"), "highlight": Color("#111713")},
	{"name": "酒红短打",   "dark": Color("#100005"), "shadow": Color("#22000a"), "base": Color("#380010"), "highlight": Color("#48101a")},
	{"name": "田园草绿",   "dark": Color("#06220a"), "shadow": Color("#0d4814"), "base": Color("#157620"), "highlight": Color("#1b9528")}
]

# 5. 配饰款式
const ACCESSORY_STYLES = [
	{"name": "清爽无配饰", "id": "none"},
	{"name": "文艺蓝框眼镜", "id": "glasses"},
	{"name": "精致金色耳环", "id": "earrings"},
	{"name": "温暖红棉围巾", "id": "scarf"},
	{"name": "田园草编草帽", "id": "straw_hat"}
]

# =============================================================================
# 原版星露谷像素发型矩阵 (16×32)
# =============================================================================
const HAIR_FEMALE_BOB = [
	"                ", "                ", "                ", "                ",
	"     000000     ", "   0012233200   ", "  012222332210  ", "  012222222210  ",
	" 0122122222210  ", " 0121 1222 1210 ", " 0120      0210 ", " 0210      0120 ",
	" 020        020 ", " 0120      0210 ", "  000      000  ", "                ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                "
]

const HAIR_FEMALE_TOPKNOT = [
	"                ", "                ", "        00      ", "       0230     ",
	"      012221    ", "      000000    ", "     01122210   ", "    0212333220  ",
	"    0312233210  ", "    0211123320  ", "    011  11110  ", "    01    120   ",
	"    11    111   ", "    0      0    ", "                ", "                ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                "
]

const HAIR_FEMALE_WAVY = [
	"                ", "                ", "                ", "                ",
	"       00000    ", "     001111100  ", "    01012212210 ", "   011113222330 ",
	"   0121022332210", "   021111113330 ", "  0221 11 11220 ", "  0210    0110  ",
	"  000      000  ", "  010      010  ", "  010      010  ", "  011      0110 ",
	"  021      10120", "  010      0110 ", "  0210    0120  ", "  010      010  ",
	"  00        00  ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                "
]

const HAIR_FEMALE_BOUFFANT = [
	"                ", "                ", "                ", "      000000    ",
	"     02222220   ", "    0221111220  ", "    0212222120  ", "   021222231120 ",
	"   012222222210 ", "   01 111111 10 ", "   0210    0120 ", "   020      020 ",
	"   020      020 ", "   020      020 ", "   010      010 ", "   010      010 ",
	"   010      010 ", "   010      010 ", "    00      00  ", "                ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                "
]

const HAIR_FEMALE_BONNET = [
	"                ", "                ", "                ", "                ",
	"      555555    ", "     55555555   ", "    5555555555  ", "   444444444444 ",
	"   444444444444 ", "  44444444444444", "  01221111112210", "  0110      0110",
	"  0120      0210", "  0120      0210", "  0130      0310", "  01320    02310",
	"  01320    02310", "  01230    03210", "  01320    02310", "  01310    01310",
	"   0130    0310 ", "   0130    0310 ", "    000    000  ", "                ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                "
]

const HAIR_MALE_SPIKEY = [
	"                ", "                ", "                ", "                ",
	"      000       ", "    0022200     ", "  0022332200    ", " 022233322200   ",
	"01222222222210  ", " 002222222200   ", "   01222210     ", "    01  10      ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                "
]

const HAIR_MALE_SIDEPART = [
	"                ", "                ", "                ", "                ",
	"      00000     ", "    002233200   ", "   01223332210  ", "  0122222222110 ",
	"  0122222222210 ", "  012221  12210 ", "   0120    0210 ", "   000      000 ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                "
]

const HAIR_MALE_SHAGGY = [
	"                ", "                ", "                ", "                ",
	"     000000     ", "   0022332200   ", "  012233322210  ", " 01222222222210 ",
	" 01222222222210 ", " 0120 0220 0210 ", " 010   00   010 ", " 010        010 ",
	"  00        00  ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                "
]

const HAIR_MALE_CREST = [
	"                ", "                ", "       00       ", "      0230      ",
	"     023320     ", "    01222220    ", "   0122222210   ", "   0122222210   ",
	"   0122222210   ", "   0101221010   ", "   00  00  00   ", "                ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                "
]

const HAIR_MALE_TOPKNOT = [
	"                ", "        00      ", "       0330     ", "       0110     ",
	"      000000    ", "    0012332100  ", "   012223322210 ", "   012222222210 ",
	"   012222222210 ", "   010 1221 010 ", "   00   00   00 ", "                ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                ",
	"                ", "                ", "                ", "                "
]

static func _pset(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and x < 16 and y >= 0 and y < 32 and c.a > 0.0:
		img.set_pixel(x, y, c)

# =============================================================================
# 核心帧渲染器 (16×32 纯正像素网格)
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
	var img := Image.create(16, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	var is_left = (dir == "left")
	var render_dir = "right" if is_left else dir

	var skin_p = SKIN_PALETTES[skin_idx % SKIN_PALETTES.size()]
	var hair_p = HAIR_PALETTES[hair_col_idx % HAIR_PALETTES.size()]
	var shirt_p = SHIRT_PALETTES[shirt_col_idx % SHIRT_PALETTES.size()]
	var pants_p = PANTS_PALETTES[pants_col_idx % PANTS_PALETTES.size()]

	var sb: Color = skin_p["base"]
	var ss: Color = skin_p["shadow"]
	var sd: Color = skin_p["dark"]
	var blush: Color = skin_p["blush"]

	var hd: Color = hair_p["dark"]
	var hs: Color = hair_p["shadow"]
	var hb: Color = hair_p["base"]
	var hh: Color = hair_p["highlight"]

	var td: Color = shirt_p["dark"]
	var ts: Color = shirt_p["shadow"]
	var tb: Color = shirt_p["base"]
	var tt: Color = shirt_p["trim"]

	var pd: Color = pants_p["dark"]
	var ps: Color = pants_p["shadow"]
	var pb: Color = pants_p["base"]
	var ph: Color = pants_p["highlight"]

	var boot_d := Color("#431600")
	var boot_s := Color("#692c00")
	var boot_b := Color("#8e4200")
	var boot_h := Color("#b35500")

	var bob = 1 if (step == 1 or step == 3) else 0

	# 1. 地面柔和接触阴影 (Row 30-31)
	for x in range(4, 12):
		_pset(img, x, 31, Color(0, 0, 0, 0.4))
	for x in range(5, 11):
		_pset(img, x, 30, Color(0, 0, 0, 0.25))

	# -------------------------------------------------------------------------
	# 朝向: 正面 (DOWN)
	# -------------------------------------------------------------------------
	if render_dir == "down":
		# 2. 鞋靴 (Row 27..30) - 星露谷经典靴筒与自然外撇微翘鞋头
		for y in range(27, 29):
			_pset(img, 5, y, boot_d); _pset(img, 6, y, boot_b); _pset(img, 7, y, boot_s)
			_pset(img, 8, y, boot_s); _pset(img, 9, y, boot_b); _pset(img, 10, y, boot_d)
		# 左脚 (外撇至 x=4)
		_pset(img, 4, 29, boot_d); _pset(img, 5, 29, boot_h); _pset(img, 6, 29, boot_b); _pset(img, 7, 29, boot_s)
		_pset(img, 4, 30, boot_d); _pset(img, 5, 30, boot_s); _pset(img, 6, 30, boot_d)
		# 右脚 (外撇至 x=11)
		_pset(img, 8, 29, boot_s); _pset(img, 9, 29, boot_b); _pset(img, 10, 29, boot_h); _pset(img, 11, 29, boot_d)
		_pset(img, 9, 30, boot_d); _pset(img, 10, 30, boot_s); _pset(img, 11, 30, boot_d)

		# 3. 裤子 (Row 23..26)
		if pants_idx == 3: # 清凉农忙短裤 (露出膝盖自然肤色)
			for x in range(5, 11): _pset(img, x, 23, pb); _pset(img, x, 24, pb)
			_pset(img, 5, 23, ps); _pset(img, 10, 23, ps)
			_pset(img, 7, 24, pd); _pset(img, 8, 24, pd)
			for x in range(5, 8): _pset(img, x, 25, sb); _pset(img, x, 26, ss)
			for x in range(8, 11): _pset(img, x, 25, sb); _pset(img, x, 26, ss)
		else: # 经典长裤与工装裤
			for x in range(5, 11): _pset(img, x, 23, pb)
			_pset(img, 5, 23, ps); _pset(img, 10, 23, ps)
			for x in range(5, 11): _pset(img, x, 24, pb)
			_pset(img, 7, 24, pd); _pset(img, 8, 24, pd)
			for x in range(5, 11): _pset(img, x, 25, pb)
			_pset(img, 5, 25, ps); _pset(img, 6, 25, ph); _pset(img, 9, 25, ph); _pset(img, 10, 25, ps)
			for x in range(5, 11): _pset(img, x, 26, pb)
			_pset(img, 5, 26, pd); _pset(img, 10, 26, pd)

		# 4. 皮带 (Row 22) - 精致金色搭扣
		_pset(img, 5, 22, Color("#411a01"))
		_pset(img, 6, 22, Color("#6e3108"))
		_pset(img, 7, 22, Color("#d59816")) # 金色搭扣
		_pset(img, 8, 22, Color("#ffd11e")) # 搭扣高光
		_pset(img, 9, 22, Color("#6e3108"))
		_pset(img, 10, 22, Color("#411a01"))

		# 5. 上衣躯干与手臂 (Row 16..22)
		# 领口露肤 (Row 16: 锁骨中央 2px 自然凹领)
		_pset(img, 5, 16, td); _pset(img, 6, 16, td)
		_pset(img, 7, 16, sb); _pset(img, 8, 16, sb)
		_pset(img, 9, 16, td); _pset(img, 10, 16, td)

		# Row 17: 自然微倾斜肩线
		_pset(img, 4, 17, td); _pset(img, 5, 17, tb); _pset(img, 6, 17, tb)
		_pset(img, 7, 17, ts); _pset(img, 8, 17, ts)
		_pset(img, 9, 17, tb); _pset(img, 10, 17, tb); _pset(img, 11, 17, td)

		# Row 18: 胸口与短袖
		_pset(img, 4, 18, td)
		for x in range(5, 11): _pset(img, x, 18, tb)
		_pset(img, 11, 18, td)

		# Row 19: 躯干下摆与袖口阴影
		_pset(img, 3, 19, td); _pset(img, 4, 19, ts)
		for x in range(5, 11): _pset(img, x, 19, tb)
		_pset(img, 11, 19, ts); _pset(img, 12, 19, td)

		# 衣服款式区别细节
		if shirt_idx == 1: # 叠穿拼袖工装
			_pset(img, 4, 18, Color("#eaeaea")); _pset(img, 11, 18, Color("#eaeaea"))
			_pset(img, 4, 19, Color("#d0d0d8")); _pset(img, 11, 19, Color("#d0d0d8"))
		elif shirt_idx == 2: # 三粒扣休闲衫
			_pset(img, 7, 17, td); _pset(img, 7, 18, td); _pset(img, 7, 19, td)
		elif shirt_idx == 3: # 优雅轻熟银项链
			_pset(img, 6, 17, Color("#e0e0e8")); _pset(img, 7, 17, Color("#ffffff")); _pset(img, 8, 17, Color("#e0e0e8"))
		elif shirt_idx == 4: # 质朴条纹短打
			for x in range(5, 11):
				_pset(img, x, 18, tt); _pset(img, x, 20, tt)

		# Row 20: 纤细腰身与下垂手臂
		_pset(img, 3, 20, sd); _pset(img, 4, 20, ss)
		_pset(img, 5, 20, td)
		for x in range(6, 10): _pset(img, x, 20, tb)
		_pset(img, 10, 20, td)
		_pset(img, 11, 20, ss); _pset(img, 12, 20, sd)

		# Row 21: 手腕与下腹
		_pset(img, 3, 21, sd); _pset(img, 4, 21, sb); _pset(img, 5, 21, ss)
		for x in range(6, 10): _pset(img, x, 21, tb)
		_pset(img, 10, 21, ss); _pset(img, 11, 21, sb); _pset(img, 12, 21, sd)

		# Row 22: 指尖垂于皮带两侧
		_pset(img, 3, 22, sd); _pset(img, 4, 22, ss)
		_pset(img, 11, 22, ss); _pset(img, 12, 22, sd)

		# 6. 脸型与五官 (Row 5..15)
		# 头部底色防漏 (Rows 5..10, x=5..10)
		for y in range(5, 11):
			for x in range(5, 11):
				_pset(img, x, y, sb)

		# Row 15: 下巴下方阴影线 (关键：将下巴与躯干分离，拒绝长脖子！)
		_pset(img, 6, 15, sd); _pset(img, 7, 15, ss); _pset(img, 8, 15, ss); _pset(img, 9, 15, sd)

		# Row 14: 饱满圆润的下巴曲线
		_pset(img, 5, 14, sd)
		for x in range(6, 10): _pset(img, x, 14, sb)
		_pset(img, 10, 14, sd)

		# Row 13: 脸颊与下眼睑
		_pset(img, 5, 13, ss)
		_pset(img, 6, 13, Color("#ffffff")) # 瞳孔高光
		_pset(img, 7, 13, Color("#140010")) # 瞳孔
		_pset(img, 8, 13, sb)               # 鼻梁
		_pset(img, 9, 13, Color("#140010")) # 瞳孔
		_pset(img, 10, 13, Color("#ffffff"))# 瞳孔高光
		_pset(img, 11, 13, ss)

		# Row 12: 眼神光与睫毛
		_pset(img, 5, 12, Color("#0f0a08"))
		_pset(img, 6, 12, Color("#d3c0b8")) # 巩膜/浅光
		_pset(img, 7, 12, Color("#140010"))
		_pset(img, 8, 12, sb)
		_pset(img, 9, 12, Color("#140010"))
		_pset(img, 10, 12, Color("#d3c0b8"))
		_pset(img, 11, 12, Color("#0f0a08"))

		# Row 11: 眉毛与额头
		_pset(img, 5, 11, Color("#110705"))
		_pset(img, 6, 11, Color("#0f0a08"))
		_pset(img, 7, 11, sb); _pset(img, 8, 11, sb)
		_pset(img, 9, 11, Color("#0f0a08"))
		_pset(img, 10, 11, Color("#110705"))

		# 少女专属水灵微腮红 (Row 13 脸颊边缘)
		if gender == "female":
			_pset(img, 5, 13, blush)
			_pset(img, 10, 13, blush)
		else:
			# 男生鼻梁立体阴影
			_pset(img, 7, 14, ss)

		# 7. 覆盖星露谷原版纯正曲线发型
		var hair_grid: Array
		if gender == "female":
			var h_idx = hair_idx % 5
			if h_idx == 0: hair_grid = HAIR_FEMALE_BOB
			elif h_idx == 1: hair_grid = HAIR_FEMALE_TOPKNOT
			elif h_idx == 2: hair_grid = HAIR_FEMALE_WAVY
			elif h_idx == 3: hair_grid = HAIR_FEMALE_BOUFFANT
			else: hair_grid = HAIR_FEMALE_BONNET
		else:
			var h_idx = hair_idx % 5
			if h_idx == 0: hair_grid = HAIR_MALE_SPIKEY
			elif h_idx == 1: hair_grid = HAIR_MALE_SIDEPART
			elif h_idx == 2: hair_grid = HAIR_MALE_SHAGGY
			elif h_idx == 3: hair_grid = HAIR_MALE_CREST
			else: hair_grid = HAIR_MALE_TOPKNOT

		for y in range(32):
			var row: String = hair_grid[y]
			for x in range(16):
				var ch = row[x]
				if ch != " ":
					var c: Color
					if ch == "0": c = hd     # 深色轮廓线
					elif ch == "1": c = hs   # 暗部阴影
					elif ch == "2": c = hb   # 主色调
					elif ch == "3": c = hh   # 高光流线
					elif ch == "4": c = Color("#c46228") # 贝雷帽帽檐
					elif ch == "5": c = Color("#9c4818") # 贝雷帽顶
					_pset(img, x, y + bob, c)

		# 8. 配饰款式
		if acc_idx == 1: # 文艺蓝框眼镜
			_pset(img, 5, 12 + bob, Color("#2858b8")); _pset(img, 6, 12 + bob, Color("#70a0f8"))
			_pset(img, 7, 12 + bob, Color("#2858b8")); _pset(img, 8, 12 + bob, Color("#2858b8"))
			_pset(img, 9, 12 + bob, Color("#70a0f8")); _pset(img, 10, 12 + bob, Color("#2858b8"))
		elif acc_idx == 2: # 精致金色耳环
			_pset(img, 4, 13 + bob, Color("#ffd700")); _pset(img, 11, 13 + bob, Color("#ffd700"))
		elif acc_idx == 3: # 温暖红棉围巾
			for x in range(5, 11): _pset(img, x, 15, Color("#b82020"))
			for x in range(6, 10): _pset(img, x, 16, Color("#e04040"))
			_pset(img, 7, 17, Color("#901010")); _pset(img, 7, 18, Color("#901010"))
		elif acc_idx == 4: # 田园草编草帽
			for x in range(2, 14): _pset(img, x, 7 + bob, Color("#e0c068"))
			for x in range(4, 12): _pset(img, x, 6 + bob, Color("#f0d880"))
			for x in range(5, 11): _pset(img, x, 5 + bob, Color("#c0a050"))

	# -------------------------------------------------------------------------
	# 朝向: 背面 (UP)
	# -------------------------------------------------------------------------
	elif render_dir == "up":
		# 背面鞋跟
		for y in range(27, 30):
			for x in range(5, 8): _pset(img, x, y, boot_b)
			for x in range(8, 11): _pset(img, x, y, boot_b)
		_pset(img, 5, 30, boot_d); _pset(img, 6, 30, boot_d); _pset(img, 9, 30, boot_d); _pset(img, 10, 30, boot_d)

		# 背面裤子
		for y in range(23, 27):
			for x in range(5, 11): _pset(img, x, y, pb)
			_pset(img, 5, y, ps); _pset(img, 10, y, ps)
		_pset(img, 7, 25, pd); _pset(img, 8, 25, pd)

		# 背面衣服 (全覆盖，无领口露肤)
		for y in range(16, 23):
			for x in range(5, 11): _pset(img, x, y, tb)
			_pset(img, 5, y, ts); _pset(img, 10, y, ts)
		for y in range(17, 22):
			_pset(img, 3, y, ss); _pset(img, 4, y, sb); _pset(img, 11, y, sb); _pset(img, 12, y, ss)

		# 背面后脑勺与头发
		for x in range(5, 11): _pset(img, x, 4 + bob, hd)
		for x in range(4, 12): _pset(img, x, 5 + bob, hb)
		for x in range(3, 13): _pset(img, x, 6 + bob, hh)
		for y in range(7, 15):
			for x in range(3, 13): _pset(img, x, y + bob, hb)
			_pset(img, 3, y + bob, hd); _pset(img, 12, y + bob, hd)

		# 长发垂背 (女款波浪/蓬蓬/贝雷帽)
		if gender == "female" and (hair_idx == 2 or hair_idx == 3 or hair_idx == 4):
			for y in range(15, 23):
				for x in range(4, 12): _pset(img, x, y + bob, hb)
				_pset(img, 3, y + bob, hd); _pset(img, 12, y + bob, hd)
		elif hair_idx == 1: # 丸子头背面
			_pset(img, 7, 2 + bob, hb); _pset(img, 8, 2 + bob, hh)

	# -------------------------------------------------------------------------
	# 朝向: 侧面 (RIGHT)
	# -------------------------------------------------------------------------
	elif render_dir == "right":
		for y in range(27, 30):
			for x in range(7, 10): _pset(img, x, y, boot_b)
		_pset(img, 7, 30, boot_d); _pset(img, 8, 30, boot_s); _pset(img, 9, 30, boot_d); _pset(img, 10, 30, boot_d)

		for y in range(23, 27):
			for x in range(6, 10): _pset(img, x, y, pb)
			_pset(img, 6, y, ps)

		for y in range(16, 23):
			for x in range(6, 11): _pset(img, x, y, tb)
			_pset(img, 6, y, ts)

		var arm_x = 8 if step == 0 else (6 if step == 1 else 9)
		for y in range(17, 22):
			_pset(img, arm_x, y, sb); _pset(img, arm_x + 1, y, ss)

		for y in range(9, 15):
			for x in range(6, 12): _pset(img, x, y, sb)
		_pset(img, 12, 12, ss)
		_pset(img, 10, 11, Color("#15050a"))
		_pset(img, 10, 12, Color("#2858b8"))

		for x in range(5, 10): _pset(img, x, 4 + bob, hd)
		for x in range(4, 11): _pset(img, x, 5 + bob, hb)
		for x in range(4, 12): _pset(img, x, 6 + bob, hh)
		for y in range(7, 14):
			for x in range(4, 10): _pset(img, x, y + bob, hb)
			_pset(img, 4, y + bob, hd)

		if gender == "female" and (hair_idx == 2 or hair_idx == 3 or hair_idx == 4):
			for y in range(14, 23):
				for x in range(4, 9): _pset(img, x, y + bob, hb)
				_pset(img, 4, y + bob, hd)

	if is_left:
		img.flip_x()

	return img

# =============================================================================
# 公共接口 1: 生成 Avatar 预览贴图 (140×140 正方形，人物居中，4x 整数像素临近缩放)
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
	# 绘制到 140x140 画布中央 (64x128 占据中央，x_offset=38, y_offset=6)
	var canvas := Image.create(140, 140, false, Image.FORMAT_RGBA8)
	canvas.fill(Color(0, 0, 0, 0)) # 透明底，自然透出相框绿色
	for y in range(32):
		for x in range(16):
			var c = base_img.get_pixel(x, y)
			if c.a > 0.0:
				for dy in range(4):
					for dx in range(4):
						canvas.set_pixel(38 + x * 4 + dx, 6 + y * 4 + dy, c)
	return ImageTexture.create_from_image(canvas)

# =============================================================================
# 公共接口 2: 生成完整 64×128 Sprite Sheet (4朝向×4步态，每帧 16×32)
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
	var sheet := Image.create(64, 128, false, Image.FORMAT_RGBA8)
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
			sheet.blit_rect(frame_img, Rect2i(0, 0, 16, 32), Vector2i(step * 16, r * 32))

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
