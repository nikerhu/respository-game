# 《古文村桃园》项目目录结构与全文件说明规范文档

> [!IMPORTANT]
> **【核心维护准则】**
> **每次新增、修改、重命名或删除项目中的任何文件或目录，都必须同步更新本文档！**
> 任何开发者或 AI 助手在调整工程文件时，必须严格遵守本文档所规定的模块化目录规范，保持架构高内聚、低耦合，严禁在根目录或非规范目录下堆放临时草稿、测试场景或废弃代码。

---

## 1. 架构总览 (Architecture Overview)

本项目基于 **Godot Engine 4.7.2** 进行开发，采用高度模块化、实体自内聚的工程目录规范：

```
res://
├── assets/                          # 纯原始素材（仅存通用、未拆分的源文件）
│   ├── audio/                       # 全局背景音乐 (BGM) 与音效 (SFX)
│   ├── comics/                      # 漫画、过场插画等剧情图片
│   ├── fonts/                       # 字体文件 (.ttf / .woff2)
│   ├── interior/                    # 室内背景原图
│   ├── sprites/                     # 精灵图集、玩家动作与外观预设
│   ├── tiles/                       # 地貌、道路、桥梁、装饰等原始瓦片图
│   └── ui/                          # 全局通用 UI 图标、按钮切片、边框、标题素材
│
├── data/                            # 外部数据与配置文件
│   └── farm_layout_dump.json        # 农场布局导出配置与关卡数据
│
├── docs/                            # 开发文档与设计规范
│   ├── PROJECT_DIRECTORY_STRUCTURE.md # 【本文档】项目文件树与全文件说明
│   ├── ASSET_REPLACEMENT.md         # 素材替换与迭代记录
│   ├── ERROR_CORRECTION_CHECKLIST.md# 历史错误修正与避坑清单
│   └── FLOW_AND_CODE.md             # 核心业务流程与代码规范
│
├── resources/                       # Godot 自定义资源文件 (.tres / .gdshader)
│   ├── items/                       # 物品定义、掉落物数据、工具数据资源
│   ├── shaders/                     # 角色调色板着色器等自定义 Shader
│   └── tilesets/                    # 瓦片地图资源 (.tres)
│
├── scenes/                          # 核心功能与实体场景（高内聚模块化组织）
│   ├── boot/                        # 游戏引导/启动层
│   ├── characters/                  # 角色模块（主角、NPC）
│   ├── environment/                 # 环境摆件与建筑模块（农舍、畜棚、树木、矿石）
│   ├── maps/                        # 组合完整关卡与大世界地图（农场大地图、小镇集市）
│   └── ui/                          # UI 界面与交互层（常驻 HUD、菜单弹窗、过场漫画）
│
├── scripts/                         # 全局与跨模块通用代码
│   ├── autoload/                    # 全局单例管理器（时间、事件总线、音频、场景路由）
│   └── utils/                       # 通用工具函数库（几何网格计算、工具逻辑、主题定制）
│
├── project.godot                     # Godot 项目主配置文件
└── README.md                        # 项目说明文档与快速启动指南
```

---

## 2. 全文件逐层级深度解析 (Detailed File Catalog)

### 2.1 根目录 (Root Directory)
| 文件名 | 类型 | 作用与功能说明 |
| :--- | :--- | :--- |
| `project.godot` | 引擎配置 | Godot 引擎主工程配置文件。定义了游戏名称（古文村桃园）、窗口尺寸（1280×720 CanvasItems 缩放）、主场景入口（`res://scenes/ui/menus/login_menu.tscn`）及全局 Autoload 单例注册表。 |
| `README.md` | 说明文档 | 项目综合说明文档，提供游戏背景、架构概述、运行环境要求及文档导航。 |

---

### 2.2 `res://assets/` (纯原始素材)
存放未经引擎拆分的纯美术、音频、字体等源素材资源。

#### 2.2.1 `assets/audio/`
* **功能**：存放游戏全局 BGM、自然环境音效（风声、水声）以及脚步、劈砍、敲石等 SFX 音效文件。

#### 2.2.2 `assets/comics/`
* `intro_panels/`：存放序幕过场剧情漫画分镜图片序列（如 `panel_1.png` ~ `panel_7.png`），用于游戏开场展现主角失业归乡、告别繁华城市、继承祖传桃源老宅的背景故事。

