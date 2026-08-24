extends Node

## The list of sounds. Each sound is a Dictionary with theses possible key-values:[br][br]
##
## [code]list[/code]: The list of sound assets. [br]
## [code]volume[/code]: The volume of the sound effect. [br]
## [code]speed_variation[/code]: Sound effect speed/pitch will vary by a random number +- this amount. [br]
## [br]
## Sounds can be nested into further dictionaries for organization purposes.
var list = {
	"woosh": {
		"standard": {
			"list": [
				load("res://sounds/licensed/woosh/whoosh_swish_small_harsh_01.wav"),
				load("res://sounds/licensed/woosh/whoosh_swish_small_harsh_02.wav"),
				load("res://sounds/licensed/woosh/whoosh_swish_small_harsh_03.wav"),
				load("res://sounds/licensed/woosh/whoosh_swish_small_harsh_04.wav"),
				load("res://sounds/licensed/woosh/whoosh_swish_small_harsh_05.wav"),
			]
		},
		"handcannon": {
			"volume": 0.4,
			"list": [
				load("res://sounds/licensed/woosh/handcannon_shot_01.wav"),
				load("res://sounds/licensed/woosh/handcannon_shot_02.wav"),
				load("res://sounds/licensed/woosh/handcannon_shot_03.wav"),
				load("res://sounds/licensed/woosh/handcannon_shot_04.wav"),
			]
		},
		"knife": {
			"list": [
				load("res://sounds/licensed/woosh/whoosh_weapon_knife_swing_01.wav"),
				load("res://sounds/licensed/woosh/whoosh_weapon_knife_swing_02.wav"),
				load("res://sounds/licensed/woosh/whoosh_weapon_knife_swing_03.wav"),
				load("res://sounds/licensed/woosh/whoosh_weapon_knife_swing_04.wav"),
			]
		},
		"hammer": {
			"list": [
				load("res://sounds/licensed/woosh/whoosh_low_deep_01.wav"),
				load("res://sounds/licensed/woosh/whoosh_low_deep_02.wav"),
				load("res://sounds/licensed/woosh/whoosh_low_deep_03.wav"),
				load("res://sounds/licensed/woosh/whoosh_low_deep_04.wav"),
			]
		},
	},
	"hit": {
		"shield_break": {
			"speed_variation": 0.15,
			"volume": 0.8,
			"list": [
				load("res://sounds/hit/shield_break.mp3"),
			]
		},
		"heavy": {
			"volume": 0.8,
			"list": [
				load("res://sounds/licensed/hit/punch_heavy_huge_distorted_01.wav"),
				load("res://sounds/licensed/hit/punch_heavy_huge_distorted_02.wav"),
				load("res://sounds/licensed/hit/punch_heavy_huge_distorted_03.wav"),
				load("res://sounds/licensed/hit/punch_heavy_huge_distorted_04.wav"),
			]
		},
		"wood": {
			"volume": 0.8,
			"list": [
				load("res://sounds/licensed/hit/wood/impact_1.wav"),
				load("res://sounds/licensed/hit/wood/impact_2.wav"),
				load("res://sounds/licensed/hit/wood/impact_3.wav"),
				load("res://sounds/licensed/hit/wood/impact_4.wav"),
				load("res://sounds/licensed/hit/wood/impact_5.wav"),
				load("res://sounds/licensed/hit/wood/impact_6.wav"),
				load("res://sounds/licensed/hit/wood/impact_7.wav"),
				load("res://sounds/licensed/hit/wood/impact_8.wav"),
			]
		},
		"sword": {
			"speed_variation": 0.15,
			"volume": 0.7,
			"list": [
				load("res://sounds/licensed/hit/sword_impact_body.wav"),
			]
		},
		"knife": {
			"speed_variation": 0.15,
			"volume": 0.7,
			"list": [
				load("res://sounds/licensed/hit/knife_impact_body.wav"),
			]
		},
	},
	"slam_attack": {
		"speed_variation": 0.15,
		"volume": 0.7,
		"list": [
			load("res://sounds/licensed/hit/slam_attack.wav"),
		]
	},
	"collect_coin": {
		"speed_variation": 0.1,
		"volume": 0.5,
		"list": [
			load("res://sounds/licensed/collect_coin.wav"),
		]
	},
}

func get_sound_effect(sound_list: Dictionary):
	if sound_list.list.size() == 0: return
	
	var index = randi_range(0, sound_list.list.size() - 1)
	
	var sound = sound_list.list[index]
	
	return sound

## Play a sound effect on a provided sound player.[br][br]
## The sound argument must be either a Sounds.list entry, or an AudioStream.
func play(sound_player: AudioStreamPlayer3D, sound) -> void:
	var sound_data
	
	if (!sound_player): return
	
	if typeof(sound) == TYPE_DICTIONARY:
		sound_data = sound
		sound = get_sound_effect(sound_data)
	elif typeof(sound) == TYPE_OBJECT:
		pass
	else:
		assert(false, "Sound effect " + str(sound_player) + " is of wrong type!")
		
	if sound_data:
		if "speed_variation" in sound_data:
			sound_player.pitch_scale = 1 + randf_range(-sound_data.speed_variation, sound_data.speed_variation)
		else:
			sound_player.pitch_scale = 1
			
		if "volume" in sound_data:
			sound_player.volume_linear = sound_data.volume
		else:
			sound_player.volume_linear = 1
	else:
		sound_player.pitch_scale = 1
		sound_player.volume_linear = 1
		
	sound_player.stream = sound
	if sound_player is SoundEffectPlayer:
		sound_player.start()
	else:
		sound_player.play()
