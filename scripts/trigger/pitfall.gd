extends Area3D

## The amount of damage this pitfall should deal when a player falls in
@export var damage := 50.0

## If true, entities will be deleted on contact.
@export var delete_non_players := true

func _ready() -> void:
	$ReturnMarker.visible = false

func _on_body_entered(body: Node3D) -> void:
	if body.name == "Player":
		body.health -= damage
		body.iframes = 2.0
		
		# Don't bother teleporting the player if they're dead
		if body.health > 0: body.global_position = $ReturnMarker.global_position
	elif delete_non_players and body.is_in_group("entity"):
		body.queue_free()