#### 2.2.3 `assets/fonts/`
* `fusion_pixel.woff2`：融合像素体矢量字体，支持中文字符集显示，适配古风田园像素 RPG 的对话与 UI 界面。

#### 2.2.4 `assets/interior/`
* `home_interior.png`：农舍内部 640×360 像素全景画卷，包含卧房床榻、书案、屏风、灶台等中式田园居室装饰。

#### 2.2.5 `assets/sprites/` (精灵图集)
* `sprites/player/`：主角外观与预设。
  * `player_shadow.png`：半透明胶囊椭圆阴影贴图。
  * `presets/`：男女双主角完整独立成套预设（避免冗余散置图集）：
    * `presets/male_1/`：阳光青年男主角【阿山】的独立立绘头像（`avatar.png`）、SpriteFrames 动画资源（`player_sprite_frames.tres`）、图集（`player_sprite_sheet.png`）及 `idle/`, `walk/`, `tools/` 4方向切片。
    * `presets/female_1/`：田园少女女主角【小禾】的独立立绘头像（`avatar.png`）、SpriteFrames 动画资源（`player_sprite_frames.tres`）、图集（`player_sprite_sheet.png`）及 `idle/`, `walk/`, `tools/` 4方向切片。

#### 2.2.7 `assets/tiles/` (瓦片与地貌素材)
包含构成《古文村桃园》完整大世界自然与人文景观的各类 32×32 瓦片图：
* `ground_tileset_sheet.png` / `world_tileset_sheet.png`：拼接好的主瓦片地图集。
* `decor_nature/`：竹林（`bamboo_clump_*`、`bamboo_grove_*`）、野花、柳树、果树等纯天然植被切片。
  * `crops/`：包菜、辣椒、玉米、南瓜、蜂箱、葡萄架等农作物与农业设施贴图。
  * `grass_styles/`：各季节多层级茂密杂草、芦苇、草甸微地貌切片（34 种风格变体）。
* `decor_special/`：鱼塘水域、六角观景凉亭（`gazebo_pavilion_64x64.png`）、温室大棚、灯塔、集市摊位（红/蓝/黄顶帐篷）。
* `decor_village/`：乡村生活摆件，包含自家庭院中式农舍（`rural_farmhouse.png`）、农舍阴影（`house_shadow.png`）、信箱（`mailbox.png`）、出货木桶（`shipping_bin.png`）、温室废墟遗址（`stardew_greenhouse_ruin.png`）、爷爷的神龛、大小池塘、7 大类 16-bit 像素艺术树木（圆树冠、银杏、枫树、红枫、水蜜桃树、高山松、老橡树）、野外田间杂石切片（`stardew_field_stone.png` 及 `1.png`~`4.png` 自然外形变体）、矿洞口玄武岩与结晶矿堆（`stardew_basalt_rock.png`、`stardew_basalt_cluster.png`）、硬木树桩（`stardew_hardwood_stump.png`）及枯树枝（`stardew_field_twig.png`）。
* `road_*` & `river/`：青石铺道、木质吊桥、木质水上码头、石砌崖梯与河流拐角贴图。
* `terrain_*`：悬崖（cliff）、泥土地面（dirt）、耕作土壤（farm_dry/wet）、草地（grass）、高山绝壁（mountain）、海滨礁石（reef）、海滨沙滩（sand）、碎石路（stone）、潮汐湿地（tidal）及深浅海水（water）。
  * `terrain_farm/`：农场专属地貌与障碍物，包含 2×2 大岩石巨石（经典圆形 `boulder_large_round.png`、阶梯青苔 `boulder_large_moss.png`、通用 `boulder_large.png`）、倒木（`fallen_log.png`）与茂密草丛杂花。

