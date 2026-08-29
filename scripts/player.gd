extends CharacterBody3D

## The player's speed.
const speed = 3.5
## The player's jump velocity.
const jump_velocity = 4.0

## The speed of the walking bob animation.
var walk_animation_time = 0
## The global y-rotation of the player. Used for setting player facing directon.
var face_rotation = 0
## Contrary to what this is named, it sets whether the player faces right. TODO: rename
var face_left := false

## Whether the player is hostile or not. Not 100% sure what this does I'll have to check
var hostile := true

## Invincibility timer. If above 0, the player is invincible until this variable's seconds later.
var iframes := 0.0
## Player health.
var health := 100.0

## The player's hotbar inventory (i.e. the items they have equipped.)
var slots = [
	GameItem.new({
		"id": "basic_sword",
		"cooldown": 0,
		"stickers": [
			"red"
		]
	}),
	GameItem.new({
		"id": "basic_handcannon",
		"cooldown": 0,
	}),
	GameItem.new({
		"id": "health_stim",
		"cooldown": 0,
	}),
]

## Status effects of the player. See more info in singletons/status_effects.gd.
var status_effects = []

## The amount of combo hits in this combo.
var combo_hits := 0
## Time until the current combo ends.
var combo_timer := 0.0
## Whether the current combo is finished or not.
var combo_finish := false

## Unimplemented. Whether another swing is queued or not. (TODO: reimplement)
var queue_swing := false
## Whether another jump is queued or not (used in STATE_ATTACK and STATE_DIVE_ATTACK)
var queue_jump := false

## The direction the player will move while dodging.
var dodge_direction = null

## The index of the current weapon selected.
var current_slot := 0
## The current weapon selected.
var current_weapon: GameItem

## The direction the player is moving.
var direction: Vector3

enum {
	STATE_NORMAL, 					## Normal state
	STATE_TUNNEL_TRANSITION,		## State when travelling through a tunnel
	STATE_DODGING,					## Dodging
	STATE_ATTACK,					## Attacking + immediate moment after
	STATE_SLAM_ATTACK,				## Slam attacks
	STATE_DIVE_ATTACK,				## Dive attacks
	STATE_HIT,						## Knockback when hit
	STATE_DEATH,					## Dead ass deadass
	STATE_MOVE_TO_POINT				## Makes the player move towards point_to_move_to. Good for scripted scenes.
}

## The state of the player.
var state := STATE_NORMAL
## Time until this state ends.
var state_timer := 0.0
## If state == STATE_MOVE_TO_POINT, the player will move towards this position in global space.
var point_to_move_to = null

## Direction * speed for the player to move while in a tunnel transition.
var transition_movement := Vector3.ZERO
## Time until the tunnel transition switches from the old camera to the new camera.
var transition_time_to_switch_camera := 0.0
## See scripts/trigger/tunnel_process.gd for more details on what this is.
var transition_data: Dictionary

## The mouse's position on the screen.
var mouse_pos = Vector2.ZERO

## The root node of the game scene
@onready var game = get_parent()
## The player camera.
@onready var camera = game.get_node("PlayerCamera")

func hit_me():
	iframes = 0.666
	health -= 10
	
func charge_me() -> void:
	slots[current_slot].cooldown = 0.0
	
func get_my_weapon_info(value: String):
	return get_weapon_info(current_weapon, value)
	
func get_weapon_info(weapon: GameItem, value: String):
	if value in Weapons.list[weapon.id]: 
		var return_value = Weapons.list[weapon.id][value]
		
		for sticker in weapon.stickers:
			print(Stickers)
			var sticker_data = Stickers.list[sticker]
			
			if ("weapon_stat_modifiers" in sticker_data) and (value in sticker_data.weapon_stat_modifiers):
				return_value += sticker_data.weapon_stat_modifiers[value]
			if ("weapon_stat_multipliers" in sticker_data) and (value in sticker_data.weapon_stat_multipliers):
				return_value *= sticker_data.weapon_stat_multipliers[value]
				
		return return_value
	else: return null
	
func on_hit(hitter: Node3D = null) -> void:
	iframes = 0.8
	
	if hitter:
		state = STATE_HIT
		state_timer = 0.25
		velocity += hitter.global_position.direction_to(global_position) * 6
		velocity.y = 2
		
