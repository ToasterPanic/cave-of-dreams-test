extends CharacterBody3D

const SPEED = 2.5
const JUMP_VELOCITY = 3.5

var walk_animation_time = 0
var face_rotation = 0
var face_left = false

var combatable = true

@export var awake = true

var iframes := 0.0
var health := 100.0
var ticks_until_ai_process := randi_range(0, Global.ticks_per_ai_process)
var time_since_last_ai_process := 0.0

var aggression := 0.0
var tension := 0.0
var fear := randf_range(0.0, 1.0)
var reduce_aggression := false

var current_weapon := "basic_handcannon"

enum {
	STATE_IDLE,
	STATE_MONITOR_ENEMY,
	STATE_BACKPEDAL,
	STATE_APPROACH_ENEMY,
	STATE_CHARGE_ATTACK,
	STATE_ATTACK,
	STATE_HIT,
	STATE_DEAD,
}

var state = STATE_APPROACH_ENEMY
var state_timer := 1.0

var direction := Vector3.ZERO 

var preserved_velocity = null

@onready var game = get_parent().get_parent()
@onready var player = game.get_node("Player")

@onready var navigation_agent: NavigationAgent3D = $Navigator

func _on_navigator_velocity_computed(safe_velocity: Vector3) -> void:
	if player.global_position.distance_squared_to(global_position) > Global.max_entity_process_distance:
		return
		
	velocity = safe_velocity
	move_and_slide()

func hit_me():
	iframes = 0.5
	health -= 10
	preserved_velocity
func get_my_weapon_info(value: String):
	return get_weapon_info(current_weapon, value)
	
func get_weapon_info(weapon: String, value: String):
	if value in Weapons.list[weapon]: 
		return Weapons.list[weapon][value]
	else: return null
	
func set_weapon(weapon: String):
	current_weapon = weapon
	$DreamerBody.set_inhand(weapon)
	
	var range = get_weapon_info(weapon, "range")
	if not range: range = 1
	var width = get_weapon_info(weapon, "width")
	if not width: width = 1
	
	range *= 0.9
	width *= 0.9
	
	$HitCollision/Shape.shape.size = Vector3(width, 1.0, range)
	
	$HitCollision/Shape.position.z = range * -0.5
	
func on_knockback(new_velocity: Vector3 = Vector3.ZERO) -> void:
	state = STATE_HIT 
	state_timer = 0.5
	
	preserved_velocity = velocity
	
	aggression = 1
	tension += 0.1
	
	navigation_agent.avoidance_enabled = false

func _ready() -> void:
	$DreamerBody/Animator.set("parameters/hold_weapon/blend_amount", 1.0)
	set_weapon(current_weapon)
	
func _process(delta: float) -> void:
	$Aggression.text = str(aggression)
	if player.global_position.distance_squared_to(global_position) > Global.max_entity_process_distance:
		return
	
	if iframes > 0:
		iframes -= delta
		$DreamerBody/Body.modulate.a = 0.5
	else:
		$DreamerBody/Body.modulate.a = 1
		
	if get_my_weapon_info("ranged_weapon"):
		var target = get_node("RangedTarget") if has_node("RangedTarget") else null
				
		if !target:
			target = Effects.list.ranged_target.instantiate()
			add_child(target)
			target.visible = false
			
		target.global_position = lerp(
			target.global_position,  
			player.global_position, 
			clamp(delta * 3, 0.0, 1.0)
		)
		
		

