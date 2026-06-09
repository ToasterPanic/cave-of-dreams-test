extends Node3D

var update_timer = 0.1
@onready var player = $Player

var procgen_map = []
var gen_attempts = 0
var possible_procgens_base = [
	4,
	3,
	2,
]
var possible_procgens_current_run = []
var rooms = 0

enum {
	GENERATE_SUCCESS,
	GENERATE_GO_BACK,
	GENERATE_FAIL
}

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
			
func _ready() -> void:
	var rooms = 0
	var room_goal = 20
	var set_go_further = false
	
	Global.print("[PROCGEN] Placing rooms... [1/3]")
	
	while procgen_map.size() < room_goal:
		Global.devprint("[PROCGEN] Generating room " + str(procgen_map.size()) + "/" + str(room_goal))
		
		if possible_procgens_current_run.is_empty():
			possible_procgens_current_run = possible_procgens_base.duplicate()
			
			if procgen_map.size() != 0:
				Global.devprintwarn("[PROCGEN] Out of rooms! Backtracking...")
				
				var end = false
				while !end:
					var end_index = procgen_map.size() - 1
					if end_index == -1: end = true; break
					
					var end_room = procgen_map[end_index]
					
					end_room.item.queue_free()
					procgen_map.remove_at(end_index)
					
					Global.devprint("[PROCGEN] Backtracked room #" + str(end_index))
					
					if !(("go_further" in end_room) and end_room.go_further): end = true
					
				set_go_further = true
		
		var picked_index = randi_range(0, possible_procgens_current_run.size() - 1)
		var picked_room = possible_procgens_current_run[picked_index]
		
		possible_procgens_current_run.remove_at(picked_index)
		
		var room_resource = load("res://scenes/procgens/test1/item_" + str(picked_room) + ".tscn")
		
		var result = await _procgen_add_next(room_resource)
		
		if result != GENERATE_SUCCESS:
			gen_attempts += 1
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
				possible_procgens_current_run = possible_procgens_base.duplicate()
			
		if set_go_further:
			var end_index = procgen_map.size() - 1
			var end_room = procgen_map[end_index]
			
			end_room.go_further = true
			
			set_go_further = false
	
	
		#await get_tree().create_timer(0.75).timeout
		
	$Navmesh.bake_navigation_mesh(true)
	
	Global.print("[PROCGEN] Populating... [2/3]")
		
	for entry in procgen_map:
		var procgen_item = entry.item
		
		Global.devprint("[PROCGEN] Populating room #" + str(procgen_map.find(entry)) + "...")
		
		procgen_item.set_meta("parent_entry", entry)
		
		entry.has_aggro_zone = procgen_item.has_node("AggroZone")
		if entry.has_aggro_zone:
			procgen_item.get_node("AggroZone").body_entered.connect(func (body): if body == player: for n in entry.enemies: n.awake = true )
			
		if procgen_item.has_node("Spawns"):
			for n in procgen_item.get_node("Spawns").get_children():
				var enemy = Global.enemies[n.spawn_enemy].instantiate()
				
				enemy.awake = false
				
				add_child(enemy)
				
				enemy.global_position = n.global_position
				
				entry.enemies.push_back(enemy)
				
				
		if procgen_item.has_node("CameraZones"):
			entry.camera_zones = []
			for n in procgen_item.get_node("CameraZones").get_children():
				entry.camera_zones.push_back(n)
				
				var pos = n.global_position
				var rot = n.global_rotation
				procgen_item.get_node("CameraZones").remove_child(n)
				$CameraZones.add_child(n)
				
				n.set_meta("parent_room", procgen_item)
				
				n.global_position = pos
				n.global_rotation = rot
				
		
		Global.devprint("          Success!")
	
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
			
			print((time_until / time_total))
		
		$UI/FadeEffect.material.set_shader_parameter("alpha", alpha)
		$UI/FadeEffect.material.set_shader_parameter("height", height)
	
	if update_timer <= 0:
		update_timer = 0.1
		
		$UI/Hotbar/Bars/Health/Bar.value = player.health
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
