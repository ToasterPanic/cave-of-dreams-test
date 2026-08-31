extends Node3D

## Health bar sprites to swap between.
const health_sprites = [
	preload("res://textures/ui/health_1.png"),
	preload("res://textures/ui/health_2.png"),
	preload("res://textures/ui/health_3.png"),
	preload("res://textures/ui/health_4.png")
]

## Stamina bar sprites to swap between.
const stamina_sprites = [
	preload("res://textures/ui/stamina_1.png"),
	preload("res://textures/ui/stamina_2.png"),
	preload("res://textures/ui/stamina_3.png"),
	preload("res://textures/ui/stamina_4.png")
]

## Item background sprites to swap between.
const item_background_sprites = [
	preload("res://textures/ui/item_background_1.png"),
	preload("res://textures/ui/item_background_2.png"),
	preload("res://textures/ui/item_background_3.png"),
	preload("res://textures/ui/item_background_4.png")
]

## Time until the next game update.
var update_timer = 0.1
## Game update ticks until UI backgrounds are updated.
var scribble_timer = 5

var currency_counter_timer = 1.0

var selected_map = Global.selected_map
var current_selected_interact

enum InventoryMode {
	DEFAULT,
	RECYCLING,
	SHOP,
	APPLY_STICKER
}

var game_loading: bool = true
var loading_text: String = [
	"CARRYING ON",
	"TRAVELLING",
	"GETTING THERE",
	"LOADING"
].pick_random()
var loading_dots: int = 0
var loading_dot_up_timer: float = 0.25

var inventory_mode: InventoryMode = InventoryMode.DEFAULT
var inventory_apply_sticker_item: GameItem

## The player character.
@onready var player := $Player
## The player camera.
@onready var camera := $PlayerCamera

## The rooms of the current map.
var procgen_map: Array = []
## The amount of rooms generated thus far.
var rooms := 0

var shop_items := [
	{
		"type": "item",
		"ids": [
			"basic_hammer",
			"basic_handcannon",
			"basic_knife"
		],
		"amount": 1,
	},
	{
		"type": "item",
		"ids": [
			"health_stim",
			"health_stim",
		],
		"amount": 2,
	},
	{
		"type": "sticker",
		"ids": [
			"red",
			"green",
			"blue",
			"comic",
			"magenta",
			"yellow",
			"purple",
			"lime",
			"black",
			"black",
		],
		"amount": 5,
	},
]

## The tunnels that have active combat barriers. 
## Once combat ends, the barriers will be opened and this array will be cleared.
var clear_on_combat_ended: Array[Node3D] = []

## Max amount of times a room can be regenerated until it backtracks.
const max_room_attempts := 3
## Unimplemented. Max amount of room attempts over the whole map until it entirely restarts. 
const max_failures_before_panic := 20

