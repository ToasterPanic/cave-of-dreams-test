extends Sprite3D

## The offset from the hit point of the raycast.
## If this value isn't added, the shadow will z-fight with the ground, which is bad.
const hit_offset = Vector3(0, 0.001, 0)

func _process(delta: float) -> void:
	var hit_point = $Floorcast.get_collision_point()
	
	if $Floorcast.is_colliding(): 
		visible = true
		global_position = hit_point + hit_offset
		$Floorcast.position = -position
	else: visible = false
