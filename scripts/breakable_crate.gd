extends CharacterBody3D

var health = 35

@onready var game = get_tree().current_scene
@onready var camera = game.get_node("PlayerCamera")
@onready var player = game.get_node("Player")

var hit_sound_override = Sounds.list.hit.wood
var currency_amount: float = 10.0
var item_contents: Array = [
	{
		"id": "basic_hammer",
		"cooldown": 0,
	}
]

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
		
		if currency_amount > 0.0:
			for i in currency_amount:
				var object = preload("res://scenes/living/currency.tscn").instantiate()
				
				game.add_child(object)
				object.global_position = global_position
				
				object.velocity = Vector3(
					randf_range(-1, 1),
					randf_range(-1, 1),
					randf_range(-1, 1),
				).normalized() * 5.0
		
		if item_contents.size() > 0:
			for item in item_contents:
				var object = preload("res://scenes/living/ground_item.tscn").instantiate()
				
				object.item = item
				
				game.add_child(object)
				object.global_position = global_position
				
				object.velocity = Vector3(
					randf_range(-1, 1),
					randf_range(-1, 1),
					randf_range(-1, 1),
				)
		
		queue_free()
		
	move_and_slide()
