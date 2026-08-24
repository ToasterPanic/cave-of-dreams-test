extends CharacterBody3D

@onready var game = get_parent().get_parent()
@onready var camera = game.get_node("PlayerCamera")
@onready var player = game.get_node("Player")

## The amount of currency in this.
var amount: float = 1.0

const follow_distance = 4.0 * 4.0
const fast_follow_distance = 2.0 * 2.0
const pickup_distance = 0.5 * 0.5

func _ready() -> void:
	pass

func _physics_process(delta: float) -> void:
	$Body.look_at(player.camera.global_position)
	$Body.rotation.x = 0
	
	if player.global_position.distance_squared_to(global_position) < follow_distance:
		if player.global_position.distance_squared_to(global_position) < fast_follow_distance:
			velocity = global_position.direction_to(player.global_position) * delta * 200
		else:
			velocity += global_position.direction_to(player.global_position) * delta * 8
		
		if player.global_position.distance_squared_to(global_position) < pickup_distance:
			var particle = Effects.list.currency_acquire.instantiate()
			
			game.add_child(particle)
			
			particle.global_position = global_position
			particle.play()
			
			var sound = SoundEffectPlayer.new()
			
			game.add_child(sound)
			
			sound.global_position = global_position
			sound.delete_on_end = true
			
			Sounds.play(sound, Sounds.list.collect_coin)
			
			queue_free()
	else:
		velocity.x *= 0.8
		velocity.z *= 0.8
		velocity += get_gravity() * delta
		
		
	move_and_slide()
