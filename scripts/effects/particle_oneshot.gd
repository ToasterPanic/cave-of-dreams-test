extends CPUParticles3D

func play() -> void:
	emitting = true
	
	await finished
	
	queue_free()
