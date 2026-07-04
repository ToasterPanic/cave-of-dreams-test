extends Node

# TODO: MAKE THE FUCKING SPRITE FOR ADRENALINE. ALSO MAKE IT WORK RIGHT
# TODO ITEMS: 
# Instant health item
# Health over time item
# Adrenaline (remove swing cooldowns)
# Temporary damage increase
# Stamina restorer

func _adrenaline_use(player: CharacterBody3D, slot: Dictionary):
	player.health = 200
	
	return true

func _health_stim_use(player: CharacterBody3D, slot: Dictionary):
	player.heal(45, false)
	
	return true

var list = {
	"basic_sword": {
		"combo_weapon": true,
		"hits_to_finish": 3,
		"swing_time": 0.2,
		"combo_timeout": 0.35,
		"swing_time_combo_finish": 0.42,
		"damage": 15,
		"damage_mid_combo": 10,
		"hit_sound": Sounds.list.hit.sword,
		
		"knockback": 3.5,
		"knockback_mid_combo": 0.75,
		"stun_time": 0.4,
		
		"range": 1.2,
		"width": 1.3,
		
		"attack_swooshy": "slash",
	},
	"basic_knife": {
		"combo_weapon": false,
		"hits_to_finish": 15,
		"swing_time": 0.13,
		"combo_timeout": 0.25,
		"swing_time_combo_finish": 0.66,
		"damage": 5,
		"damage_mid_combo": 5,
		"woosh_sound": Sounds.list.woosh.knife,
		"hit_sound": Sounds.list.hit.knife,
		
		"knockback": 2.5,
		"knockback_mid_combo": 0.3,
		"stun_time": 0.4,
		
		"range": 0.6,
		"width": 0.6,
		
		"attack_swooshy": "slash",
		"attack_swooshy_scale": Vector3(0.8, 0.6, 1),
	},
	"basic_hammer": {
		"combo_weapon": true,
		"hits_to_finish": 2,
		"swing_time": 0.45,
		"combo_timeout": 1,
		"swing_time_combo_finish": 0.9,
		"damage": 35,
		"damage_npc": 20,
		"damage_mid_combo": 25,
		"woosh_sound": Sounds.list.woosh.hammer,
		
		"knockback": 5.5,
		"knockback_mid_combo": 1.5,
		"stun_time": 0.6,
		
		"range": 1.2,
		"width": 1.3,
		
		"attack_swooshy": "pierce",
	},
	
	"basic_spear": {
		"combo_weapon": true,
		"hits_to_finish": 4,
		"swing_time": 0.2,
		"combo_timeout": 0.35,
		"swing_time_combo_finish": 0.55,
		"damage": 15,
		"damage_mid_combo": 9,
		"hit_sound": Sounds.list.hit.knife,
		
		"knockback": 3.5,
		"knockback_mid_combo": 0.75,
		"stun_time": 0.4,
		
		"range": 1.75,
		"width": 0.7,
		
		"attack_swooshy": "pierce",
		"attack_swooshy_scale": Vector3(1.5, 1, 1),
	},
	"basic_handcannon": {
		"ranged_weapon": true,
		"damage": 100,
		"damage_npc": 20,
		"max_pierces": 3,
		"knockback": 2.5,
		"recharge_time": 10,
		"self_knockback": -7,
		"swing_time": 0.2,
		"projectile": preload("res://scenes/projectiles/bullet.tscn"),
		"woosh_sound": Sounds.list.woosh.handcannon,
		#"hit_sound": Sounds.list.hit.sword,
		
		"attack_swooshy": "pierce",
		"attack_swooshy_scale": Vector3(1.5, 1, 1),
	},
	
	"adrenaline": {
		"utility": true,
		"use_sound": Sounds.list.woosh.handcannon,
		"one_hand": true,
		
		"on_use": _adrenaline_use
	},
	
	"health_stim": {
		"utility": true,
		"use_sound": Sounds.list.woosh.handcannon,
		"one_hand": true,
		
		"on_use": _health_stim_use
	}
}

var inhands = {}

## Loads the weapon data (as in it loads inhands and inhands only.)
func _load() -> void:
	Global.devprint("[WEAPONS] Loading inhands...")
	
	for key in list:
		if !ResourceLoader.exists("res://scenes/inhands/" + key + ".tscn"):
			Global.printerr("[WEAPONS] Failed to load inhand " + key + " as it does not exist!")
			continue
			
		inhands[key] = load("res://scenes/inhands/" + key + ".tscn")
		Global.devprint("[WEAPONS] Loaded inhand " + key + "!")
		
func _ready() -> void:
	_load()