func _physics_process(delta: float) -> void:
	$DreamerBody.look_at(player.camera.global_position)
	$DreamerBody.rotation.x = 0
	face_rotation = $DreamerBody.rotation.y
	
	if face_left:
		$DreamerBody.rotation.y = face_rotation + deg_to_rad(180)
		$DreamerBody/Animator.set("parameters/layering/blend_amount", 1.0)
	else:
		$DreamerBody.rotation.y = face_rotation
		$DreamerBody/Animator.set("parameters/layering/blend_amount", 0.0)

	if reduce_aggression: 
		aggression -= delta * 0.2 * (1 - tension)
		if aggression < 0: aggression = 0
	
	if player.global_position.distance_squared_to(global_position) > 360 ^ 2:
		if abs(velocity.length_squared()) > 0: velocity = Vector3()
		return
		
	if aggression < min(fear / 2.0, 0.5): aggression = min(fear / 2.0, 0.5)
		
	var intended_velocity = velocity
	
	if not is_on_floor():
		intended_velocity += get_gravity() * delta
		
	if preserved_velocity:
		velocity = preserved_velocity
		preserved_velocity = null
	
	ticks_until_ai_process -= 1
	
	if awake and (ticks_until_ai_process <= 0):
		state_timer -= time_since_last_ai_process + delta
		time_since_last_ai_process = 0
		ticks_until_ai_process = Global.ticks_per_ai_process
		
		direction = Vector3.ZERO
		
		var viewport_half = (get_viewport().get_visible_rect().size / 2.0)
		var player_position = Vector2.ZERO #camera.unproject_position(global_transform.origin)
			
		var mouse_point_angle = player_position.angle_to_point(get_viewport().get_mouse_position())
		
		if combatable:
			#$DreamerBody/Body/ArmPivot.rotation.z = mouse_point_angle
			
			if (rad_to_deg(mouse_point_angle) < -90) or (rad_to_deg(mouse_point_angle) > 90):
				#face_left = true
				
				var mouse_pos = get_viewport().get_mouse_position()
				mouse_pos.y = (viewport_half.y) + ((viewport_half.y) - mouse_pos.y)
				
				#$DreamerBody/Body/ArmPivot.rotation.z = viewport_half.angle_to_point(mouse_pos)
			else:
				#face_left = false
				$DreamerBody/Body/ArmPivot.scale.y = 1
				$DreamerBody/Body/ArmPivot.scale.x = 1
		else:
			$DreamerBody/Body/ArmPivot.global_rotation.y = face_rotation
			$DreamerBody/Body/ArmPivot.scale.y = 1
			$DreamerBody/Body/ArmPivot.scale.x = 1
			$DreamerBody/Body/ArmPivot.rotation.z = 0
		
		if false:
			intended_velocity.y = JUMP_VELOCITY
			$DreamerBody/Animator.set("parameters/jump/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
		if state == STATE_APPROACH_ENEMY:
			if aggression < 0.5: state = STATE_MONITOR_ENEMY
			
			navigation_agent.set_target_position(player.global_position)
					
			var next_path_position: Vector3 = navigation_agent.get_next_path_position()
			direction = global_position.direction_to(next_path_position)
			
			$HitCollision.look_at(player.global_position)
			$HitCollision.rotation.x = 0
			
			if (
				get_my_weapon_info("ranged_weapon") and 
				(state_timer <= 0) and 
				((player.global_position - global_position).length() < 12) and 
				(aggression > 0.3)
			):
				state = STATE_CHARGE_ATTACK
				state_timer = 2
				
				var target = get_node("RangedTarget") if has_node("RangedTarget") else null
				
				if !target:
					target = Effects.list.ranged_target.instantiate()
					add_child(target)
					
				target.global_position = player.global_position
				target.get_node("Sprite").play("default", 1.5 / state_timer)
				
				$DreamerBody/Animator.set("parameters/charge_weapon/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
			elif (
				get_my_weapon_info("range") and 
				((player.global_position - global_position).length() < (get_my_weapon_info("range") * 0.8)) and 
				(aggression > 0.3) and
				(randf_range(0.0, 1.0) < aggression)
			):
				state = STATE_CHARGE_ATTACK
				state_timer = 0.6
				
				$DreamerBody/Animator.set("parameters/charge_weapon/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
				$DreamerBody/Animator.set("parameters/charge_speed/scale", 1 / state_timer)
		elif state == STATE_MONITOR_ENEMY:
			if aggression > 0.5: state = STATE_APPROACH_ENEMY
			
			navigation_agent.set_target_position(player.global_position)
					
			if player.global_position.distance_to(global_position) > 5 * max((1 - fear) * (1 - aggression), 0.22):
				var next_path_position: Vector3 = navigation_agent.get_next_path_position()
				direction = global_position.direction_to(next_path_position)
				
				$HitCollision.look_at(player.global_position)
				$HitCollision.rotation.x = 0
			else:
				direction = Vector3()
				state = STATE_BACKPEDAL
			
		elif state == STATE_BACKPEDAL:
			if aggression > 0.5: state = STATE_APPROACH_ENEMY
			
			navigation_agent.set_target_position(player.global_position)
					
			if player.global_position.distance_to(global_position) > 5.5 * max((1 - fear) * (1 - aggression), 0.22):
				state = STATE_MONITOR_ENEMY
			elif $HitCollision/BackupCheck.is_colliding():	
				var next_path_position: Vector3 = navigation_agent.get_next_path_position()
				direction = -global_position.direction_to(next_path_position)
				
				$HitCollision.look_at(player.global_position)
				$HitCollision.rotation.x = 0
				
			if (
				!get_my_weapon_info("ranged_weapon") and 
				get_my_weapon_info("range") and 
				((player.global_position - global_position).length() < (get_my_weapon_info("range") * 0.8)) and 
				(randf_range(0.00, 1.0) < 0.05)
			):
				state = STATE_CHARGE_ATTACK
				state_timer = 0.6
				
				$DreamerBody/Animator.set("parameters/charge_weapon/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
				$DreamerBody/Animator.set("parameters/charge_speed/scale", 1 / state_timer)
		elif state == STATE_CHARGE_ATTACK:
			if get_my_weapon_info("ranged_weapon"):
				var target = get_node("RangedTarget") if has_node("RangedTarget") else null
				
				target.visible = true
				
				$HitCollision.look_at(target.global_position)
			
			if state_timer <= 0:
				state = STATE_ATTACK
				
				var woosh_sound = get_my_weapon_info("woosh_sound")
				if woosh_sound == null: woosh_sound = Sounds.list.woosh.standard
				
				Sounds.play($WeaponWoosh, woosh_sound)
				$WeaponWoosh.volume_linear *= 0.5
				
				var damage = get_my_weapon_info("damage_npc")
				if !damage: damage = get_my_weapon_info("damage")
				if !damage: damage = 15
					
				if get_my_weapon_info("ranged_weapon"):
					var target = get_node("RangedTarget") if has_node("RangedTarget") else null
					
					if target: target.visible = false
					
					var projectile = get_my_weapon_info("projectile").instantiate()
					
					game.add_child(projectile)
					projectile.global_position = global_position
					projectile.rotation = $HitCollision.rotation
					projectile.rotation.y = projectile.rotation.y
					projectile.creator = self
					projectile.damage = damage
					
					projectile.pow()
				else:
					$DreamerBody/Animator.set("parameters/swing_weapon/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
					
					var swooshy_id = get_my_weapon_info("attack_swooshy")
					if not swooshy_id: swooshy_id = "slash"
					
					var attack_swooshy = Effects.list.attack_swooshy[swooshy_id].instantiate()
					game.add_child(attack_swooshy)
					
					var attack_swooshy_scale = get_my_weapon_info("attack_swooshy_scale")
					if attack_swooshy_scale: attack_swooshy.scale = attack_swooshy_scale
		
					attack_swooshy.global_position = global_position
					attack_swooshy.global_rotation.y = $HitCollision.global_rotation.y + attack_swooshy.global_rotation.y
					attack_swooshy.play_effect()
					
					if player in $HitCollision.get_overlapping_bodies():
						if player.iframes <= 0:
							player.health -= damage
							player.on_hit(self)
						
				state_timer = 0.5
		elif state == STATE_ATTACK:
			if state_timer <= 0:
				state = STATE_APPROACH_ENEMY
				state_timer = 2.0
		elif state == STATE_HIT:
			$DreamerBody/Animator.set("parameters/charge_weapon/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_ABORT)
			$DreamerBody/Animator.set("parameters/hit/blend_amount", 1.0)
			$DreamerBody/Animator.set("parameters/dead/blend_amount", 0.0)
			
			if health <= 0:
				if (state_timer <= 0) or is_on_floor():
					state = STATE_DEAD
					collision_layer = 0
					game.gamemaster_timer = 0
			elif state_timer <= 0:
				$DreamerBody/Animator.set("parameters/hit/blend_amount", 0.0)
				
				state = STATE_APPROACH_ENEMY
		elif state == STATE_DEAD:
			if is_on_floor():
				$DreamerBody/Animator.set("parameters/dead/blend_amount", 1.0)
			else:
				$DreamerBody/Animator.set("parameters/dead/blend_amount", 0.0)
				
		if (state != STATE_CHARGE_ATTACK) and has_node("RangedTarget"):
			get_node("RangedTarget").visible = false
	else:
		time_since_last_ai_process += delta
	
	var camera_right = game.get_node("PlayerCamera").global_transform.basis.x
	
	if typeof(camera_right) == TYPE_VECTOR3:
		var dot_direction = direction.dot(camera_right)
		
		if dot_direction > 0:
			face_left = false
		if dot_direction < 0:
			face_left = true
	
	if direction:
		intended_velocity.x = direction.x * SPEED
		intended_velocity.z = direction.z * SPEED
		
		$DreamerBody/Animator.set("parameters/walk/blend_amount", abs(direction.length()))
		
		navigation_agent.avoidance_enabled = true
		navigation_agent.set_velocity(intended_velocity)
	else:
		intended_velocity.x = move_toward(intended_velocity.x, 0, delta * 4)
		intended_velocity.z = move_toward(intended_velocity.z, 0, delta * 4)
		
		$DreamerBody/Animator.set("parameters/walk/blend_amount", 0)
		
		navigation_agent.avoidance_enabled = false
		
		velocity = intended_velocity
		move_and_slide()
	
		
	if direction and is_on_floor():
		walk_animation_time += delta * 25
		
		$DreamerBody.position.y = sin(walk_animation_time + 1) / 16
		$DreamerBody.rotation.z = sin(walk_animation_time / 2) / 16
	else:
		walk_animation_time = 0
		
		$DreamerBody.rotation.z /= 1 + (delta * 2.5)
		
		$DreamerBody.position.y /= 1 + (delta * 12)
		
	if is_on_floor():
		$DreamerBody/Animator.set("parameters/fall/blend_amount", 0)
		$DreamerBody/Animator.set("parameters/leap/blend_amount", 0)
	else:
		if velocity.y < 0:
			$DreamerBody/Animator.set("parameters/fall/blend_amount", 1)
			$DreamerBody/Animator.set("parameters/leap/blend_amount", 0)
		else:
			$DreamerBody/Animator.set("parameters/fall/blend_amount", 0)
			$DreamerBody/Animator.set("parameters/leap/blend_amount", 1)
	
	#$Shadow.global_position.y = $Floorcast.get_collision_point().y + 0.01
	
