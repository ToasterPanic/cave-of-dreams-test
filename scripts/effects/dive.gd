extends Sprite3D

func play(initial_point: Vector3, final_point: Vector3) -> void:
	global_position = initial_point + ((final_point - initial_point) / 2.0)
	scale.z = (final_point - initial_point).length() * 2.0 # x2 because size is 0.5m
	
	rotation.z = randf_range(-3.0, 3.0)
	
	look_at(final_point)
	
	$AnimationPlayer.play("go_away")
	
	await $AnimationPlayer.animation_finished
	
	queue_free()
