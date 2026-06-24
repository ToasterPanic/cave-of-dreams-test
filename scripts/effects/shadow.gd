extends Sprite3D

const hit_offset = Vector3(0, 0.001, 0)

func _process(delta: float) -> void:
	var hit_point = $Floorcast.get_collision_point()
	
	if $Floorcast.is_colliding(): 
		visible = true
		global_position = hit_point + hit_offset
		$Floorcast.position = -position
	else: visible = false
