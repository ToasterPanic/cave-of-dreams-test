extends Button

var status = {
	"id": "dive_cooldown",
	"time_left": 3.2,
}
var player = null
var started = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if !started: return
	
	if status.time_left <= 0.0:
		queue_free()
		return
	
	$Sprite.texture = load("res://textures/status_effects/" + status.id + ".png")
	
	$Label.text = str(ceili(status.time_left))
