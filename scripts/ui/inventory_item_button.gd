extends Button

var weapon: GameItem
var started = false
var in_inventory: bool = true

const inventory_item_button: bool = true

@onready var game = get_tree().current_scene
@onready var player = game.get_node("Player")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if !started: return
	
	var icon = weapon.get_icon()
	
	$Sprite.texture = icon.resource
	$Sprite.offset_transform_scale = Vector2(icon.scale, icon.scale)
	
	

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_LEFT:
				if (
					is_same(Weapons.get_weapon_info(weapon, "can_be_equipped"), false)
				): return
				
				if in_inventory:
					PlayerInfo.inventory.erase(weapon)
					PlayerInfo.hotbar.push_back(weapon)
				else:
					PlayerInfo.hotbar.erase(weapon)
					PlayerInfo.inventory.push_front(weapon)
					
				if player.current_slot != 0: player.current_slot -= 1
					
				player.set_weapon_from_slot(player.current_slot)
					
				queue_free()
			MOUSE_BUTTON_RIGHT:
				if game.inventory_mode != game.InventoryMode.RECYCLING: return
				if !in_inventory: return
				
				PlayerInfo.inventory.erase(weapon)
				
				PlayerInfo.currency += Weapons.get_weapon_info(weapon, "value") * 0.85
				game.currency_counter_timer = 0.5
					
				queue_free()
					
