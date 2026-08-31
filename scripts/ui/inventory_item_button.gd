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
	
	if game.inventory_mode == game.InventoryMode.APPLY_STICKER:
		if Stickers.is_compatible(weapon, game.inventory_apply_sticker_item.sticker_id): modulate.a = 1.0
		else: modulate.a = 0.1
	else:
		modulate.a = 1.0

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_LEFT:
				if game.inventory_mode == game.InventoryMode.APPLY_STICKER:
					if !Stickers.is_compatible(weapon, game.inventory_apply_sticker_item.sticker_id): return
					
					weapon.stickers.push_back(game.inventory_apply_sticker_item.sticker_id)
					PlayerInfo.inventory.erase(game.inventory_apply_sticker_item)
					
					game.inventory_mode = game.InventoryMode.DEFAULT
					
					return
					
				if (
					is_same(Weapons.get_weapon_info(weapon, "can_be_equipped"), false)
				): return
				
				if in_inventory:
					var hotbar_counts = PlayerInfo.get_hotbar_counts()
					
					if Weapons.get_weapon_info(weapon, "utility"):
						if hotbar_counts.other >= 2: return
					else:
						if hotbar_counts.weapon >= 2: return
						
					PlayerInfo.inventory.erase(weapon)
					PlayerInfo.hotbar.push_back(weapon)
				else:
					PlayerInfo.hotbar.erase(weapon)
					PlayerInfo.inventory.push_front(weapon)
					
				if player.current_slot != 0: player.current_slot -= 1
					
				player.set_weapon_from_slot(player.current_slot)
					
				queue_free()
			MOUSE_BUTTON_RIGHT:
				if game.inventory_mode == game.InventoryMode.RECYCLING:
					if !in_inventory: return
					
					PlayerInfo.inventory.erase(weapon)
					
					PlayerInfo.currency += Weapons.get_weapon_info(weapon, "value") * 0.85
					game.currency_counter_timer = 0.5
						
					queue_free()
				elif weapon.id == "sticker":
					
					game.inventory_mode = game.InventoryMode.APPLY_STICKER
					game.inventory_apply_sticker_item = weapon
						