func heal(amount: float, allow_overheal: bool = false) -> void:
	if !allow_overheal:
		if (health >= 100.0): return
		if (health + amount) >= 100.0: 
			health = 100.0
			return
			
	health += amount
	
func give_weapon(weapon_name: String = "basic_sword") -> void:
	pass
	
func set_weapon_from_slot(slot: int) -> void:
	current_slot = slot
	set_weapon(slots[slot])
	
func set_weapon(weapon_data: GameItem) -> void:
	current_weapon = weapon_data
	$DreamerBody.set_inhand(weapon_data.id)
	
	var range = get_weapon_info(weapon_data, "range")
	if not range: range = 1
	var width = get_weapon_info(weapon_data, "width")
	if not width: width = 1
	
	$HitCollision/Shape.shape.size = Vector3(range, 1.0, width)
	
	$HitCollision/Shape.position.z = range * -0.5
	
func dps(weapon_name: String = "basic_sword") -> void:
	pass
	#var damage = get_weapon_info(weapon_name, "damage")
	#var time = get_weapon_info(weapon_name, "swing_time")
	#
	#if get_weapon_info(weapon_name, "combo_weapon"):
		#var combo_damage = get_weapon_info(weapon_name, "damage_mid_combo") * get_weapon_info(weapon_name, "hits_to_finish")
		#time *= float(get_weapon_info(weapon_name, "hits_to_finish"))
		#time += float(get_weapon_info(weapon_name, "swing_time_combo_finish"))
	#
	#LimboConsole.print_line(str(damage / time))
	#
## Starts the tunnel transition state.
func _start_tunnel_transition(data: Dictionary) -> void:
	state = STATE_TUNNEL_TRANSITION
	iframes = data.transition_time
	state_timer = data.transition_time
	
	transition_movement = global_position.direction_to(data.tunnel.get_node("Center").global_position) * speed
	transition_time_to_switch_camera = data.transition_time / 2
	transition_data = data
	
	
