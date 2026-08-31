extends Node

func is_compatible(item: GameItem, sticker: String) -> bool:
	if item.id == "sticker": return false
	
	var sticker_item = list[sticker]
	
	if "requirements" in sticker_item:
		for n: String in sticker_item.requirements:
			var expected_value = true
			
			if n.begins_with("!"):
				expected_value = false
				n = n.replace("!", "")
				
			var attributes = Weapons.list[item.id]
			
			if expected_value == true:
				if !(n in attributes): return false
				if !(attributes[n]): return false
			else:
				if (n in attributes) and (attributes[n] == true): return false
	
	return true

var list = {
	"red": {
		"fancy_name": "Red Sticker",
		"color": Color(1, 0, 0),
		"description": "On weapons with combos, you deal 50% more damage on the last hit.",
		
		"weapon_stat_multipliers": {
			"damage": 1.5,
		},
		"requirements": [ "combo_weapon", "!ranged_weapon" ],
		"value": 32,
	},
	"magenta": {
		"fancy_name": "Magenta Sticker",
		"color": Color(1.0, 0.0, 0.85, 1.0),
		"description": "On weapons with combos, you deal 18% more damage for every hit in this weapon's combo.",
		
		"requirements": [ "combo_weapon", "!ranged_weapon" ],
		"value": 50,
	},
	"shield": {
		"fancy_name": "Shield Sticker",
		"color": Color(0.0, 0.617, 1.0, 1.0),
		"description": "On a successful full combo, you recieve a shield for 0.5 seconds.",
		
		"requirements": [ "combo_weapon" ],
		"value": 102,
	},
	"yellow": {
		"fancy_name": "Yellow Sticker",
		"color": Color(1, 1, 0),
		"description": "When an enemy is hit, you stun them for 100% longer.",
		
		"weapon_stat_multipliers": {
			"stun_time": 2.0
		},
		"requirements": [ "!ranged_weapon" ],
		"value": 15,
	},
	"purple": {
		"fancy_name": "Purple Sticker",
		"color": Color(0.628, 0.297, 1.0, 1.0),
		"description": "On weapons with combos, a full combo requires two more hits.",
		
		"weapon_stat_modifiers": {
			"hits_to_finish": 2
		},
		"requirements": [ "combo_weapon" ],
		"value": 15,
	},
	"lime": {
		"fancy_name": "Lime Sticker",
		"color": Color(0.731, 1.0, 0.48, 1.0),
		"description": "On weapons with combos, a full combo requires two less hits.",
		
		"weapon_stat_modifiers": {
			"hits_to_finish": -2
		},
		"requirements": [ "combo_weapon" ],
		"value": 15,
	},
	"green": {
		"fancy_name": "Green Sticker",
		"color": Color(0.0, 1.0, 0.2, 1.0),
		"description": "When an enemy is hit with this weapon, they are poisoned for 5 seconds.",
		
		"requirements": [  ],
		"value": 30,
	},
	"blue": {
		"fancy_name": "Blue Sticker",
		"color": Color(0.3, 0.3, 1),
		"description": "When an enemy is hit, you stun them for 100% longer.",
		
		"weapon_stat_multipliers": {
			"stun_time": 2.0
		},
		"requirements": [ "!ranged_weapon" ],
		"value": 15,
	},
	"black": {
		"fancy_name": "Black Sticker",
		"color": Color(0, 0, 0),
		"description": "On ranged weapons, 20% shorter cooldown.",
		
		"weapon_stat_multipliers": {
			"recharge_time": 0.8
		},
		"requirements": [ "ranged_weapon" ],
		"value": 100,
	},
	"comic": {
		"fancy_name": "Comic Sticker",
		"color": Color(1.0, 0.63, 0.944, 1.0),
		"description": "This weapon no longer deals damage (except for the final hit in a combo), but it does a LOT of knockback.",
		
		"weapon_stat_multipliers": {
			"damage": 0.0,
		},
		"weapon_stat_modifiers": {
			"knockback_mid_combo": 50.0,
			"knockback": 50.0,
		},
		
		"requirements": [ ],
		"value": 6.7,
	},
}
