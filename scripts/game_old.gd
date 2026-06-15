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

func _procgen_add_next(room_resource: Resource, go_further: bool = false) -> int:
	Global.devprint("[PROCGEN] Attempt " + str(gen_attempts) + ": ")
	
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
		
		if procgen_item.get_node("RoomCollision").has_overlapping_areas():
			Global.devprint("          Overlapping, trying again...")
			procgen_item.queue_free()
			return GENERATE_FAIL
			
	if procgen_map.size() > 0:
		entry.last_room = procgen_map[procgen_map.size() - 1]
		entry.last_room.next_room = entry
		
	procgen_map.push_back(entry)
			
	gen_attempts = 0
	possible_procgens_current_run = []
	
	Global.devprint("          Success!")
	return GENERATE_SUCCESS
			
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
	var room_goal = 10
	var set_go_further = false
	var selected_map = Procgen.maps.test1
	
	Global.print("[PROCGEN] Prepassing room types... [1/4]")
	
	var procgen_prepass = []
	var room_type_index = -1
	var rooms_left = 0
	
	while procgen_prepass.size() < room_goal:
		Global.devprint("[PROCGEN] Prepassing room " + str(procgen_prepass.size()) + "/" + str(room_goal))
		
		var room_type
		
		if rooms_left <= 0:
			room_type_index += 1
			if room_type_index >= selected_map.rooms.size(): room_type_index = 0
			
			selected_map.rooms[room_type_index]
			room_type = selected_map.rooms[room_type_index]
			
			Global.devprint("[PROCGEN] Changed to room type #" + str(room_type_index))
			
			# Handle rooms left amt
			if "amount" in room_type: rooms_left = room_type.amount
			elif ("amount_min" in room_type) and ("amount_max" in room_type): rooms_left = randi_range(room_type.amount_min, room_type.amount_max)
			else: assert(false, "Room type " + str(room_type_index) + " in " + selected_map.fancy_name + " has no amount!")
		else: room_type = selected_map.rooms[room_type_index]
		
		var is_special_room = false
		
		# Get special rooms and replace if applicable
		if "special_rooms" in selected_map: for n in selected_map.special_rooms:
			if n.index == procgen_prepass.size():
				room_type = n
				Global.devprint("[PROCGEN] Special room at " + str(procgen_prepass.size()))
				is_special_room = true
				break
				
		Global.devprint(room_type.name)
				
		procgen_prepass.push_back(room_type)
		
		# Don't skip rooms in the normal rotation
		if !is_special_room: rooms_left -= 1
	
	Global.print("[PROCGEN] Placing rooms... [2/4]")
	
	var room_attempts = []
	
	while room_attempts.size() < procgen_prepass.size():
		room_attempts.push_back(0)
	
	while procgen_map.size() < procgen_prepass.size() * 2:
		Global.devprint("[PROCGEN] Generating room " + str(procgen_map.size() / 2) + "/" + str(room_goal))
		
		var prepass_index = procgen_map.size() / 2
		var prepass_type = procgen_prepass[prepass_index]
		
		Global.devprint(prepass_type.name)
		
		possible_procgens_current_run = prepass_type.scenes.duplicate()
		
		if room_attempts[prepass_index] > 10:
			room_attempts[prepass_index] = 0
			
			if procgen_map.size() != 0:
				Global.devprintwarn("[PROCGEN] Out of rooms! Backtracking...")
				
				var end = false
				var hallway_done = true
				while !end:
					var end_index = procgen_map.size() - 1
					if end_index == -1: end = true; break
					
					var end_room = procgen_map[end_index]
					
					end_room.item.queue_free()
					procgen_map.remove_at(end_index)
					
					Global.devprint("[PROCGEN] Backtracked room #" + str(end_index))
					
					hallway_done = !hallway_done
					
					if !(("go_further" in end_room) and end_room.go_further) and hallway_done: end = true
					
				set_go_further = true
				
		print(possible_procgens_current_run)
		
		var picked_index = randi_range(0, possible_procgens_current_run.size() - 1)
		var room_resource = possible_procgens_current_run[picked_index]
		
		possible_procgens_current_run.remove_at(picked_index)
		
		var result = await _procgen_add_next(room_resource)
		
		if result != GENERATE_SUCCESS:
			room_attempts[prepass_index] += 1
			
			if set_go_further:
				var end_index = procgen_map.size() - 1
				var end_room = procgen_map[end_index]
				
				end_room.go_further = true
				
				set_go_further = false
		else:
			var result_tunnel = await _procgen_add_next(load("res://scenes/procgens/test1/tunnel.tscn"), true)
	
			if result != GENERATE_SUCCESS:
				gen_attempts += 1
				var end_index = procgen_map.size() - 1
				
				var end_room = procgen_map[end_index]
				
				end_room.item.queue_free()
				procgen_map.remove_at(end_index)
				
				Global.devprint("[PROCGEN] Backtracked room #" + str(end_index) + " due to tunnel failure")
			else:
				gen_attempts = 0
				possible_procgens_current_run = prepass_type.scenes.duplicate()
	
	
		#await get_tree().create_timer(0.75).timeout
		
	$Navmesh.bake_navigation_mesh(true)
	
	Global.print("[PROCGEN] Preparing rooms... [3/4]")
		
	for room in procgen_map:
		var procgen_item = room.item
		
		Global.devprint("[PROCGEN] Populating room #" + str(procgen_map.find(room)) + "...")
		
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
		Global.print("[PROCGEN] Waiting for navigation mesh... [4/4]")
		await $Navmesh.bake_finished
		Global.print("[PROCGEN] Navigation mesh generation finished!")
	else:
		Global.print("[PROCGEN] Navigation mesh generation is already done! [4/4]")
	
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