func _update_inventory_ui() -> void:
	var hotbar_counts = PlayerInfo.get_hotbar_counts()
	
	$UI/Inventory/Scroll/Box/InventoryInfo/Label.text = "%s/2 weapons, %s/2 utilities" % [
		str(hotbar_counts.weapon),
		str(hotbar_counts.other)
	]
		
	var ui_children = $UI/Hotbar/Items/List.get_children()
	
	var i = 0
	
	for item in PlayerInfo.hotbar:
		var button = ui_children.find_custom(func(n): return (n.weapon == item))
		
		if button != -1: 
			if (ui_children[button].weapon != PlayerInfo.hotbar[i]): 
				ui_children[button].weapon = PlayerInfo.hotbar[i]
			
			continue
		
		button = preload("res://scenes/ui/item_button.tscn").instantiate()
		button.weapon = item
		button.player = player
		
		print(item)
		
		$UI/Hotbar/Items/List.add_child(button)
		
		button.started = true
		
		i += 1
		
	for button in ui_children:
		if PlayerInfo.hotbar.size() <= i: 
			button.queue_free()
			continue
			
		button.weapon = PlayerInfo.hotbar[i]
		
		i += 1
	if !($UI/Inventory.visible): return
	
	if inventory_mode == InventoryMode.DEFAULT: $UI/Inventory/Scroll/Box/Title/Label.text = "INVENTORY"
	elif inventory_mode == InventoryMode.RECYCLING: $UI/Inventory/Scroll/Box/Title/Label.text = "RECYCLING"
	elif inventory_mode == InventoryMode.SHOP: $UI/Inventory/Scroll/Box/Title/Label.text = "SHOP"
	elif inventory_mode == InventoryMode.APPLY_STICKER: $UI/Inventory/Scroll/Box/Title/Label.text = "APPLY STICKER"
	
	$UI/Inventory/Scroll/Box/RecyclingInfo.visible = inventory_mode == InventoryMode.RECYCLING
	$UI/Inventory/Scroll/Box/ShopItems.visible = inventory_mode == InventoryMode.SHOP
	$UI/Inventory/Scroll/Box/ApplyStickerInfo.visible = inventory_mode == InventoryMode.APPLY_STICKER
	
	ui_children = $UI/Inventory/Scroll/Box/Inventory.get_children()
	
	for item in PlayerInfo.inventory:
		var button = ui_children.find_custom(func(n): return (n.weapon == item))
		
		if button != -1: continue
		
		button = preload("res://scenes/ui/inventory_item_button.tscn").instantiate()
		button.weapon = item
		button.started = true
		_attach_hover_detection(button)
		
		$UI/Inventory/Scroll/Box/Inventory.add_child(button)
		
	for button in ui_children:
		var item = PlayerInfo.inventory.find_custom(func(n): return (button.weapon == n))
		
		if item != -1: continue
		
		button.queue_free()
		
	ui_children = $UI/Inventory/Scroll/Box/Equipped.get_children()
	
	for item in PlayerInfo.hotbar:
		var button = ui_children.find_custom(func(n): return (n.weapon == item))
		
		if button != -1: continue
		
		button = preload("res://scenes/ui/inventory_item_button.tscn").instantiate()
		button.weapon = item
		button.started = true
		button.in_inventory = false
		_attach_hover_detection(button)
		
		$UI/Inventory/Scroll/Box/Equipped.add_child(button)
		
	for button in ui_children:
		var item = PlayerInfo.hotbar.find_custom(func(n): return (button.weapon == n))
		
		if item != -1: continue
		
		button.queue_free()

func populate_room(room) -> void:
	if "populated" in room: return
	
	var procgen_item = room.item
		
	Global.devprint("[PROCGEN] Populating room #" + str(procgen_map.find(room)) + "...")
	
	if procgen_item.has_node("Spawns"):
		for n in procgen_item.get_node("Spawns").get_children():
			var enemy 
			if n.spawn_class: enemy = Procgen.create_npc_by_class(Procgen.spawn_classes[n.spawn_class])
			elif n.spawn_enemy: enemy = Global.enemies[n.spawn_enemy].instantiate()
			
			if "awake" in enemy: enemy.awake = false
			
			$Entities.add_child(enemy)
			
			enemy.global_position = n.global_position
			
			room.enemies.push_back(enemy)
			
	room.populated = true
	
	Global.devprint("          Success!")

var hovered_elements = []

func _hover_detect_mouse_entered(node: Control) -> void:
	if hovered_elements.has(node): return
	
	hovered_elements.push_back(node)
	
func _hover_detect_mouse_exited(node: Control) -> void:
	if !hovered_elements.has(node): return 
	
	hovered_elements.erase(node)

func _attach_hover_detection(node: Control) -> void:
	node.mouse_entered.connect(func():  _hover_detect_mouse_entered(node))
	node.mouse_exited.connect(func(): _hover_detect_mouse_exited(node))

var current_window: Control:
	get:
		for n in windows:
			if n.visible: return n
		
		return null

@onready var windows = [
	$UI/Inventory
]

## Opens a specific window, or closes if window == null
func select_window(window: Control = null) -> void:
	for n in windows:
		n.visible = n == window
		
	if window == $UI/Inventory: 
		_update_inventory_ui()
		player.state = player.STATE_MOVE_TO_POINT
	elif player.state == player.STATE_MOVE_TO_POINT:
		player.state = player.STATE_NORMAL
		
	$UI/Hotbar.visible = !current_window