## Initiates an attack. This is a very long and complex thing, 
## so for the sake of easy code reading it's sectioned out from the main loop
func _attack() -> void:
	queue_jump = false
	
	if state != STATE_ATTACK:
		state = STATE_ATTACK
		combo_hits = 0
		combo_finish = false
	
	var woosh_sound = get_my_weapon_info("woosh_sound")
	if woosh_sound == null: woosh_sound = Sounds.list.woosh.standard
	
	Sounds.play($WeaponWoosh, woosh_sound)
			
	if get_my_weapon_info("swing_time") != null: state_timer = get_my_weapon_info("swing_time")
	else: state_timer = 0.0
	if get_my_weapon_info("combo_timeout") != null: combo_timer = get_my_weapon_info("combo_timeout")
	else: combo_timer = 0.0
	
	var swooshy_id = get_my_weapon_info("attack_swooshy")
	if not swooshy_id: swooshy_id = "slash"
	
	var attack_swooshy = Effects.list.attack_swooshy[swooshy_id].instantiate()
	game.add_child(attack_swooshy)
	
	var attack_swooshy_scale = get_my_weapon_info("attack_swooshy_scale")
	if attack_swooshy_scale: attack_swooshy.scale = attack_swooshy_scale
		
	attack_swooshy.global_position = global_position
	attack_swooshy.global_rotation.y = $HitCollision.global_rotation.y + attack_swooshy.global_rotation.y
	attack_swooshy.play_effect()
	
	$DreamerBody/Animator.set("parameters/swing_weapon/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
	
	var hits = $HitCollision.get_overlapping_bodies()
			
	var knockback = 0
	var damage = 0
	
	var self_knockback = 3.5
	if get_my_weapon_info("self_knockback"): self_knockback = get_my_weapon_info("self_knockback")
	
	velocity = global_position.direction_to($HitCollision/Shape.global_position) * self_knockback
	velocity.y = 0
	
	if get_my_weapon_info("combo_weapon"):
		var earned_combo_hit = false
		var hit_enemy
		
		for body in hits:
			if body == self: continue
			
			if ("health" in body) and (body.health > 0):
				earned_combo_hit = true
				hit_enemy = body
				break
				
		if earned_combo_hit: 
			combo_hits += 1
			
			var hit_sound = get_my_weapon_info("hit_sound")
			if "hit_sound_override" in hit_enemy: hit_sound = hit_enemy.hit_sound_override
			if hit_sound == null: hit_sound = Sounds.list.hit.heavy
			
			Sounds.play($HitEnemy, hit_sound)
		else: combo_hits = 0
				
		if combo_hits < get_my_weapon_info("hits_to_finish"):
			damage = get_my_weapon_info("damage_mid_combo")
			knockback = get_my_weapon_info("knockback_mid_combo")
		else:
			damage = get_my_weapon_info("damage")
			knockback = get_my_weapon_info("knockback")
			
			combo_hits = 0
			
			state_timer = get_my_weapon_info("swing_time_combo_finish")
			if state_timer == null: state_timer = 0.0
			
			combo_finish = true
	else:
		damage = get_my_weapon_info("damage")
		knockback = get_my_weapon_info("knockback")
		
		combo_hits = 0
	
	if get_my_weapon_info("ranged_weapon"):
		camera.camera_shake = 0.5
		
		var projectile = get_my_weapon_info("projectile").instantiate()
		
		game.add_child(projectile)
		projectile.global_position = global_position
		projectile.rotation = $HitCollision.rotation
		projectile.creator = self
		
		projectile.pow()
	else:
		for body in hits:
			if body == self: continue
			
			if ("invulnerable_melee" in body) and body.invulnerable_melee: continue
			
			if ("health" in body) and (body.health > 0):
				var pow = Effects.list.hit.pow.instantiate()
				game.add_child(pow)
				pow.global_position = body.global_position
				
				pow.play()
			
				body.health -= damage
				
				var knockback_pos = global_position
				knockback_pos.y = 0
				var knockback_body_pos = $HitCollision/Shape.global_position
				knockback_body_pos.y = 0
				
				if knockback < self_knockback: knockback = self_knockback * 0.6
				else: 
					body.position.y += 0.2
					body.velocity.y = 0.4
				
				
				body.velocity = knockback_pos.direction_to(knockback_body_pos) * knockback
				
				#if body.velocity.length() > knockback:
				#	body.velocity = body.velocity.normalized() * knockback
					
				if "mid_knockback" in body:
					body.mid_knockback = true
					
				if "on_knockback" in body:
					body.on_knockback(body.velocity)
					
				var damage_text = preload("res://scenes/effects/damage_text.tscn").instantiate()
				game.add_child(damage_text)
				damage_text.global_position = body.global_position
				damage_text.get_node("Label").text = str(floor(damage))

	if get_my_weapon_info("recharge_time"):
		current_weapon.cooldown = get_my_weapon_info("recharge_time")
		
func _input(event):
	if (event is InputEventMouseButton) or (event is InputEventMouseMotion):
		mouse_pos = event.position
		
var viewport_half: Vector2

func _ready() -> void:
	LimboConsole.register_command(hit_me)
	LimboConsole.register_command(charge_me)
	LimboConsole.register_command(dps)
	LimboConsole.register_command(heal)
	set_weapon_from_slot(0)
	
	viewport_half = (get_viewport().get_visible_rect().size / 2.0)
	
func _physics_process(delta: float) -> void:
	if state == STATE_SLAM_ATTACK:
		# Don't lower the timer if we haven't hit the ground yet!
		if !is_on_floor(): 
			state_timer += delta
			velocity.y = -16
			
	elif state == STATE_DODGING:
		velocity.x = dodge_direction.x * 6
		velocity.z = dodge_direction.z * 6
		
	elif state == STATE_TUNNEL_TRANSITION:
		velocity.x = transition_movement.x
		velocity.z = transition_movement.z
		
	elif state == STATE_NORMAL:
		if direction:
			velocity.x = direction.x * speed
			velocity.z = direction.z * speed
		else:
			# Ease into stopping rather than just suddenly doing it. Feels better.
			velocity.x = move_toward(velocity.x, 0, delta * 16)
			velocity.z = move_toward(velocity.z, 0, delta * 16)
			
	else:
		velocity.x = move_toward(velocity.x, 0, delta * 16)
		velocity.z = move_toward(velocity.z, 0, delta * 16)
			
	#
	# Physics
	#
			
	#if not is_on_floor():
	velocity += get_gravity() * delta
			
	move_and_slide()
	
func _process(delta: float) -> void:
	var profile_1 = Time.get_ticks_usec()
	
	StatusEffects.process_effects(self, delta)
	
	if iframes > 0:
		iframes -= delta
		$DreamerBody/Body.modulate.a = 0.5
	else:
		$DreamerBody/Body.modulate.a = 1
	
	#
	# Setup
	#
		
	var input_dir: Vector2
	if Global.freecam: input_dir = Vector2.ZERO
	else: input_dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	
	var camera_basis: Basis = Basis.from_euler(Vector3(0, camera.rotation.y, 0))
	
	direction = (camera.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	var profile_2 = Time.get_ticks_usec()
	
	#
	# Face rotation stuff
	#
	
	$DreamerBody.look_at(camera.global_position)
	$DreamerBody.rotation.x = 0
	face_rotation = $DreamerBody.rotation.y
	if not face_rotation: face_rotation = 0
	
	var profile_3 = Time.get_ticks_usec()
	
	#
	# Aiming stuff
	#
		
	var mouse_point_angle
	
	if input_icon.using_gamepad:
		var direction_no_y = direction
		direction_no_y.y = 0
		
		var old_rotation = $HitCollision.rotation
		
		$HitCollision.look_at(global_position + direction_no_y)
		mouse_point_angle = $HitCollision.rotation.y# - deg_to_rad(45)
		
		$HitCollision.rotation = old_rotation
		
	
	mouse_point_angle = 0
	
	var profile_4 = Time.get_ticks_usec()
	
	#
	# Now begins the states
	#
		
	state_timer -= delta
		
	if state == STATE_DEATH:
		return
		
	if state == STATE_HIT:
		$DreamerBody/Animator.set("parameters/hit/blend_amount", 1.0)
		
		if state_timer < 0.0:
			state = STATE_NORMAL
			$DreamerBody/Animator.set("parameters/hit/blend_amount", 0.0)
	elif state == STATE_ATTACK:
		combo_timer -= delta
		
		$DreamerBody/Animator.set("parameters/walk/blend_amount", 0)
		
		if !combo_finish and Input.is_action_just_pressed("attack") and (current_weapon.cooldown <= 0):
			_attack()
		
		if state_timer < 0.0:
			state = STATE_NORMAL
	elif state == STATE_DIVE_ATTACK:
		$DreamerBody/Animator.set("parameters/walk/blend_amount", 0)
		
		if Input.is_action_just_pressed("attack") and (current_weapon.cooldown <= 0):
			_attack()
		
		if state_timer < 0.0:
			state = STATE_NORMAL
	elif state == STATE_SLAM_ATTACK:
		# Don't lower the timer if we haven't hit the ground yet!
		if is_on_floor():
			if state_timer < -1: 
				state_timer = 0.3
				$DreamerBody/Animator.set("parameters/jump/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
	
				Sounds.play($WeaponWoosh, Sounds.list.slam_attack)
				
				var attack_swooshy = Effects.list.attack_swooshy.slam_attack.instantiate()
				game.add_child(attack_swooshy)
					
				attack_swooshy.global_position = global_position + Vector3(0, -0.35, 0)
				attack_swooshy.play_effect()
				
				for body in $SlamCollision.get_overlapping_bodies():
					if body == self: continue
			
					if ("health" in body) and (body.health > 0):
						body.health -= 25
						
						var knockback = 7
						
						body.position.y += 0.2
						body.velocity = global_position.direction_to(body.global_position) * knockback
						body.velocity.y = 1.5
							
						if "mid_knockback" in body:
							body.mid_knockback = true
							
						if "on_knockback" in body:
							body.on_knockback()
		
			if state_timer < 0.0:
				state = STATE_NORMAL
	elif state == STATE_DODGING:
		$DreamerBody/Animator.set("parameters/walk/blend_amount", 0)
		
		if Input.is_action_just_pressed("attack") and (current_weapon.cooldown <= 0):
			_attack()
		
		if state_timer < 0.0:
			state = STATE_NORMAL
	elif state == STATE_TUNNEL_TRANSITION:
		transition_time_to_switch_camera -= delta
		
		if transition_time_to_switch_camera <= 0:
			transition_time_to_switch_camera = INF
			
			var current_room = camera.current_zone.get_meta("parent_room")
			
			var transition_room
			
			if current_room == transition_data.next_room.item: transition_room = transition_data.last_room
			else: transition_room = transition_data.next_room
			
			var transition_item = transition_room.item
			var transition_zone = transition_room.camera_zones[0]
			
			transition_data.tunnel.get_node("TunnelProcess").active = false
			
			camera.set_camera_zone(transition_zone)
		
		$DreamerBody/Animator.set("parameters/walk/blend_amount", 1)
		
		if state_timer < 0.0:
			state = STATE_NORMAL
		
	var profile_5 = Time.get_ticks_usec()
	
	# Set weapons
	var i = 0
	while i < slots.size():
		if ("cooldown" in slots[i]) and (slots[i].cooldown > 0): slots[i].cooldown -= delta
		
		if (state == STATE_NORMAL) and Input.is_action_just_pressed("hotbar_item_" + str(i + 1)):
			set_weapon_from_slot(i)
			
		i += 1
	
	# Normal stuff
	if state == STATE_NORMAL:
		var player_screen_pos = camera.unproject_position(global_position)
		face_left = player_screen_pos.x >= mouse_pos.x
			
		if direction:
			$DreamerBody/Animator.set("parameters/walk/blend_amount", abs(direction.length()))
		else:
			$DreamerBody/Animator.set("parameters/walk/blend_amount", 0)
		
		# Aiming
		if hostile:
			#$HitCollision.global_rotation.y = -mouse_point_angle
			
			var closest_enemy
			var closest_distance = 9999999
			
			var use_standard_aiming = true
					
			if use_standard_aiming:
				var from = camera.project_ray_origin(mouse_pos)
				var to = camera.project_ray_normal(mouse_pos) * 256
				
				$CursorFinder.global_position = from
				$CursorFinder.target_position = to
				$CursorFinder.force_raycast_update()
				
				var hit_position = $CursorFinder.get_collision_point()
				
				if hit_position: 
					$HitCollision.look_at(hit_position)
					
					var hit_object = $CursorFinder.get_collider()
					#if "interact_text" in hit_object:
					#	print("test")
			
			if get_my_weapon_info("ranged_weapon") or !$CursorFinder.is_colliding() or (!is_on_floor() and Input.is_action_pressed("alternate")):
				if !get_my_weapon_info("ranged_weapon") and !is_on_floor() and Input.is_action_pressed("alternate"): $DreamerBody/Animator.set("parameters/dive_attack/blend_amount", 1.0)
				
				for n in game.get_node("Entities").get_children():
					if !("health" in n): continue
					if n.health <= 0: continue
					
					if global_position.distance_squared_to(n.global_position) > (576): #16 ^ 2
						continue
						
					var screen_pos = camera.unproject_position(n.global_position)
					var distance = screen_pos.distance_squared_to(mouse_pos)
					
					if distance > (65536): #256 ^ 2
						continue
						
					if distance > closest_distance:
						continue
						
					closest_enemy = n
					closest_distance = distance
				
				if closest_enemy:
					$HitCollision.look_at(closest_enemy.global_position)
					$AimTarget.visible = true
					$AimTarget.global_position = closest_enemy.global_position
					use_standard_aiming = false
				else:
					$AimTarget.visible = false
			else:
				$DreamerBody/Animator.set("parameters/dive_attack/blend_amount", 0.0)
				$AimTarget.visible = false
		
			#if abs(rad_to_deg(mouse_point_angle) - (-90)) < 50:
			#	$HitCollision/Shape.shape.size.x = 1.5
			#else:
			#	$HitCollision/Shape.shape.size.x = 1.2
				
				
			if Input.is_action_just_pressed("attack") and (current_weapon.cooldown <= 0):
				if get_my_weapon_info("utility"):
					var remove = get_my_weapon_info("on_use").call(self, slots[current_slot])
					
					if remove:
						slots.remove_at(current_slot)
						
						# Don't let the player try and hold an item that doesn't exist
						if current_slot >= slots.size(): current_slot -= 1
						
						set_weapon_from_slot(current_slot)
				elif !is_on_floor() and Input.is_action_pressed("alternate") and (closest_enemy != null) and !StatusEffects.has_effect(self, "dive_cooldown"):
					state = STATE_DIVE_ATTACK
					
					StatusEffects.apply_effect(self, {
						"id": "dive_cooldown",
						"time_left": 2.0,
					})
					
					var effect = preload("res://scenes/effects/dive.tscn").instantiate()
					game.add_child(effect)
					
					effect.play(global_position, closest_enemy.global_position)
					
					var hit_sound = get_my_weapon_info("hit_sound")
					if hit_sound == null: hit_sound = Sounds.list.hit.heavy
					
					Sounds.play($HitEnemy, hit_sound)
					
					$DreamerBody/Animator.set("parameters/dive_attack/blend_amount", 0.0)
					
					var knockback = 2.5
					
					# This is done so that y-position does not affect knockback direction
					var pos_1 = global_position
					pos_1.y = 0
					var pos_2 = closest_enemy.global_position
					pos_2.y = 0
					
					closest_enemy.velocity = pos_1.direction_to(pos_2) * knockback
					
					closest_enemy.health -= get_my_weapon_info("damage")
					closest_enemy.on_knockback() 
					
					var pow = Effects.list.hit.pow.instantiate()
					game.add_child(pow)
					pow.global_position = closest_enemy.global_position
					
					pow.play()
					
					for n in game.get_node("Entities").get_children():
						if "aggression" in n: n.aggression -= 0.5
					
					state_timer = 0.5
					
					global_position = closest_enemy.global_position
					
				else: _attack()
				
			if (Input.is_action_just_pressed("jump") and is_on_floor()) or queue_jump:
				queue_jump = false
				
				velocity.y = jump_velocity
				$DreamerBody/Animator.set("parameters/jump/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
			
			if get_my_weapon_info("one_hand"): 
				$DreamerBody/Animator.set("parameters/one_hand/blend_amount", 1.0)
				$DreamerBody/Animator.set("parameters/hold_weapon/blend_amount", 0.0)
			else: 
				$DreamerBody/Animator.set("parameters/one_hand/blend_amount", 0.0)
				$DreamerBody/Animator.set("parameters/hold_weapon/blend_amount", 1.0)
		else:
			if input_dir.x > 0:
				face_left = false
			if input_dir.x < 0:
				face_left = true
				
			$DreamerBody/Animator.set("parameters/hold_weapon/blend_amount", 0.0)
			$DreamerBody/Animator.set("parameters/one_hand/blend_amount", 0.0)
	else:
		$AimTarget.visible = false
		
	if (state == STATE_ATTACK) or (state == STATE_DIVE_ATTACK):
		if Input.is_action_pressed("jump"): queue_jump = true
		
	if (state == STATE_NORMAL) or (state == STATE_ATTACK) or (state == STATE_DIVE_ATTACK):
		if Input.is_action_just_pressed("dodge"):
			if is_on_floor():
				dodge_direction = camera.transform.basis * Vector3(input_dir.x, 0, input_dir.y).normalized()
				
				$DreamerBody/Animator.set("parameters/dodge/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
				state = STATE_DODGING
				state_timer = 0.5
			elif !StatusEffects.has_effect(self, "slam_cooldown"):
				state = STATE_SLAM_ATTACK
				state_timer = -100
				combo_hits = 0
				combo_finish = false
				
				StatusEffects.apply_effect(self, {
					"id": "slam_cooldown",
					"time_left": 2.5,
				})
				
				camera.camera_shake = 0.1
		
	var profile_6 = Time.get_ticks_usec()
		
	# Rotate walking animation
	if is_on_floor() and ($DreamerBody/Animator.get("parameters/walk/blend_amount") > 0):
		walk_animation_time += delta * 25
		
		$DreamerBody.position.y = sin(walk_animation_time + 1) / 16
		$DreamerBody.rotation.z = sin(walk_animation_time / 2) / 16
	else:
		walk_animation_time = 0
		
		$DreamerBody.position.y /= 1 + (delta * 12)
		$DreamerBody.rotation.z /= 1 + (delta * 2.5)
		
	if is_on_floor():
		$DreamerBody/Animator.set("parameters/fall/blend_amount", 0)
	else:
		$DreamerBody/Animator.set("parameters/fall/blend_amount", 1)
		
	
	# This has to be handled after everything else because it's dependent on player hostility
	if face_left:
		$DreamerBody.rotation.y = face_rotation + deg_to_rad(180)
		$DreamerBody/Animator.set("parameters/layering/blend_amount", 1.0)
	else:
		$DreamerBody.rotation.y = face_rotation
		$DreamerBody/Animator.set("parameters/layering/blend_amount", 0.0)
	
	var profile_7 = Time.get_ticks_usec()
	
	#Global.profile_calculate([
		#profile_1,
		#profile_2,
		#profile_3,
		#profile_4,
		#profile_5,
		#profile_6,
		#profile_7
	#], "PLAYER")
