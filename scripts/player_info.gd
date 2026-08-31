extends Node

func get_hotbar_counts() -> Dictionary:
	var result = {
		"weapon": 0,
		"other": 0
	}
	
	for n in hotbar:
		if Weapons.get_weapon_info(n, "utility"): result.other += 1
		else: result.weapon += 1
		
	return result

var hotbar = [
	GameItem.new({
		"id": "basic_sword",
		"cooldown": 0,
		"stickers": []
	}),
	GameItem.new({
		"id": "basic_handcannon",
		"cooldown": 0,
	}),
	GameItem.new({
		"id": "health_stim",
		"cooldown": 0,
	}),
]
var inventory = [
	GameItem.new({
		"id": "sticker",
		"sticker_id": "black",
	}),
	
]
var currency = 0
