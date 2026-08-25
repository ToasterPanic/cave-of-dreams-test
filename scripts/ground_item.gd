extends CharacterBody3D

@onready var game = get_tree().current_scene
@onready var camera = game.get_node("PlayerCamera")
@onready var player = game.get_node("Player")

const distance_to_allow_interaction: float = 2.0 * 2.0
const ground_item: bool = true

## The item that this entity corresponds to.
@export var item = {
	"id": "basic_hammer",
	"cooldown": 0,
}

func equip() -> void:
	var old_item = item
	
	item = player.current_weapon
	
	player.slots[player.current_slot] = old_item
	
	player.set_weapon(old_item)
	
func pick_up() -> void:
	queue_free()
	
func _physics_process(delta: float) -> void:
	$Body.look_at(player.camera.global_position)
	$Body.rotation.x = 0
	
	if player.global_position.distance_squared_to(global_position) < distance_to_allow_interaction:
		$Body.shaded = false
	else:
		$Body.shaded = true
	
	if not is_on_floor():
		velocity += get_gravity() * delta
	else:
		velocity.x *= 0.8
		velocity.z *= 0.8
		
	move_and_slide()
