class_name GameItem extends Resource

## The item ID of this item.
var id: String = "basic_sword"
## The unique item ID of this item (i.e. the ID that identifies this instance specifically.)
var uuid: String = ""
## The current cooldown on this weapon.
var cooldown: float = 0.0
var stickers = []

func _init(data: Dictionary = {}) -> void:
	for key in data.keys():
		if !(key in self): continue
		
		self[key] = data[key]
	
	uuid = str(Global.uuid_counter)
	
	Global.uuid_counter += 1
