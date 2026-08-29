extends Button

var weapon: GameItem
var player = null
var started = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if !started: return
	
	var icon = weapon.get_icon()
	
	$Sprite.texture = icon.resource
	$Sprite.offset_transform_scale = Vector2(icon.scale, icon.scale)
	
	if weapon.cooldown > 0:
		$Cooldown.visible = true
		$Cooldown.max_value = Weapons.list[weapon.id].recharge_time
		$Cooldown.value = weapon.cooldown
	else:
		$Cooldown.visible = false
		
	if player.current_weapon == weapon: modulate.v = 1.0
	else: modulate.v = 0.5
