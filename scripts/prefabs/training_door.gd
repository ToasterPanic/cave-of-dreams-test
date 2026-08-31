extends Sprite3D

@onready var game = get_tree().current_scene

var timer: float = -2.0

func _on_interact_area_selection_entered() -> void:
	shaded = false


func _on_interact_area_selection_exited() -> void:
	shaded = true

func _on_interact_area_interact() -> void:
	timer = -0.999
	
	await get_tree().create_timer(1.1).timeout
	
	Global.selected_map = load("res://scenes/maps/training.tscn")
	get_tree().change_scene_to_file("res://scenes/game.tscn")

func _process(delta: float) -> void:
	if timer == -2.0: return
	
	timer += delta * 2.0
	
	game.get_node("UI/FadeEffect").material.set_shader_parameter("alpha", 1.0)
	game.get_node("UI/FadeEffect").material.set_shader_parameter("height", timer)
