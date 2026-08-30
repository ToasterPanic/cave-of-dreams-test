extends Node

## The list of maps.
var maps = {
	"test1": {
		"fancy_name": "Test 1",
		"length": 9,
		"rooms": [
			{
				"name": "straights",
				"weight": 2,
				"scenes": [
					preload("res://scenes/procgens/test1/item_3.tscn"),
					preload("res://scenes/procgens/test1/item_5.tscn"),
				]
			},
			{
				"name": "gays",
				"weight": 1,
				"scenes": [
					preload("res://scenes/procgens/test1/item_2.tscn"),
					# preload("res://scenes/procgens/test1/item_4.tscn"),
				]
			},
		],
		"special_rooms": [
			{
				"name": "start",
				"index": 0,
				"scenes": [
					preload("res://scenes/procgens/test1/start_room_1.tscn")
				]
			},
			
			{
				"name": "middle_loot",
				"index": 4,
				"scenes": [
					preload("res://scenes/procgens/test1/mid_loot_room_1.tscn")
				]
			},
			{
				"name": "end_room",
				"index": 8,
				"scenes": [
					preload("res://scenes/procgens/test1/end_loot_room_1.tscn")
				]
			}
		]
	}
}

var crate_loot_tables = {
	"junky": {
		"currency_minimum": 6,
		"currency_maximum": 20,
		"items": [],
	},
	"mid_1": {
		"currency_minimum": 64,
		"currency_maximum": 96,
		"items": [
			{
				"id": "basic_hammer",
				"chance": 1
			},
			{
				"id": "basic_knife",
				"chance": 1
			},
			{
				"id": "basic_sword",
				"chance": 1
			},
			{
				"id": "basic_spear",
				"chance": 1
			},
			{
				"id": "health_stim",
				"chance": 1
			},
			{
				"id": "basic_handcannon",
				"chance": 3
			}
		],
		"item_count": 1,
		"stickers": [
			"red",
			"yellow",
			"purple",
			"lime",
			"blue",
			"black"
		],
		"sticker_chances": [ 0.8, 0.3 ],
		"sticker_count": 2,
	},
	"end_1": {
		"currency_minimum": 64,
		"currency_maximum": 96,
		"items": [
			{
				"id": "basic_hammer",
				"chance": 1
			},
			{
				"id": "basic_knife",
				"chance": 1
			},
			{
				"id": "basic_sword",
				"chance": 1
			},
			{
				"id": "basic_spear",
				"chance": 1
			},
			{
				"id": "health_stim",
				"chance": 1
			},
			{
				"id": "basic_handcannon",
				"chance": 3
			}
		],
		"item_count": 1,
		"stickers": [
			"red",
			"yellow",
			"purple",
			"lime",
			"blue",
			"black"
		],
		"sticker_chances": [ 1.0, 0.45, 0.05],
		"sticker_count": 3,
	},
}

var spawn_classes = {
	"dreamer_melee_1": {
		"spawned": Global.enemies.dreamer,
		"set_random": {
			"current_weapon": [
				"basic_sword",
				"basic_hammer"
			]
		},
		"set": {
			"health": 50,
		},
		#"custom_function": func(npc): Global.print("Hello world!")
	},
	"dreamer_ranged_1": {
		"spawned": Global.enemies.dreamer,
		"set_random": {
			"current_weapon": [
				"basic_handcannon"
			]
		},
		"set": {
			"health": 50,
		},
		#"custom_function": func(npc): Global.print("Hello world!")
	},
	"loot_crate_junky": {
		"spawned": Global.enemies.breakable_crate,
		"set_random": {},
		"set": {
			"loot_table": crate_loot_tables.junky,
		},
		#"custom_function": func(npc): Global.print("Hello world!")
	},
	"loot_crate_mid_1": {
		"spawned": Global.enemies.breakable_crate,
		"set_random": {},
		"set": {
			"loot_table": crate_loot_tables.mid_1,
			"scale": Vector3(2.0, 2.0, 2.0)
		},
		#"custom_function": func(npc): Global.print("Hello world!")
	},
	"loot_crate_end_1": {
		"spawned": Global.enemies.breakable_crate,
		"set_random": {},
		"set": {
			"loot_table": crate_loot_tables.end_1,
			"scale": Vector3(2.0, 2.0, 2.0)
		},
		#"custom_function": func(npc): Global.print("Hello world!")
	},
	"slime": {
		"spawned": Global.enemies.slime,
	}
}

## Creates an NPC of the specified spawn class.
func create_npc_by_class(spawn_class):
	if !("spawned" in spawn_class): assert(false, "Class does not have spawned property!"); return
	
	var npc = spawn_class.spawned.instantiate()
	
	if "set_random" in spawn_class:
		for n in spawn_class.set_random:
			var list = spawn_class.set_random[n]
			var item = list[randi_range(0, list.size() - 1)]
			
			npc[n] = item
	
	if "set" in spawn_class:
		for n in spawn_class.set:
			npc[n] = spawn_class.set[n]
			
	if "custom_function" in spawn_class: spawn_class.custom_function.call(npc)
	
	return npc
	
func _ready() -> void:
	for loot_table in crate_loot_tables.values():
		if !("items" in loot_table): continue
		
		var compiled_item_table = []
		
		for item in loot_table.items:
			var i = 0
			
			while i < item.chance:
				compiled_item_table.push_front(item)
				
				i += 1
				
		loot_table.compiled_items = compiled_item_table
