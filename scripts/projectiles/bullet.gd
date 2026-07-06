extends Node3D

## The creator of this projectile.
var creator = null
## The damage this projectile deals.
var damage = 100

func pow() -> void:
	var going = true
	
	while going:
		$Hit.force_raycast_update()
		var hit = $Hit.get_collider()
		
		if hit and (hit == creator):
			pass
		elif not hit: 
			break
		elif "health" in hit:
			hit.health -= damage
			
			var pow = Effects.list.hit.pow.instantiate()
			get_parent().add_child(pow)
			pow.global_position = hit.global_position
			
			pow.play()
			
			if "on_knockback" in hit: hit.on_knockback()
		else:
			break
			
		$Hit.add_exception(hit)
		
	$Hit.force_raycast_update()
	var final_point = $Hit.get_collision_point()
	
	$Line.position.z = -(final_point - global_position).length() / 2.0
	$Line.height = (final_point - global_position).length()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	$Line.radius -= delta * 0.2
	
	if $Line.radius <= 0.001: queue_free()
