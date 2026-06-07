@tool
extends Sprite3D

@export var max_x = Vector2(-INF, INF)
@export var max_y = Vector2(-INF, INF)
@export var max_z = Vector2(-INF, INF)

func _process(delta: float) -> void:
	var max_left = max_x.x
	var max_right = max_x.y
	
	var basis_edited = Basis.from_euler(rotation * Vector3(0, 1, 0))
	
	var x_a = global_position
	x_a += basis_edited * Vector3(max_left, 0, 0)
	
	var x_b = global_position
	x_b += basis_edited * Vector3(max_right, 0, 0)
	
	var max_down = max_y.x
	var max_up = max_y.y
	
	var y_a = global_position
	y_a -= basis_edited * Vector3(0, max_down, 0)
	
	var y_b = global_position
	y_b -= basis_edited * Vector3(0, max_up, 0)
	
	var max_forward = max_z.y
	var max_backward = max_z.x
	
	var z_a = global_position
	z_a += basis_edited * Vector3(0, 0, max_backward)
	
	var z_b = global_position
	z_b += basis_edited * Vector3(0, 0, max_forward)
	
	if !((max_x.x == -INF) and (max_x.y == INF)):
		if (max_x.x == -INF):
			x_a = global_position
		elif (max_x.y == INF):
			x_b = global_position
			
		DebugDraw3D.draw_line(x_a, x_b, Color(1, 0, 0))
		
	if !((max_y.x == -INF) and (max_y.y == INF)):
		if (max_y.x == -INF):
			y_a = global_position
		elif (max_y.y == INF):
			y_b = global_position
			
		DebugDraw3D.draw_line(y_a, y_b, Color(0, 1, 0))
		
	if !((max_z.x == -INF) and (max_z.y == INF)):
		if (max_z.x == -INF):
			z_a = global_position
		elif (max_z.y == INF):
			z_b = global_position
			
		DebugDraw3D.draw_line(z_a, z_b, Color(0, 0, 1))
	
	visible = true
	