## Picks the next room based on room weights and special rooms.
func _procgen_pick_room(selected_map, room: int) -> Resource:
	var room_ids_weighted = []
	
	var selected_room
	
	for child_room in selected_map.special_rooms:
		if child_room.index == room: selected_room = child_room; break
	
	if selected_room == null:
		for child_room in selected_map.rooms:
			var weight = child_room.weight
			
			for i in weight: room_ids_weighted.push_front(child_room)
			
		selected_room = room_ids_weighted[randi_range(0, room_ids_weighted.size() - 1)]
	
	var scenes = selected_room.scenes
	
	return scenes[randi_range(0, scenes.size() - 1)]
	
## Adds a room resource as the next room.
func _procgen_add_next(room_resource: Resource, go_further: bool = false):
	var procgen_item = room_resource.instantiate()
	var entry = {
		"item": procgen_item,
		"enemies": [],
		"go_further": go_further,
		"last_room": null
	}
		
	add_child(procgen_item)
	
	var world_env = procgen_item.get_node("WorldEnvironment")
	
	if world_env: world_env.queue_free()
	
	if procgen_map.size() != 0:
		var last_end = procgen_map[procgen_map.size() - 1].item.get_node("Tunnels").get_node("Primary").get_node("ProceduralEnd")
		
		procgen_item.rotation = last_end.global_rotation
		
		var start_offset = procgen_item.get_node("ProceduralStart").global_position - procgen_item.global_position
				
		procgen_item.global_position = last_end.global_position - start_offset
	
		await get_tree().physics_frame
		
		if procgen_item.get_node("RoomCollision").has_overlapping_areas():
			procgen_item.queue_free()
			return false
			
	if procgen_map.size() > 0:
		entry.last_room = procgen_map[procgen_map.size() - 1]
		entry.last_room.next_room = entry
		
	procgen_map.push_back(entry)
	
	return procgen_item
	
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
	
func _cmd_goto_camera() -> void:
	player.global_position = camera.global_position
	
func _generate() -> void:
	var rooms = 0
	var room_goal = selected_map.length
	var set_go_further = false
	
	Global.print("[PROCGEN] Generating rooms... [1/3]")
	
	procgen_map = []
	var procgen_rooms = []
	var room_type_index = -1
	var rooms_left = 0
	var player_spawn
	
	while procgen_rooms.size() < room_goal:
		procgen_rooms.push_back({
			"type": null,
			"attempts": 0,
			"failures": 0,
			
			"last_tunnel": null,
			"next_tunnel": null,
		})
	
	var current_room = 0
	
	while current_room < procgen_rooms.size():
		var this_room = procgen_rooms[current_room]
		
		var result = await _procgen_add_next(_procgen_pick_room(selected_map, current_room))
		
		if result:
			current_room += 1
			
			# Save first player spawn we find if any
			if result.has_node("PlayerSpawn") and (player_spawn == null): player_spawn = result.get_node("PlayerSpawn")
		else:
			this_room.attempts += 1
			
			if this_room.attempts >= max_room_attempts:
				Global.devprint("[PROCGEN] Max attempts, backtracking!")
				this_room.failures += 1
				
				var backtrack_amount = this_room.failures
				
				while backtrack_amount > 0:
					var end_index = procgen_map.size() - 1
					
					if end_index == -1: break
				
					var end_room = procgen_map[end_index]
					
					end_room.item.queue_free()
					procgen_map.remove_at(end_index)
					
					current_room -= 1
					
					backtrack_amount -= 1
		
		
	$Navmesh.bake_navigation_mesh(true)
	
	Global.print("[PROCGEN] Preparing rooms... [2/3]")
	
	for room in procgen_map:
		var procgen_item = room.item
		
		procgen_item.set_meta("parent_entry", room)
		
		room.has_aggro_zone = procgen_item.has_node("AggroZone")
		if room.has_aggro_zone:
			var aggro_zone = procgen_item.get_node("AggroZone")
			aggro_zone.body_entered.connect(func (body): 
				if body == player: 
					aggro_zone.queue_free()
					
					for n in room.enemies: if "awake" in n: n.awake = true 
					
					for n in procgen_item.get_node("Tunnels").get_children():
						clear_on_combat_ended.push_front(n)
						
						n.get_node("Barrier").visible = true
						n.get_node("Barrier").use_collision = true
					
					if "last_room" in room:
						var last_room = room.last_room
						
						if !last_room.item.has_node("Tunnels"): return
						
						for n in last_room.item.get_node("Tunnels").get_children():
							clear_on_combat_ended.push_front(n)
							
							n.get_node("Barrier").visible = true
							n.get_node("Barrier").use_collision = true
			)
				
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
		
	populate_room(procgen_map[0]) 
	
	if player_spawn: player.global_position = player_spawn.global_position
	
	Global.print("[PROCGEN] Generation complete!")
			
