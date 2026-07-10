extends Node

## The list of effect scenes.
const list = {
	"attack_swooshy": {
		"slash": preload("res://scenes/effects/attack_swooshy/slash.tscn"),
		"pierce": preload("res://scenes/effects/attack_swooshy/pierce.tscn"),
		"slam_attack": preload("res://scenes/effects/attack_swooshy/slam_attack.tscn")
	},
	"hit": {
		"pow": preload("res://scenes/effects/hit/pow.tscn"),
		"shield_break": preload("res://scenes/effects/hit/shield_break.tscn")
	},
	"ranged_target": preload("res://scenes/effects/ranged_target.tscn")
}
