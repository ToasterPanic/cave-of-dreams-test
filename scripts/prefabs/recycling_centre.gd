extends Sprite3D

@onready var game = get_tree().current_scene

func _on_interact_area_selection_entered() -> void:
	shaded = false


func _on_interact_area_selection_exited() -> void:
	shaded = true


func _on_interact_area_interact() -> void:
	game.inventory_mode = game.InventoryMode.RECYCLING
	game.select_window(game.get_node("UI/Inventory"))
