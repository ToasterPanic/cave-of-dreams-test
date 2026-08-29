extends CharacterBody3D

var health = 35

@onready var game = get_tree().current_scene
@onready var camera = game.get_node("PlayerCamera")
@onready var player = game.get_node("Player")

var hit_sound_override = Sounds.list.hit.wood
var currency_amount: float = 45.0
var item_contents: Array[GameItem] = []
var loot_table = Procgen.crate_loot_tables.mid_1

func _ready() -> void:
	print("BUIT")
	currency_amount = randi_range(loot_table.currency_minimum, loot_table.currency_maximum)
	
	if "compiled_items" in loot_table:
		var item = loot_table.compiled_items.pick_random()
		
		if !item: return
		
		var item_object = GameItem.new({
			"id": item.id
		})
		
		if "stickers" in loot_table:
			var failures = 0
			var i = 0
			while i < loot_table.sticker_count:
				if failures > 75: break
				if randf() > loot_table.sticker_chances[i]: break
				
				var sticker = loot_table.stickers.pick_random()
				
				if item_object.stickers.has(sticker): failures += 1; continue
				if !Stickers.is_compatible(item_object, sticker): failures += 1; continue
				
				item_object.stickers.push_front(sticker)
				
				i += 1
		
		item_contents.push_front(item_object)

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
			var size = 100
			var currency_class_keys = Global.currency_sizes.keys()
			while currency_amount > 0:
				while size > currency_amount:
					var index = currency_class_keys.find(size)
					size = currency_class_keys[index - 1]
					
				var object = preload("res://scenes/living/currency.tscn").instantiate()
				
				game.add_child(object)
				object.global_position = global_position
				object.amount = size
					
				object.velocity = Vector3(
					randf_range(-1, 1),
					randf_range(-1, 1),
					randf_range(-1, 1),
				).normalized() * 5.0
				
				currency_amount -= size
		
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