#### 2.2.8 `assets/map_components/` (全新独立纯英文地图组件库)
由可视化组件工具导出的 32 组纯英文命名像素素材，完全杜绝中文路径乱码风险：
* `01_golden_sand_ground/` ~ `30_stone_steps/`：金黄沙土地面、磨损土路、瀑布、岩岸池塘、码头、荷叶莲花、散落小石、巨石、踏步、木栅栏（横向/纵向/转角/端头）、石灯柱木门、石灯标记柱、短草丛、芦苇高草、野花、灌木、蕨类地被、树桩、长椅、石井、石墙遗迹、木棚、台阶等独立图层预制件。
* `31_trees/`：包含 `farm_trees/`（松树、橡树、樟树）与 `background_trees/`（大叶榕、凤凰木、宫粉羊蹄甲、黄葛树、假槟榔、木棉树）的高精像素切片与场景定义。
* `32_houses/`：包含 1 到 6 级中式传统农舍、砖房及现代别野全套外观。

#### 2.2.9 `assets/ui/` (UI 素材)
* `chinese_ink_pixel_bg.png`：中式水墨风像素背景底图。
* `father_portrait.png`：父亲/长辈半身像立绘。
* `guwen_farm_thumb.png`：古文村农场地貌小缩略图。
* `title_board_guwen.png`：木质悬挂牌匾“古文村桃园”。
* `wood_button.png`：木质雕刻按钮九宫格贴图。
* `items/`：掉落物图标（`item_wood.png` 木材、`item_hardwood.png` 硬木、`item_stone.png` 石头、`item_basalt.png` 玄武岩、`item_fiber.png` 纤维）。
* `tools/`：农具图标（斧头 `tool_axe`、锄头 `tool_hoe`、十字镐 `tool_pickaxe`、镰刀 `tool_scythe`、宝剑 `tool_sword`、喷壶 `tool_watering_can`）。
* `title/` & `stardew_title/`：主标题界面的云层背景、开场全景画卷（`opening_panorama_1280x1440.png`）、云彩按钮、木质光标等。

---

### 2.3 `res://data/` (外部数据与配置)
* `farm_layout_dump.json`：农场大地图 64×52 瓦片网格导出数据。包含农舍、废墟、神龛、池塘、出入口与不可破坏地形坐标配置，用于程序化校验与关卡重建。
* `farm_map_custom.json`：**【核心地图配置】** 基于 `my_farm_map.gmap (5).json` 与全套纯英文地图组件构建的 458 物件完整农场地貌布局。包含封闭式四周外围围栏、围栏外 6 大背景古树景观带、中式传统青瓦大宅、西北瀑布池塘水岸、耕作地表与自然植被。


---

### 2.4 `res://docs/` (开发文档与规范)
* `PROJECT_DIRECTORY_STRUCTURE.md`：**【本文档】** 全项目目录体系架构、各层级文件职责定义与维护铁律。
* `ASSET_REPLACEMENT.md`：美术素材替换历史与对比标准。
* `ERROR_CORRECTION_CHECKLIST.md`：过往调试中发现的典型 Bug 与排错清单。
* `FLOW_AND_CODE.md`：系统数据流转、信号流向与代码编写范式。

---

### 2.5 `res://resources/` (Godot 自定义资源文件)
* `resources/items/`：预留用于存放各类道具、农作物种子、鱼类、矿物的 `.tres` Resource 资源定义。
* `resources/shaders/`：
  * `character_palette.gdshader`：角色色彩调色板着色器，支持通过着色器动态切换衣着、发色与肤色。
* `resources/tilesets/`：
  * `world_tileset.tres`：工程核心世界瓦片图集资源。包含泥土、悬崖、草地、道路、水体等多层自动地形连接（Terrain Sets）与物理碰撞层。
  * `ground_tileset.tres`：基础地面瓦片图集资源。

---

### 2.6 `res://scenes/` (核心场景与实体模块)
按实体和功能领域高内聚划分：

#### 2.6.1 `scenes/boot/`
* `Boot.tscn`：引导冷启动场景。游戏启动时第一帧进入，负责初始化显示设置与全局单例检查。
* `boot.gd`：启动逻辑脚本，平滑跳转至标题主界面 `login_menu.tscn`。

#### 2.6.2 `scenes/characters/` (角色模块)
* `characters/player/` (主角模块)：
  * `player.tscn`：主角实体场景。包含 `CharacterBody2D`、碰撞体（`CollisionShape2D`）、精灵动画（`AnimatedSprite2D`）、阴影（`Shadow`）与平滑相机（`Camera2D`）。
  * `player.gd`：主角核心控制脚本。处理 8 方向移动、输入映射、朝向判定、动画状态机调度及交互检测。
  * `states/state_idle.gd`：角色待机状态逻辑类。处理静止时的动画播放与交互响应。
  * `states/state_walk.gd`：角色行走状态逻辑类。处理移动物理学运算、归一化速度与脚步检测。
