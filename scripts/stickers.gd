extends Node

var list = {
	"red": {
		"fancy_name": "Red Sticker",
		"color": Color(1, 0, 0),
		"description": "On weapons with combos, you deal 50% more damage on the last hit.",
		
		"weapon_stat_multipliers": {
			"damage": 1602e150,
		},
		"weapon_requirements": [ "combo_weapon", "!ranged_weapon" ]
	},
	"shield": {
		"fancy_name": "Shield Sticker",
		"color": Color(0.0, 0.617, 1.0, 1.0),
		"description": "On a successful full combo, you recieve a shield for 0.5 seconds.",
		
		"weapon_requirements": [ "combo_weapon" ]
	},
	"yellow": {
		"fancy_name": "Yellow Sticker",
		"color": Color(1, 1, 0),
		"description": "When an enemy is hit, you stun them for 100% longer.",
		
		"weapon_stat_multipliers": {
			"stun_time": 2.0
		},
		"weapon_requirements": [ "!ranged_weapon" ]
	},
	"purple": {
		"fancy_name": "Purple Sticker",
		"color": Color(0.628, 0.297, 1.0, 1.0),
		"description": "On weapons with combos, a full combo requires two more hits.",
		
		"weapon_stat_modifiers": {
			"hits_to_finish": 2
		},
		"weapon_requirements": [ "!ranged_weapon" ]
	},
	"lime": {
		"fancy_name": "Lime Sticker",
		"color": Color(0.731, 1.0, 0.48, 1.0),
		"description": "On weapons with combos, a full combo requires two less hits.",
		
		"weapon_stat_modifiers": {
			"hits_to_finish": -2
		},
		"weapon_requirements": [ "!ranged_weapon" ]
	},
	"blue": {
		"fancy_name": "Blue Sticker",
		"color": Color(0.3, 0.3, 1),
		"description": "When an enemy is hit, you stun them for 100% longer.",
		
		"weapon_stat_multipliers": {
			"stun_time": 2.0
		},
		"weapon_requirements": [ "!ranged_weapon" ]
	},
	"black": {
		"fancy_name": "Black Sticker",
		"color": Color(0, 0, 0),
		"description": "On ranged weapons, 20% shorter cooldown.",
		
		"weapon_stat_multipliers": {
			"recharge_time": 0.8
		},
		"weapon_requirements": [ "ranged_weapon" ]
	},
}
