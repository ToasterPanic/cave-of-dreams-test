extends CharacterBody3D

@onready var game = get_parent().get_parent()
@onready var camera = game.get_node("PlayerCamera")
@onready var player = game.get_node("Player")

## The item that this entity corresponds to.
var item = {
	"id": "basic_hammer",
	"cooldown": 0,
}

func _ready() -> void:
	pass

func _physics_process(delta: float) -> void:
	$Body.look_at(player.camera.global_position)
	$Body.rotation.x = 0
	
	if not is_on_floor():
		velocity += get_gravity() * delta
	else:
		velocity.x *= 0.8
		velocity.z *= 0.8
		
	move_and_slide()