* `characters/npcs/villager/` (NPC 模块)：
  * `villager.tscn`：村庄 NPC 基础实体场景。包含碰撞体积、立绘贴图与交互检测区域（`InteractionArea`）。
  * `villager.gd`：NPC 交互与行为脚本。当玩家靠近按 `E` 键时触发对话。
  * `dialogue/dialogue_default.json`：NPC 对话文本配置。包含村长伯伯、邻居婶婶等人物的古文村特色对话内容。

#### 2.6.3 `scenes/environment/` (建筑与场景摆件)
* `environment/buildings/farm_house/` (农舍整体模块)：
  * `house.tscn`：农舍外部实体场景。包含 256×256 中式民居外观贴图、阴影、外墙刚体碰撞与门洞进门触发器。
  * `house_interior.tscn`：农舍内部场景。包含室内背景、家具碰撞体与出门传送触发器。
  * `door_teleporter.gd`：进出门传送控制器脚本。处理场景进出交互、坐标转移与过渡。
* `environment/buildings/barn/` (畜棚模块)：
  * `barn.tscn`：畜棚外观实体场景与进门触发。
  * `barn_interior.tscn`：畜棚内部场景与出门触发。
* `environment/props/` (可交互摆件模块)：
  * `tree/tree.tscn`：树木实体场景。支持多种树皮外观、树冠半透明遮挡区域、受击晃动与碰撞阻挡。
  * `tree/tree.gd`：树木砍伐与交互脚本。包含生命值判定、斧头砍伐晃动动画、木材/树苗掉落物生成。
  * `rock/rock.tscn`：石头/矿石场景。包含刚体碰撞盒与外观贴图。
  * `rock/rock.gd`：碎石与产矿逻辑脚本。支持十字镐敲击、受击形变与石头/玄武岩掉落。
  * `mailbox.gd`：庭院信箱交互逻辑脚本，负责提示新信件与弹出信箱面板。
  * `shipping_bin.gd`：出货木桶交互逻辑脚本，负责收取农产品并结算收益。

#### 2.6.4 `scenes/maps/` (关卡与大世界地图)
* `farm_main_map.tscn`：**主农场大地图场景**。组合了 64×52（2048×1664 px）星露谷标准农场地貌全景，包含耕作层、土壤层、障碍层、自家庭院、先祖神龛、温室废墟、双池塘与自然植被。
* `farm_main_map.gd`：主农场大地图控制器脚本。负责初始化瓦片层、动态绑定摄像机边界（0, 0, 2048, 1664）、玩家生成、耕作地块交互、目标任务监听与 UI 装载。
* `farm_map_loader.gd`：**高保真像素农场地图加载器 (`FarmMapLoader`)**。动态解析 `res://data/farm_map_custom.json`，自动构建分层渲染树（`GroundLayer` / `PathLayer` / `PropsLayer`），统一配置 `CanvasItem.TEXTURE_FILTER_NEAREST` 像素过滤，执行精准脚底 Y-Sort 深度排序，并程序化生成全套外围围栏防穿模阻挡、传统农舍实体碰撞体、西北池塘瀑布水面与树根碰撞体积。
* `starting_farm_builder.gd`：农场地图程序化构建器。负责生成动态土壤 TileSet、地貌瓦片自动连接、建筑定位、果树自然散布与地表杂物排布。
* `environment_fx.gd`：环境视觉特效脚本。控制农场微风、落叶飞舞与光影氛围。
* `town_map.tscn`：小镇集市地图场景。连接农场东部出口，包含集市商铺、摊位与城镇公共设施。


