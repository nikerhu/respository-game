class_name InventoryManager
extends RefCounted

signal inventory_changed()
signal backpack_upgraded(new_capacity: int)

const MAX_CAPACITY: int = 36
const ROW_SIZE: int = 12

# 扩容层级：12 -> 24 (2000文), 24 -> 36 (5000文)
const UPGRADE_TIERS: Dictionary = {
	12: {"next": 24, "cost": 2000},
	24: {"next": 36, "cost": 5000}
}

# 物品基础信息定义表
const ITEM_REGISTRY: Dictionary = {
	# 6 大经典工具
	"tool_axe": {
		"id": "tool_axe",
		"name": "铁斧",
		"type": "tool",
		"tool_id": 1,
		"icon_path": "res://assets/ui/tools/tool_axe.png",
		"sell_price": 0,
		"max_stack": 1,
		"desc": "坚韧的伐木斧，可砍伐树木、树桩与落木，不可售卖。"
	},
	"tool_pickaxe": {
		"id": "tool_pickaxe",
		"name": "铁镐",
		"type": "tool",
		"tool_id": 2,
		"icon_path": "res://assets/ui/tools/tool_pickaxe.png",
		"sell_price": 0,
		"max_stack": 1,
		"desc": "锋利的采矿铁镐，可碎石采矿与敲平耕地，不可售卖。"
	},
	"tool_watering_can": {
		"id": "tool_watering_can",
		"name": "喷壶",
		"type": "tool",
		"tool_id": 3,
		"icon_path": "res://assets/ui/tools/tool_watering_can.png",
		"sell_price": 0,
		"max_stack": 1,
		"desc": "储水喷壶，可将干农田浇灌为湿润深褐色土地，不可售卖。"
	},
	"tool_sword": {
		"id": "tool_sword",
		"name": "精钢剑",
		"type": "tool",
		"tool_id": 4,
		"icon_path": "res://assets/ui/tools/tool_sword.png",
		"sell_price": 0,
		"max_stack": 1,
		"desc": "精炼长剑，挥动月牙剑气斩草与防御，不可售卖。"
	},
	"tool_hoe": {
		"id": "tool_hoe",
		"name": "铁锄",
		"type": "tool",
		"tool_id": 5,
		"icon_path": "res://assets/ui/tools/tool_hoe.png",
		"sell_price": 0,
		"max_stack": 1,
		"desc": "开垦铁锄，可翻耕土地为整齐农垄（需先清理杂物），不可售卖。"
	},
	"tool_scythe": {
		"id": "tool_scythe",
		"name": "月牙镰刀",
		"type": "tool",
		"tool_id": 6,
		"icon_path": "res://assets/ui/tools/tool_scythe.png",
		"sell_price": 0,
		"max_stack": 1,
		"desc": "轻巧月牙镰刀，大范围挥割荒草并收获纤维干草，不可售卖。"
	},
	# 收集与整理材料
	"wood": {
		"id": "wood",
		"name": "木材",
		"type": "material",
		"icon_path": "res://assets/ui/items/item_wood.png",
		"sell_price": 2,
		"max_stack": 999,
		"desc": "砍伐树桩与树木获得的坚韧原木，可用于制作或售卖。"
	},
	"hardwood": {
		"id": "hardwood",
		"name": "优质硬木",
		"type": "material",
		"icon_path": "res://assets/ui/items/item_hardwood.png",
		"sell_price": 10,
		"max_stack": 999,
		"desc": "劈开粗大落木获得的优质硬木，质地致密，收购价值高。"
	},
	"stone": {
		"id": "stone",
		"name": "石头",
		"type": "material",
		"icon_path": "res://assets/ui/items/item_stone.png",
		"sell_price": 2,
		"max_stack": 999,
		"desc": "开采田野散石获得的石块，可用于建筑或售卖换钱。"
	},
	"basalt": {
		"id": "basalt",
		"name": "玄武岩",
		"type": "material",
		"icon_path": "res://assets/ui/items/item_basalt.png",
		"sell_price": 8,
		"max_stack": 999,
		"desc": "击碎田野巨石开采出的深黑玄武岩结晶，较为珍贵。"
	},
	"fiber": {
		"id": "fiber",
		"name": "纤维干草",
		"type": "material",
		"icon_path": "res://assets/ui/items/item_fiber.png",
		"sell_price": 1,
		"max_stack": 999,
		"desc": "挥割田野野生杂草收集到的草本纤维，是农牧与编织的基础材料。"
	}
}

var capacity: int = 12 # 初始 12 格
var slots: Array = [] # 元素为 Dictionary，空槽为 {}

func _init() -> void:
	init_starter_backpack()

