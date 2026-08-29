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
	
	$Sprite.texture = load("res://textures/weapons/inhands/" + weapon.id + ".png")


func _on_pressed() -> void:
	if in_inventory:
		Global.player_inventory.erase(weapon)
		player.slots.push_back(weapon)
	else:
		player.slots.erase(weapon)
		Global.player_inventory.push_front(weapon)
		
	if player.current_slot != 0: player.current_slot -= 1
		
	player.set_weapon_from_slot(player.current_slot)
		
	queue_free()