#### 2.6.5 `scenes/ui/` (UI 交互层)
* `hud/hud.tscn`：游戏常驻 HUD 界面。包含顶部时间时钟、日期季度、铜钱计数、体力能量条（StaminaBar）与底部快捷工具栏（Hotbar）。
* `hud/hud.gd`：HUD 业务逻辑脚本。监听 `EventBus` 的时间跳动、金钱与体力变更信号并实时刷新界面。
* `hud/farming_hotbar.gd`：快捷耕作工具栏核心逻辑。处理 1-10 数字键及鼠标滚轮切换当前手持农具（斧、镐、锄、壶、刀）。
* `menus/` (菜单弹窗)：
  * `login_menu.tscn` / `login_menu.gd`：游戏标题与角色创建/自定义界面。支持星露谷风格双层纵向平移全景画卷、开场流云动效、男女主角预设切换与姓名农场名配置。
  * `inventory_menu.tscn` / `inventory_menu.gd`：背包行囊全屏面板。支持按 `B` 或 `ESC` 键呼出/关闭，展示道具槽位与描述。
  * `backpack_dialog.gd`：背篓弹窗交互逻辑组件。
  * `mailbox_dialog.gd`：信箱阅读弹窗组件。
  * `shipping_bin_ui.gd`：出货木桶交互弹窗组件。
* `story/`：
  * `ComicScene.tscn` / `comic_scene.gd`：开场序幕漫画过场场景。采用电影级中式工笔分镜，展现主角回乡创业的剧情，支持按键快进与跳过。

---

### 2.7 `scripts/` (全局与通用跨模块代码)

#### 2.7.1 `scripts/autoload/` (全局单例管理器，由 project.godot 注册)
* `game_manager.gd`：**游戏总控单例 (`GameManager` / `GameState`)**。管理全局时间历法（年/季/日/时/分）、天气气候、主角当前预设与形象、金钱经济系统、体力生命值及任务成就进度。
* `event_bus.gd`：**全局事件总线单例 (`EventBus`)**。跨模块解耦信号中心。包含时间跳动、金币变更、体力变更、工具切换、对话触发、道具掉落与场景切换等核心信号广播。
* `audio_manager.gd`：**全局音频管理单例 (`AudioManager`)**。管理多通道 BGM 循环与淡入淡出，以及对象池化 SFX 音效播放。
* `scene_router.gd`：**场景路由单例 (`SceneRouter`)**。负责全局统一的带黑屏平滑遮罩（Fade In / Fade Out）的场景切换。

#### 2.7.2 `scripts/utils/` (通用工具函数库)
* `math_utils.gd`：空间与网格数学库。提供世界像素坐标与 32×32 瓦片网格坐标（`world_to_grid` / `grid_to_world`）互相转换、对齐、方位判定等静态方法。
* `tool_manager.gd`：农具操作判定工具类。负责锄地（Dirt->Soil）、浇水（Dry->Wet）、砍树破石等工具合法性判定。
* `character_customizer.gd`：角色外形与外观调色工具类。
* `input_setup.gd`：默认按键映射（WASD、方向键、E键交互、Enter确认）自动检查与注入工具。
* `inventory_manager.gd`：轻量级背包数据模型类。管理道具堆叠、增减、插槽索引与序列化。
* `ui_theme.gd`：全局像素风格主题（面板底框、字体颜色、按钮微交互）程序化生成器。

---

## 3. 维护规范与修改流程 (Workflow Guidelines)

为确保工程长久保持整洁、清晰、零编译报错，所有后续开发任务必须遵循以下流程：

1. **新建文件**：
   - 确定文件应属的模块（如 NPC 应放置在 `scenes/characters/npcs/`，新地图放入 `scenes/maps/`，通用算法放入 `scripts/utils/`）。
   - 创建文件后，**必须立即打开本文档，在相应目录下登记该文件及其功能说明**。
2. **重命名或移动文件**：
   - 检查全工程内所有 `preload(...)`、`load(...)`、`ext_resource` 及 `project.godot` 引用并同步修改。
   - **在本文档中更新路径与说明**。
3. **删除文件**：
   - 确认该文件无任何外部依赖或已被新模块替代。
   - 删除该文件及其附带的 `.import` / `.uid` 缓存。
   - **在本文档中移除对应条目**。
4. **编译与完整性校验**：
   - 在提交前使用 Godot 控制台运行无头校验：
     ```powershell
     & "E:\soft\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --path . --headless --check-only
     ```
   - 确认控制台输出 **0 错误、0 警告**。
