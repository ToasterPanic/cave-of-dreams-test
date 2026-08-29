extends Sprite3D


func _on_interact_area_selection_entered() -> void:
	shaded = false


func _on_interact_area_selection_exited() -> void:
	shaded = true


func _on_interact_area_interact() -> void:
	Global.selected_map = Procgen.maps.test1
	get_tree().change_scene_to_file("res://scenes/game.tscn")
