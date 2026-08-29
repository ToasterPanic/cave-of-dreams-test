extends Node3D

## The spawn class to use when spawning enemies. Higher priority than spawn_enemy.
@export var spawn_class = ""

## The enemy to spawn.
@export var spawn_enemy = "dreamer"

## The properties to apply to an enemy. Use strings for keys, and any value for attributes.
@export var properties: Dictionary = {}

# Hide the icon in-game
func _ready() -> void: $Icon.visible = false

func _process(delta: float) -> void:
	if !Engine.is_editor_hint(): return
