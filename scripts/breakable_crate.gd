extends CharacterBody3D

var health = 35

@onready var game = get_parent().get_parent()
@onready var camera = game.get_node("PlayerCamera")
@onready var player = game.get_node("Player")

var hit_sound_override = Sounds.list.hit.wood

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
	
	if health <= 0.0:
		var pow = Effects.list.hit.crate_break.instantiate()
		game.add_child(pow)
		pow.global_position = global_position
		
		pow.play()
		
		queue_free()
		
	move_and_slide()
