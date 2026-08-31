extends Camera3D

#
# TODO: This script is fucked and horrible. It needs heavy documentation.
#

## The root node of the main scene.
@onready var game = get_parent()
## The camera zones parent node.
@onready var camera_zones = game.get_node("CameraZones")
## The player character.
@onready var player = game.get_node("Player")
## The camera's offset from the player.
@onready var offset = position - player.position

## THe current camera point to use.
var camera_point = null
## Tte current camera zone to use.
var current_zone = null

## Amount of camera shake. Decreases over time.
var camera_shake := 0.0

## Player's position.
@onready var player_position: Vector3 = player.global_position
## Player's position since last process.
@onready var last_position: Vector3 = player.global_position

## Freecam rotation sensitivty.
const freecam_sensitivity = 0.005

func _ready() -> void:
	pass
	
func _input(event) -> void:
	if not event is InputEventMouseMotion:
		return
		
	if Global.freecam:
		rotation.y -= event.relative.x * freecam_sensitivity
		rotation.x -= event.relative.y * freecam_sensitivity
		
		if rotation_degrees.x < -89.99: rotation_degrees.x = -89.99
		if rotation_degrees.x > 89.99: rotation_degrees.x = 89.99
		
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		
func set_camera_zone(zone: Area3D) -> void:
	offset = zone.get_node("Offset/Camera").global_position - zone.get_node("Offset").global_position
	camera_point = zone.get_node("Offset/Camera")
	
	current_zone = zone
	
#func _physics_process(delta: float) -> void:
#	pass
	#player_position = last_position
	#last_position = player.global_position

func _physics_process(delta: float) -> void:
	player_position = player.global_position
	
	if Global.freecam:
		camera_point = null
		current_zone = null
		
		var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
		var y_dir := Input.get_axis("dodge", "jump")
		var direction = (global_transform.basis * Vector3(input_dir.x, y_dir, input_dir.y)).normalized()
		
		
		global_position += direction * 25 * delta
		
		return
	
	if camera_point:
		fov = camera_point.fov
		
		if game.get_node("UI/Inventory").visible: fov /= 2.0
		if player.state == player.STATE_DEATH: fov /= 2.0
		
		if camera_point.camera_zone_type == camera_point.CameraZoneType.MOVING:
			var goal_position = player.get_node("Collision").global_position + offset  
	
			if Global.smooth_camera_movement or true: 
				global_position += (goal_position - global_position) * min(delta * 4.0, 1.0)
				#global_position.y = goal_position.y
			else: global_position = goal_position
			
			camera_point.look_at(camera_point.get_parent().global_position)
			
			rotation = camera_point.global_rotation
	
			var origin = camera_point.global_transform.origin
			var new_basis = Basis.from_euler(rotation * Vector3(0, 1, 0))
			var new_transform = get_global_transform()
			new_transform.basis = new_basis
			
			var offset_from_camera_point = new_transform.affine_inverse() * origin
			var offset_no_fuckery = camera_point.global_position - global_position
			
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
		elif camera_point.camera_zone_type == camera_point.CameraZoneType.ROTATING:
			global_position = camera_point.global_position
			
			var look_angle = Basis.looking_at(player_position - global_position).orthonormalized().get_euler()
			global_rotation = Vector3(
				lerp_angle(global_rotation.x, look_angle.x, min(delta * 4, 1.0)),
				lerp_angle(global_rotation.y, look_angle.y, min(delta * 4, 1.0)),
				lerp_angle(global_rotation.z, look_angle.z, min(delta * 4, 1.0))
			)

			#print(camera_point.global_rotation)
			
			var should_swap = (camera_point.global_rotation.y < 0)
			
			var min_angles = (camera_point.global_transform.basis * Basis.from_euler(Vector3(
				deg_to_rad(camera_point.max_x.x),
				deg_to_rad(camera_point.max_y.x),
				deg_to_rad(camera_point.max_z.x)
			))).get_euler()
			
			var max_angles = (camera_point.global_transform.basis * Basis.from_euler(Vector3(
				deg_to_rad(camera_point.max_x.y),
				deg_to_rad(camera_point.max_y.y),
				deg_to_rad(camera_point.max_z.y)
			))).get_euler()
			
			# This keeps values sane so there isn't more than a 2PI's distance between them
			min_angles.y = wrapf((min_angles.y), -PI, PI)
			max_angles.y = wrapf((max_angles.y), -PI, PI)
			
			if (camera_point.max_x.x != -INF) and (rotation.x < min_angles.x):
				rotation.x = min_angles.x
			
			if (camera_point.max_x.y != -INF) and (rotation.x > max_angles.x):
				rotation.x = max_angles.x
			
			if (camera_point.max_y.x != -INF) and (rotation.y < min_angles.y):
				rotation.y = min_angles.y
				
			
			if (camera_point.max_y.y != -INF) and (rotation.y > max_angles.y):
				rotation.y = max_angles.y
			
			if (camera_point.max_z.x != -INF) and (rotation.z < min_angles.z):
				rotation.z = min_angles.z
			
			if (camera_point.max_z.y != -INF) and (rotation.z > max_angles.z):
				rotation.z = max_angles.z
				
	var last_camera_point = camera_point
	
	for n in camera_zones.get_children(): if player in n.get_overlapping_bodies(): set_camera_zone(n)
			
	h_offset = randf_range(-camera_shake, camera_shake)
	v_offset = randf_range(-camera_shake, camera_shake)
	
	camera_shake -= 1.5 * delta
	if camera_shake < 0: camera_shake = 0
	#if (last_camera_point != null) and (last_camera_point != camera_point):
		#player.direction_comfort_timer = 0.5