# 初始化 12 格背包，前 6 格放入 6 大农具，后 6 格初始为空
func init_starter_backpack() -> void:
	capacity = 12
	slots.clear()
	slots.resize(capacity)
	for i in range(capacity):
		slots[i] = {}
	
	# 初始配置 6 大工具
	var starter_tools = [
		"tool_axe",
		"tool_pickaxe",
		"tool_watering_can",
		"tool_sword",
		"tool_hoe",
		"tool_scythe"
	]
	for i in range(starter_tools.size()):
		var t_id = starter_tools[i]
		var info = ITEM_REGISTRY[t_id]
		slots[i] = {
			"id": t_id,
			"name": info["name"],
			"type": info["type"],
			"tool_id": info.get("tool_id", 0),
			"count": 1,
			"icon_path": info["icon_path"],
			"sell_price": info["sell_price"],
			"desc": info["desc"]
		}
	inventory_changed.emit()

# 向背包添加物品
# 优先寻找可堆叠同类物品，若无可堆叠则寻找第一个空槽
# 返回 Dictionary: {"success": bool, "added": int, "overflow": int, "message": String}
func add_item(item_id: String, amount: int = 1) -> Dictionary:
	if amount <= 0 or not ITEM_REGISTRY.has(item_id):
		return {"success": false, "added": 0, "overflow": amount, "message": "无效物品"}
	
	var info: Dictionary = ITEM_REGISTRY[item_id]
	var max_stack: int = info.get("max_stack", 999)
	var remaining: int = amount

	# 1. 优先尝试堆叠进已有相同物品槽位
	if max_stack > 1:
		for i in range(capacity):
			var slot = slots[i]
			if not slot.is_empty() and slot.get("id", "") == item_id:
				var cur_count: int = slot.get("count", 0)
				var space: int = max_stack - cur_count
				if space > 0:
					var to_add: int = mini(remaining, space)
					slot["count"] = cur_count + to_add
					remaining -= to_add
					if remaining <= 0:
						inventory_changed.emit()
						return {
							"success": true,
							"added": amount,
							"overflow": 0,
							"message": "+%s x%d (已入包)" % [info["name"], amount]
						}

	# 2. 剩余数量填入空槽
	while remaining > 0:
		var empty_idx: int = find_first_empty_slot()
		if empty_idx == -1:
			# 背包已满
			inventory_changed.emit()
			return {
				"success": (amount - remaining) > 0,
				"added": amount - remaining,
				"overflow": remaining,
				"message": "背包已满！无法容纳更多 %s" % info["name"]
			}
		
		var to_add: int = mini(remaining, max_stack)
		slots[empty_idx] = {
			"id": item_id,
			"name": info["name"],
			"type": info["type"],
			"tool_id": info.get("tool_id", 0),
			"count": to_add,
			"icon_path": info["icon_path"],
			"sell_price": info["sell_price"],
			"desc": info["desc"]
		}
		remaining -= to_add

	inventory_changed.emit()
	return {
		"success": true,
		"added": amount,
		"overflow": 0,
		"message": "+%s x%d (已入包)" % [info["name"], amount]
	}

# 从背包扣除指定物品
func remove_item(item_id: String, amount: int = 1) -> bool:
	if amount <= 0 or get_item_count(item_id) < amount:
		return false
	
	var needed: int = amount
	for i in range(capacity):
		var slot = slots[i]
		if not slot.is_empty() and slot.get("id", "") == item_id:
			var cur: int = slot.get("count", 0)
			if cur <= needed:
				needed -= cur
				slots[i] = {}
			else:
				slot["count"] = cur - needed
				needed = 0
			if needed == 0:
				break
	
	inventory_changed.emit()
	return true

# 统计某物品在背包中的总数量
func get_item_count(item_id: String) -> int:
	var total: int = 0
	for i in range(capacity):
		var slot = slots[i]
		if not slot.is_empty() and slot.get("id", "") == item_id:
			total += slot.get("count", 0)
	return total

# 寻找第一个空槽索引，未找到返回 -1
func find_first_empty_slot() -> int:
	for i in range(capacity):
		if slots[i].is_empty():
			return i
	return -1

# 交换两个槽位的物品
func swap_slots(idx_a: int, idx_b: int) -> void:
	if idx_a < 0 or idx_a >= capacity or idx_b < 0 or idx_b >= capacity or idx_a == idx_b:
		return
	var tmp = slots[idx_a]
	slots[idx_a] = slots[idx_b]
	slots[idx_b] = tmp
	inventory_changed.emit()

# 获取下一个扩容阶梯的消耗
func get_upgrade_cost() -> int:
	if UPGRADE_TIERS.has(capacity):
		return UPGRADE_TIERS[capacity]["cost"]
	return 0

# 获取下一个扩容阶梯的目标格子数
func get_next_capacity() -> int:
	if UPGRADE_TIERS.has(capacity):
		return UPGRADE_TIERS[capacity]["next"]
	return capacity

# 执行背包扩容
func upgrade_backpack() -> bool:
	if not UPGRADE_TIERS.has(capacity):
		return false
	var tier_info: Dictionary = UPGRADE_TIERS[capacity]
	var new_cap: int = tier_info["next"]
	capacity = new_cap
	slots.resize(capacity)
	for i in range(slots.size()):
		if slots[i] == null:
			slots[i] = {}
	backpack_upgraded.emit(capacity)
	inventory_changed.emit()
	return true
