extends Node3D

var update_timer = 0.1
@onready var player = $Player
@onready var camera = $PlayerCamera

var procgen_map = []
var gen_attempts = 0
var possible_procgens_base = []
var possible_procgens_current_run = []
var rooms = 0

enum {
	GENERATE_SUCCESS,
	GENERATE_GO_BACK,
	GENERATE_FAIL
}

func populate_room(room) -> void:
	if "populated" in room: return
	
	var procgen_item = room.item
		
	Global.devprint("[PROCGEN] Populating room #" + str(procgen_map.find(room)) + "...")
	
	if procgen_item.has_node("Spawns"):
		for n in procgen_item.get_node("Spawns").get_children():
			var enemy 
			if n.spawn_class: enemy = Procgen.create_npc_by_class(Procgen.spawn_classes[n.spawn_class])
			elif n.spawn_enemy: enemy = Global.enemies[n.spawn_enemy].instantiate()
			
			enemy.awake = false
			
			$Entities.add_child(enemy)
			
			enemy.global_position = n.global_position
			
			room.enemies.push_back(enemy)
			
	room.populated = true
	
	Global.devprint("          Success!")

## Adds a room resource as the next room.
func _procgen_add_next(room_resource: Resource, go_further: bool = false) -> int:
	var procgen_item = room_resource.instantiate()
	var entry = {
		"item": procgen_item,
		"enemies": [],
		"go_further": go_further,
		"last_room": null
	}
		
	add_child(procgen_item)
	
	if procgen_map.size() != 0:
		var last_end = procgen_map[procgen_map.size() - 1].item.get_node("ProceduralEnd")
		
		procgen_item.rotation = last_end.global_rotation
		
		var start_offset = procgen_item.get_node("ProceduralStart").global_position - procgen_item.global_position
				
		procgen_item.global_position = last_end.global_position - start_offset
	
		await get_tree().physics_frame
		await get_tree().physics_frame
		await get_tree().physics_frame
		await get_tree().physics_frame
		
		if procgen_item.get_node("RoomCollision").has_overlapping_areas():
			procgen_item.queue_free()
			return false
			
	if procgen_map.size() > 0:
		entry.last_room = procgen_map[procgen_map.size() - 1]
		entry.last_room.next_room = entry
		
	procgen_map.push_back(entry)
			
	gen_attempts = 0
	possible_procgens_current_run = []
	
	return true
	
			
func _spawn_at_cursor(spawn) -> void:
	var from = camera.project_ray_origin(player.mouse_pos)
	var to = camera.project_ray_normal(player.mouse_pos) * 256
	
	$Player/CursorFinder.global_position = from
	$Player/CursorFinder.target_position = to
	$Player/CursorFinder.force_raycast_update()
	
	var hit_position = $Player/CursorFinder.get_collision_point()
	
	if hit_position: 
		if !(spawn is Node3D):
			spawn = spawn.instantiate()
			
		spawn.global_position = hit_position + Vector3(0, 0.1, 0)
		$Entities.add_child(spawn)
			
func _cmd_spawn(spawn: String) -> void:
	if !(spawn in Global.enemies):
		LimboConsole.error("Cannot spawn " + spawn + " as it does not exist!")
		return
		
	var spawn_resource = Global.enemies[spawn]
	_spawn_at_cursor(spawn_resource)
			
func _cmd_spawn_class(spawn_class: String) -> void:
	if !(spawn_class in Procgen.spawn_classes):
		LimboConsole.error("Cannot spawn class " + spawn_class + " as it does not exist!")
		return
		
	var npc = Procgen.create_npc_by_class(Procgen.spawn_classes[spawn_class])
	_spawn_at_cursor(npc)
			
