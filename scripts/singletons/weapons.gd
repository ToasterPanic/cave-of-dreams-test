extends Node

#
# TODO: MAKE ADRENALINE WORK RIGHT
# TODO ITEMS: 
# Instant health item
# Health over time item
# Adrenaline (remove swing cooldowns)
# Temporary damage increase
# Stamina restorer
#

func _adrenaline_use(player: CharacterBody3D, slot: GameItem):
	player.health = 200
	
	return true

func _health_stim_use(player: CharacterBody3D, slot: GameItem):
	player.heal(45, false)
	
	return true

## The list of items. Each item is a Dictionary with these possible key-values:[br][br]
##
## [code]combo_weapon[/code]: Can this weapon perform combos? Only works on melee weapons. [br]
## [code]ranged_weapon[/code]: Is this a ranged weapon? [br]
## [code]utility[/code]: Is this a utility item? [br]
## [br]
## [code]damage[/code]: The damage this weapon deals, particularly at the end of a combo for combo weapons. [br]
## [code]damage_mid_combo[/code]: The damage this weapon deals mid combo. [br]
## [code]damage_npc[/code]: The damage this weapon deals when wielded by an NPC. [br]
## [br]
## [code]swing_time[/code]: The time this weapon is swung for. [br]
## [code]swing_time_combo_finish[/code]: The time this weapon is swung for at the end of a combo. [br]
## [code]combo_timeout[/code]: The time after the end of a combo that this weapon can be swung 
##     for it to count as part of the same combo. [br]
## [br]
## [code]knockback[/code]: The knockback velocity, particularly at the end of a combo for combo weapons. [br]
## [code]knockback_mid_combo[/code]: The knockback velocity mid combo. [br]
## [code]stun_time[/code]: The length of time this weapon stuns an NPC. [br]
## [code]self_knockback[/code]: The knockback velocity on the player. Good for recoily weapons. [br]
## [br]
## [code]range[/code]: The range of this weapon's hitbox. [br]
## [code]width[/code]: The width of this weapon's hitbox. [br]
## [code]attack_swooshy[/code]: The attack effect of this weapon when swung. [br]
## [code]attack_swooshy_scale[/code]: The scale of the attack swooshy for this weapon. [br]
## [br]
## [code]woosh_sound[/code]: The sound this weapon makes when swinging it. [br]
## [code]hit_sound[/code]: The sound this weapon makes on hit. [br]
## [br]
## [code]projectile[/code]: For ranged weapons, the projectile that is used. [br]
## [code]recharge_time[/code]: The cooldown between attacks for this weapon. [br]
## [br]
## [code]use_sound[/code]: The sound that plays when using this item [br]
## [code]one_hand[/code]: Whether this item uses the one-handed hold animation or not. [br]
## [code]on_use[/code]: A lambda function that is ran on item use, with the following arguments: [br]
## [codeblock]
##     player: CharacterBody3D, # The player character.
##     item: Dictionary # The item that is being used.
## [/codeblock][br]
## If this function returns true, it will remove the item from the player's inventory.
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
		"value": 41,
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
		"value": 30,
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
		"value": 56,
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
		"value": 41,
	},
	"basic_handcannon": {
		"ranged_weapon": true,
		"damage": 100,
		"damage_npc": 20,
		"knockback": 2.5,
		"recharge_time": 10,
		"self_knockback": -7,
		"swing_time": 0.2,
		"projectile": preload("res://scenes/projectiles/bullet.tscn"),
		"woosh_sound": Sounds.list.woosh.handcannon,
		#"hit_sound": Sounds.list.hit.sword,
		
		"attack_swooshy": "pierce",
		"attack_swooshy_scale": Vector3(1.5, 1, 1),
		"value": 73,
	},
	
	"adrenaline": {
		"utility": true,
		"use_sound": Sounds.list.woosh.handcannon,
		"one_hand": true,
		
		"on_use": _adrenaline_use,
		"value": 11,
	},
	
	"health_stim": {
		"utility": true,
		"use_sound": Sounds.list.woosh.handcannon,
		"one_hand": true,
		
		"on_use": _health_stim_use,
		"description": "On use, +45% HP.",
		"value": 11,
	},
	
	"sticker": {
		"can_be_equipped": false,
	}
}

func get_weapon_info(weapon: GameItem, value: String):
	if (weapon.id == "sticker") and (value == "value"):
		return Stickers.list[weapon.sticker_id].value
		
	if (value == "fancy_name"):
		if weapon.id == "sticker":
			return Stickers.list[weapon.sticker_id].fancy_name
		
		var name = weapon.id.split("_")
		var result = ""
		
		for section in name:
			result += section.capitalize() + " "
		
		return result
	
	if (value == "description") and (weapon.id == "sticker"):
		return Stickers.list[weapon.sticker_id].description
		
	if value in Weapons.list[weapon.id]: 
		var return_value = Weapons.list[weapon.id][value]
		
		for sticker in weapon.stickers:
			var sticker_data = Stickers.list[sticker]
			
			if ("weapon_stat_modifiers" in sticker_data) and (value in sticker_data.weapon_stat_modifiers):
				return_value += sticker_data.weapon_stat_modifiers[value]
			if ("weapon_stat_multipliers" in sticker_data) and (value in sticker_data.weapon_stat_multipliers):
				return_value *= sticker_data.weapon_stat_multipliers[value]
				
			if (value == "value") and ("value" in sticker_data): return_value += sticker_data.value
			
		if (value == "value") and !weapon.is_for_sale: return_value = floori(return_value * 0.75)
				
		return return_value
	else: return null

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
