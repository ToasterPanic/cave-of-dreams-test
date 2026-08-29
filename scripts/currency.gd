extends CharacterBody3D

@onready var game = get_tree().current_scene
@onready var camera = game.get_node("PlayerCamera")
@onready var player = game.get_node("Player")

## The amount of currency in this.
var amount: int = 1

var physics_only_timer: float = 0.5

const follow_distance = 4.0 * 4.0
const fast_follow_distance = 1.5 * 1.5
const pickup_distance = 0.5 * 0.5

func _ready() -> void:
	pass

func _physics_process(delta: float) -> void:
	$Body.look_at(player.camera.global_position)
	$Body.rotation.x = 0
	
	$Body.modulate = Global.currency_sizes[amount]
	
	if physics_only_timer <= 0.0 and (player.global_position.distance_squared_to(global_position) < follow_distance):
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
			
			game.currency_counter_timer = 2.0
			game.get_node("UI/CurrencyCounter").offset_transform_scale.x = 1.25
			game.get_node("UI/CurrencyCounter").offset_transform_scale.y = 1.25
			game.get_node("UI/CurrencyCounter").offset_transform_rotation = randf_range(-0.2, 0.2)
			
			Global.player_currency += amount
			
			queue_free()
	else:
		physics_only_timer -= delta
		
		velocity.x *= 0.9
		velocity.z *= 0.9
		velocity += get_gravity() * delta
		
		
	move_and_slide()
