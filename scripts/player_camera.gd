extends Camera3D

@onready var game = get_parent()
@onready var camera_zones = game.get_node("CameraZones")
@onready var player = game.get_node("Player")
@onready var offset = position - player.position
var camera_point = null

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	var goal_position = player.get_node("Collision").global_position + offset  
	
	global_position = lerp(global_position, goal_position, min(delta * 4, 1.0))
	
	if camera_point:
		var origin = camera_point.global_transform.origin
		var new_basis = Basis.from_euler(rotation * Vector3(0, 1, 0))
		var new_transform = get_global_transform()
		new_transform.basis = new_basis
		
		var offset_from_camera_point = new_transform.affine_inverse() * origin
		
		#print(offset_from_camera_point)
		
		if (camera_point.max_x.x != -INF) and (offset_from_camera_point.x < camera_point.max_x.x):
			var distance = offset_from_camera_point.x - camera_point.max_x.x
			
			global_position += camera_point.global_transform.basis * Vector3(distance, 0, 0)
			
		if (camera_point.max_x.y != INF) and (offset_from_camera_point.x > camera_point.max_x.y):
			var distance = offset_from_camera_point.x - camera_point.max_x.y
			
			global_position += camera_point.global_transform.basis * Vector3(distance, 0, 0)
		
		if (camera_point.max_y.x != -INF) and (offset_from_camera_point.y < camera_point.max_y.x):
			var distance = offset_from_camera_point.y - camera_point.max_y.x
			
			global_position += camera_point.global_transform.basis * Vector3(0, distance, 0)
			
		if (camera_point.max_y.y != INF) and (offset_from_camera_point.y > camera_point.max_y.y):
			var distance = offset_from_camera_point.y - camera_point.max_y.y
			
			global_position += camera_point.global_transform.basis * Vector3(0, distance, 0) 
		
		if (camera_point.max_z.x != -INF) and (offset_from_camera_point.z < camera_point.max_z.x):
			var distance = offset_from_camera_point.z - camera_point.max_z.x
			
			global_position += camera_point.global_transform.basis * Vector3(0, 0, distance)
			
		if (camera_point.max_z.y != INF) and (offset_from_camera_point.z > camera_point.max_z.y):
			var distance = offset_from_camera_point.z - camera_point.max_z.y
			
			global_position += camera_point.global_transform.basis * Vector3(0, 0, distance) 
	
	for n in camera_zones.get_children():
		if player in n.get_overlapping_bodies():
			offset = n.get_node("Offset/Camera").global_position - n.get_node("Offset").global_position
			n.get_node("Offset/Camera").look_at(n.get_node("Offset").global_position)
			rotation = n.get_node("Offset/Camera").global_rotation
			camera_point = n.get_node("Offset/Camera")
