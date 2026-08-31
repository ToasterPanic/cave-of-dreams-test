extends Area3D

## How long should the transition last?[br][br]
## Setting this too low will cause the player to still be in the tunnel after the transition ends, causing unintended behaviour.
## For a 4m tunnel, the default value will generally be fine.
@export var transition_time = 1.5

## Should this tunnel return the player to the hub after entering?
@export var return_to_hub: bool = false

## Whether this tunnel is actively running a transition or not.
var active = false

func _ready() -> void:
	if get_parent().is_in_group("return_to_hub"): return_to_hub = true

func _on_body_entered(body: Node3D) -> void:
	if active: return
	
	if body.name == "Player":
		active = true
		
		var entry = get_parent().get_parent().get_parent().get_meta("parent_entry")
		
		var next_room = null
		if "next_room" in entry: next_room = entry.next_room
		
		var last_room = entry
		
		body._start_tunnel_transition({
			"tunnel": get_parent(),
			"next_room": next_room,
			"last_room": last_room,
			"transition_time": transition_time,
			"return_to_hub": return_to_hub
		})
		
		get_parent().get_parent().get_parent().get_parent().populate_room(last_room)
		get_parent().get_parent().get_parent().get_parent().populate_room(next_room)