func _ready() -> void:
	LimboConsole.register_command(_cmd_spawn_class, "spawn_class", "Spawns an entity by spawnclass.")
	LimboConsole.register_command(_cmd_spawn, "spawn", "Spawns an entity by name.")
	LimboConsole.register_command(_cmd_goto_camera, "goto_camera", "Sends the player to the camera's position.")
	var do_procgen = !(selected_map is PackedScene)
	
	$UI/FadeEffect.material.set_shader_parameter("height", 1.0)
	
	for shop_item in shop_items:
		
		var i = 0
		
		while i < shop_item.amount:
			var button = preload("res://scenes/ui/shop_item_button.tscn").instantiate()
			button.weapon = GameItem.new({
				"is_for_sale": true,
			})
				
			var picked = shop_item.ids.pick_random()
			shop_item.ids.erase(picked)
			
			if shop_item.type == "sticker":
				button.weapon.id = "sticker"
				button.weapon.sticker_id = picked
			else:
				button.weapon.id = picked
			
			button.started = true
			_attach_hover_detection(button)
	
			$UI/Inventory/Scroll/Box/ShopItems.add_child(button)
			
			i += 1
	
	print(selected_map)
	
	var player_spawn
	
	if do_procgen:
		await _generate()
	else:
		var map = selected_map.instantiate()
		add_child(map)
		
		if map.has_node("CameraZones"):
			for n in map.get_node("CameraZones").get_children():
				var pos = n.global_position
				var rot = n.global_rotation
				map.get_node("CameraZones").remove_child(n)
				$CameraZones.add_child(n)
				
				n.set_meta("parent_room", map)
				
				n.global_position = pos
				n.global_rotation = rot
				
		if map.has_node("PlayerSpawn"):
			player.global_position = map.get_node("PlayerSpawn").global_position
			map.get_node("PlayerSpawn").queue_free()
			
	game_loading = false
	
	if player_spawn: player.global_position = player_spawn.global_position
	while $UI/FadeEffect.material.get_shader_parameter("height") > -1.0:
		await get_tree().process_frame
		
	
		$UI/FadeEffect.material.set_shader_parameter(
			"height",
			$UI/FadeEffect.material.get_shader_parameter("height") - (get_process_delta_time() * 2.0)
		)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		if current_window == $UI/Inventory: select_window()
		elif selected_map is PackedScene: inventory_mode = InventoryMode.DEFAULT; select_window($UI/Inventory)