func _ready() -> void:
	LimboConsole.register_command(_cmd_spawn_class, "spawn_class", "Spawns an entity by spawnclass.")
	LimboConsole.register_command(_cmd_spawn, "spawn", "Spawns an entity by name.")
	
	var rooms = 0
	var room_goal = 20
	var max_room_attempts = 5
	var set_go_further = false
	var selected_map = Procgen.maps.test1
	
	Global.print("[PROCGEN] Generating rooms... [1/3]")
	
	procgen_map = []
	var procgen_rooms = []
	var room_type_index = -1
	var rooms_left = 0
	
	while procgen_rooms.size() < room_goal:
		procgen_rooms.push_back({
			"type": null,
			"attempts": 0,
			
			"last_tunnel": null,
			"next_tunnel": null,
		})
	
	var current_room = 0
	
	while current_room < procgen_rooms.size():
		var this_room = procgen_rooms[current_room]
		
		var result = await _procgen_add_next(load("res://scenes/procgens/test1/item_" + str(randi_range(2, 3)) + ".tscn"))
		
		if result:
			result = await _procgen_add_next(load("res://scenes/procgens/test1/tunnel.tscn"))
			
			if !result:
				var end_index = procgen_map.size() - 1
				
				var end_room = procgen_map[end_index]
				
				end_room.item.queue_free()
				procgen_map.remove_at(end_index)
				
				
		if result:
			current_room += 1
		else:
			this_room.attempts += 1
			
			if this_room.attempts >= max_room_attempts:
				Global.devprint("[PROCGEN] Max attempts, backtracking!")
				
				var end = false
				
				while !end:
					var end_index = procgen_map.size() - 1
					
					if end_index == -1: break
				
					var end_room = procgen_map[end_index]
					
					end_room.item.queue_free()
					procgen_map.remove_at(end_index)
					
					if (!end_room.go_further):
						var end_rooms_index = (end_index - 1) / 2.0
						
						if end_rooms_index < 0: continue
						if end_rooms_index != floori(end_rooms_index): break
						
						procgen_rooms[end_rooms_index].attempts += 1
						
						if procgen_rooms[end_rooms_index].attempts < max_room_attempts: end = true
		
	
		await get_tree().physics_frame
		await get_tree().physics_frame
	
		await get_tree().physics_frame
		await get_tree().physics_frame
	
		await get_tree().physics_frame
		await get_tree().physics_frame
	
		await get_tree().physics_frame
		await get_tree().physics_frame
	
		await get_tree().physics_frame
		await get_tree().physics_frame
	
		await get_tree().physics_frame
		await get_tree().physics_frame
	
		await get_tree().physics_frame
		await get_tree().physics_frame
	
		await get_tree().physics_frame
		await get_tree().physics_frame
		
	$Navmesh.bake_navigation_mesh(true)
	
	Global.print("[PROCGEN] Preparing rooms... [2/3]")
	
	for room in procgen_map:
		var procgen_item = room.item
		
		procgen_item.set_meta("parent_entry", room)
		
		room.has_aggro_zone = procgen_item.has_node("AggroZone")
		if room.has_aggro_zone:
			procgen_item.get_node("AggroZone").body_entered.connect(func (body): if body == player: for n in room.enemies: n.awake = true )
				
		if procgen_item.has_node("CameraZones"):
			room.camera_zones = []
			for n in procgen_item.get_node("CameraZones").get_children():
				room.camera_zones.push_back(n)
				
				var pos = n.global_position
				var rot = n.global_rotation
				procgen_item.get_node("CameraZones").remove_child(n)
				$CameraZones.add_child(n)
				
				n.set_meta("parent_room", procgen_item)
				
				n.global_position = pos
				n.global_rotation = rot
	
	if $Navmesh.is_baking(): 
		Global.print("[PROCGEN] Waiting for navigation mesh... [3/3]")
		await $Navmesh.bake_finished
		Global.print("[PROCGEN] Navigation mesh generation finished!")
	else:
		Global.print("[PROCGEN] Navigation mesh generation is already done! [3/3]")
	
	Global.print("[PROCGEN] Generation complete!")
	

var current_room_entry = null

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	update_timer -= delta
	
	if player.state == player.STATE_TUNNEL_TRANSITION:
		$UI/FadeEffect.size = get_viewport().get_visible_rect().size
		$UI/FadeEffect.anchor_left = 0.5
		$UI/FadeEffect.anchor_right = 0.5
		$UI/FadeEffect.anchor_top = 0.5
		$UI/FadeEffect.anchor_bottom = 0.5
		$UI/FadeEffect.offset_left = -$UI/FadeEffect.size.x / 2
		$UI/FadeEffect.offset_right = $UI/FadeEffect.size.x / 2
		$UI/FadeEffect.offset_top = -$UI/FadeEffect.size.y / 2
		$UI/FadeEffect.offset_bottom = $UI/FadeEffect.size.y / 2
		
		var height = $UI/FadeEffect.material.get_shader_parameter("height")
		var alpha = $UI/FadeEffect.material.get_shader_parameter("alpha")
		
		if player.transition_time_to_switch_camera != INF:
			$UI/FadeEffect.rotation_degrees = 0
			
			var time_total = player.transition_data.transition_time / 2.0
			var time_until = player.state_timer - time_total
			
			height = ((time_until / time_total) * -2.0) + 1
			
			alpha = 1
		else:
			var time_total = player.transition_data.transition_time / 2.0
			var time_until = player.state_timer
			
			alpha = (time_until / time_total)
			
		$UI/FadeEffect.material.set_shader_parameter("alpha", alpha)
		$UI/FadeEffect.material.set_shader_parameter("height", height)
		
	$UI/Hotbar/Bars/Health/Bar.value = player.health
	$UI/Hotbar/Bars/Stamina/Bar.value = player.stamina
	
	if update_timer <= 0:
		update_timer = 0.1
		
		$UI/FPS.text = str(Engine.get_frames_per_second()) + " FPS"
		
		var item_buttons = $UI/Hotbar/Items.get_children()
		
		var current_camera_zone = $PlayerCamera.current_zone
		
		current_room_entry = null
		
		$WorldEnvironment.environment.volumetric_fog_enabled = !Global.fullbright
		$PlayerCamera/Fullbright.visible = Global.fullbright
		
		if current_camera_zone and current_camera_zone.has_meta("parent_room"):
			var current_room = current_camera_zone.get_meta("parent_room")
			if current_room and current_room.has_meta("parent_entry"): 
				current_room_entry = current_room.get_meta("parent_entry")
				
				
		if !Global.visual_optimization:
			for n in procgen_map:
				n.item.visible = true
		elif current_room_entry:
			var current_room_index = procgen_map.find(current_room_entry)
			
			var i = 0
			
			for n in procgen_map:
				if abs(current_room_index - i) > 1:
					n.item.visible = false
				else:
					n.item.visible = true
				
				i = i + 1
		else:
			for n in procgen_map:
				if n.item.global_position.distance_squared_to(player.global_position) > (128 ^ 2):
					n.item.visible = false
				else:
					n.item.visible = true
				
		var i = 0
		
		for n in player.slots:
			if item_buttons.size() <= i:
				var button = preload("res://scenes/ui/item_button.tscn").instantiate()
				button.weapon = player.slots[i]
				button.player = player
				
				$UI/Hotbar/Items.add_child(button)
				
				button.started = true
			elif item_buttons[i].weapon != player.slots[i]:
				item_buttons[i].weapon = player.slots[i]
				
			i += 1
