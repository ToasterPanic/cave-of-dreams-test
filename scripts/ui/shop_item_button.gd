extends Button

@export var weapon: GameItem = GameItem.new({
	"id": "sticker",
	"sticker_id": "blue"
})
var started = true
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
	if $CurrencyValue: $CurrencyValue.text = str(Weapons.get_weapon_info(weapon, "value")) + "c"

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_LEFT:
				if PlayerInfo.currency < Weapons.get_weapon_info(weapon, "value"): return
				
				PlayerInfo.currency -= Weapons.get_weapon_info(weapon, "value")
				PlayerInfo.inventory.push_front(weapon)
				
				weapon.is_for_sale = false
				
				queue_free()
				
				game.currency_counter_timer = 1.0
