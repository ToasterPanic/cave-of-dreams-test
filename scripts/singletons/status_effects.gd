extends Node

enum {
	STATUS_CREATE,
	STATUS_PROCESS,
	STATUS_DESTROY
}

var list = {
	"dive_cooldown": {
		"fancy_name": "Dive cooldown",
		"description": "You've dived recently, and must wait to do it again.",
		"on_tick": func(delta, status, effect, character): # WHY THE FUCK IS THIS HOW YOU HAVE TO INDENT I'M GONNA FUCKING HURL
	pass
	},
	
	"slam_cooldown": {
		"fancy_name": "Dive cooldown",
		"description": "You've dived recently, and must wait to do it again.",
	},
	
	"stamcrit": {
		"fancy_name": "Stamina critical",
		"description": "You've used up too much stamina! Think out your attacks a little more next time.",
	}
}

## Apply a status effect to a character.
func apply_effect(character: Node3D, effect: Dictionary) -> void:
	if !("id" in effect):
		assert(false, "Effect does not have ID!")
		
	if !("status_effects" in character):
		assert(false, "Character does not have status_effects!")
		
	for n in character.status_effects:
		if !("id" in n): continue
		
		if n.id == effect.id: return
		
	effect.first_process = true
	
	character.status_effects.push_back(effect)
	
## Check if a character has a status effect of a specified ID.
func has_effect(character: Node3D, id: String) -> bool:
	if !("status_effects" in character):
		assert(false, "Character does not have status_effects!")
		
	for effect in character.status_effects: if effect.id == id: return true
	
	return false
	
## Process status effects for a character.
func process_effects(character: Node3D, delta: float) -> void:
	if !("status_effects" in character):
		assert(false, "Character does not have status_effects!")
	
	for effect in character.status_effects:
		var list_item = list[effect.id]
		
		var status = STATUS_PROCESS
		
		if effect.first_process: status = STATUS_CREATE; effect.first_process = false
		
		if "time_left" in effect: 
			effect.time_left -= delta
			
			if effect.time_left <= 0.0:
				status = STATUS_DESTROY
				
		if "on_tick" in list_item: list_item.on_tick.call(delta, status, effect, character)
		
		if status == STATUS_DESTROY:
			character.status_effects.remove_at(character.status_effects.find(effect))