var current_room_entry = null
			
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	update_timer -= delta
	
	$UI/FadeEffect.size = get_viewport().get_visible_rect().size
	$UI/FadeEffect.anchor_left = 0.5
	$UI/FadeEffect.anchor_right = 0.5
	$UI/FadeEffect.anchor_top = 0.5
	$UI/FadeEffect.anchor_bottom = 0.5
	$UI/FadeEffect.offset_left = -$UI/FadeEffect.size.x / 2
	$UI/FadeEffect.offset_right = $UI/FadeEffect.size.x / 2
	$UI/FadeEffect.offset_top = -$UI/FadeEffect.size.y / 2
	$UI/FadeEffect.offset_bottom = $UI/FadeEffect.size.y / 2
	
	if game_loading:
		loading_dot_up_timer -= delta
		
		if loading_dot_up_timer < 0.0:
			loading_dot_up_timer = 0.4
			loading_dots += 1
			
		var result_text = loading_text
		
		for i in loading_dots:
			result_text += "."
			
		$UI/LoadingText.text = result_text
	else:
		$UI/LoadingText.modulate.a -= delta * 3.0
	
	if player.state == player.STATE_TUNNEL_TRANSITION:
		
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
		
	var health_child_count = $UI/Hotbar/Bars/Health.get_children().size()
	var health_per_bar = 100.0 / float(health_child_count)
		
	var i = 1
	for n in $UI/Hotbar/Bars/Health.get_children():
		n.value = (player.health - ((i - 1) * health_per_bar)) / health_per_bar
		if n.has_node("Label"): n.get_node("Label").text = str(floori(player.health)) + "%"
		if scribble_timer == 0: n.texture_progress = health_sprites[randi_range(0, health_sprites.size() - 1)]
		
		i += 1
		
	currency_counter_timer -= delta
	
	if (currency_counter_timer < 0.0) and !$UI/Inventory.visible:
		$UI/CurrencyCounter.offset_transform_position.x += delta * 128
	else:
		$UI/CurrencyCounter.offset_transform_position.x = 0
		$UI/CurrencyCounter/Label.text = str(floori(PlayerInfo.currency)) + " COINS"
	
	$UI/CurrencyCounter.offset_transform_scale.x = lerp($UI/CurrencyCounter.offset_transform_scale.x, 1.0, delta * 4)
	$UI/CurrencyCounter.offset_transform_scale.y = lerp($UI/CurrencyCounter.offset_transform_scale.y, 1.0, delta * 4)
	$UI/CurrencyCounter.offset_transform_rotation = lerp($UI/CurrencyCounter.offset_transform_rotation, 0.0, delta * 4)
		
	#$UI/Hotbar/Bars/Stamina/Bar.value = player.stamina
	
	"""var stamina_child_count = $UI/Hotbar/Bars/Stamina.get_children().size()
	var stamina_per_bar = 100.0 / float(health_child_count)
	
	i = 1	
	for n in $UI/Hotbar/Bars/Stamina.get_children():
		n.value = (player.stamina - ((i - 1) * health_per_bar)) / health_per_bar
		if n.has_node("Label"): n.get_node("Label").text = str(floori(player.stamina)) + "%"
		if scribble_timer == 0: n.texture_progress = stamina_sprites[randi_range(0, stamina_sprites.size() - 1)]
		
		i += 1"""
						
	var item_tooltip = $UI/ItemTooltip
	
	var hit_object = $Player/CursorFinder.get_collider()
	
	var from = camera.project_ray_origin(player.mouse_pos)
	var to = camera.project_ray_normal(player.mouse_pos) * 256
	
	$Player/InteractFinder.global_position = from
	$Player/InteractFinder.target_position = to
	$Player/InteractFinder.force_raycast_update()
	
	var hit_interact_object = $Player/InteractFinder.get_collider()
	
	var item_tooltip_item
	var show_interact_tooltip = false
	
	var is_on_ground = false
	var is_in_inventory = false
	var is_equipped = false
	var is_in_shop = false
	
	if hit_interact_object and ("interact" in hit_interact_object) and (
		hit_interact_object.max_range > hit_interact_object.global_position.distance_to(player.global_position)
	):
		show_interact_tooltip = true
		
		if current_selected_interact != hit_interact_object: 
			if current_selected_interact: current_selected_interact.selection_exited.emit()
			
			current_selected_interact = hit_interact_object
			current_selected_interact.selection_entered.emit()
			
		if Input.is_action_just_pressed("interact"):
			hit_interact_object.interact.emit()
	else:
		if current_selected_interact: current_selected_interact.selection_exited.emit()
		current_selected_interact = null
		
	if hit_object and ("ground_item" in hit_object):
		item_tooltip_item = hit_object.item
		is_on_ground = true
		
	for n in hovered_elements:
		if !("inventory_item_button" in n) and !("shop_item_button" in n): continue
		
		item_tooltip_item = n.weapon
		
		if ("inventory_item_button" in n): is_in_inventory = true
		if ("shop_item_button" in n): is_in_shop = true
		
		is_equipped = n.get_parent() == $UI/Inventory/Scroll/Box/Equipped
		
		break
	
	if item_tooltip_item:
		item_tooltip.visible = true
		$UI/InteractTooltip.visible = false
		item_tooltip.position = player.mouse_pos + Vector2(16, 8)
		
		var color = "FFFFFFFF"
		if item_tooltip_item.id == "sticker": color = Stickers.list[item_tooltip_item.sticker_id].color.to_html() 
		
		var text = "[font size=28][color=%s]%s[/color][/font]\n" % [ 
			color,
			Weapons.get_weapon_info(item_tooltip_item, "fancy_name") 
		]
		
		for sticker in item_tooltip_item.stickers:
			text += "\n[font size=24][color=%s]+ %s[/color][/font]\n[font size=16][color=aaaaaa]%s[/color][/font]" % [ 
				Stickers.list[sticker].color.to_html(), Stickers.list[sticker].fancy_name, Stickers.list[sticker].description
			]
			
		if Weapons.get_weapon_info(item_tooltip_item, "description"):
			text += "[color=aaaaaa]%s[/color]" % [ 
				Weapons.get_weapon_info(item_tooltip_item, "description")
			]
		
		item_tooltip.get_node("Flow/Info/Text").text = text
		
		item_tooltip.size = Vector2.ZERO
		
		$UI/ItemTooltip/Flow/Info/Hints/PickUp.visible = is_on_ground
		$UI/ItemTooltip/Flow/Info/Hints/Equip.visible = is_on_ground
		$UI/ItemTooltip/Flow/Info/Hints/Swap.visible = is_in_inventory and (inventory_mode != InventoryMode.APPLY_STICKER)
		$UI/ItemTooltip/Flow/Info/Hints/ApplySticker.visible = is_in_inventory and (inventory_mode == InventoryMode.APPLY_STICKER)
		$UI/ItemTooltip/Flow/Info/Hints/ApplyTo.visible = (
			is_in_inventory 
			and (item_tooltip_item.id == "sticker") 
			and (inventory_mode != InventoryMode.APPLY_STICKER)
			and (inventory_mode != InventoryMode.RECYCLING)
		)
		
		$UI/ItemTooltip/Flow/Info/Hints/Recycle.visible = (
			is_in_inventory 
			and !is_equipped 
			and (inventory_mode == InventoryMode.RECYCLING)
		)
		$UI/ItemTooltip/Flow/Info/Hints/Recycle/Text.text = "RECYCLE (%sc)" % [ Weapons.get_weapon_info(item_tooltip_item, "value")]
		
		$UI/ItemTooltip/Flow/Info/Hints/Buy.visible = is_in_shop
		$UI/ItemTooltip/Flow/Info/Hints/Buy/Text.text = "BUY (%sc)" % [ Weapons.get_weapon_info(item_tooltip_item, "value")]
	
		if Input.is_action_just_pressed("interact"):
			hit_object.pick_up()
		elif Input.is_action_just_pressed("alternate_interact"):
			hit_object.equip()
	elif show_interact_tooltip:
		$UI/InteractTooltip.visible = true
		$UI/InteractTooltip.position = player.mouse_pos + Vector2(16, 8)
		
		$UI/InteractTooltip/Flow/Info/HBoxContainer/EquipTooltip/Text2.text = hit_interact_object.label
		
		$UI/InteractTooltip.size = Vector2.ZERO
	else:
		item_tooltip.visible = false
		$UI/InteractTooltip.visible = false
	
	if scribble_timer == 0: scribble_timer = 5
	
	if update_timer <= 0:
		update_timer = 0.1
		scribble_timer -= 1
		
		_update_inventory_ui()
		
		# This is all the stuff that removes barriers when combat ends in a room
		if clear_on_combat_ended.size() > 0:
			var clear = true

			for n in $Entities.get_children():
				if !n.is_in_group("enemy"): continue
					
				if n.awake and (n.health > 0): clear = false; break
			
			if clear:
				for n in clear_on_combat_ended:
					n.get_node("Barrier").visible = false
					n.get_node("Barrier").use_collision = false
		
		if scribble_timer == 0:
			for n in $UI/Hotbar/Items/List.get_children():
				n.get_node("Background").texture = item_background_sprites[randi_range(0, item_background_sprites.size() - 1)]
		
		$UI/FPS.text = str(Engine.get_frames_per_second()) + " FPS"
		
		var current_camera_zone = $PlayerCamera.current_zone
		
		current_room_entry = null
		
		#$WorldEnvironment.environment.volumetric_fog_enabled = !Global.fullbright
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
			
			i = 0
			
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
			
		var status_buttons = $UI/Statuses.get_children()
		
		i = 0
		
		for n in player.status_effects:
			if status_buttons.size() <= i:
				var button = preload("res://scenes/ui/status_effect_button.tscn").instantiate()
				button.status = n
				button.player = player
				
				$UI/Statuses.add_child(button)
				
				button.started = true
			elif status_buttons[i].status != n:
				status_buttons[i].status = n
				
			i += 1
