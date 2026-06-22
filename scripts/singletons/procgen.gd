extends Node

var maps = {
	"test1": {
		"fancy_name": "Test 1",
		"rooms": [
			{
				"name": "straights",
				"amount_min": 1,
				"amount_max": 2,
				"scenes": [
					preload("res://scenes/procgens/test1/item_3.tscn"),
				]
			},
			{
				"name": "gays",
				"amount_min": 1,
				"amount_max": 2,
				"scenes": [
					preload("res://scenes/procgens/test1/item_2.tscn"),
					#preload("res://scenes/procgens/test1/item_4.tscn"),
				]
			},
		],
		"special_rooms": [
			{
				"name": "testroom",
				"index": 2, # would be the 2nd room since indexes begin at 0
				"scenes": [
					preload("res://scenes/procgens/test1/item_4.tscn")
				]
			}
		],
		"start_room": preload("res://scenes/procgens/test1/test.tscn")
	}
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
