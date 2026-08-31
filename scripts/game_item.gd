class_name GameItem extends Resource

## The item ID of this item.
@export var id: String = "basic_sword"
## The unique item ID of this item (i.e. the ID that identifies this instance specifically.)
@export var uuid: String = ""
## The current cooldown on this weapon.
@export var cooldown: float = 0.0
## Whether this item can be equipped in the hotbar.
@export var can_be_equipped: bool = true
## Whether an item is for sale or not (controls whether it has sale value or recycle value.)
@export var is_for_sale: bool = false
## The IDs of every sticker on this item.
@export var stickers = []

# 
# This is the point where class-specific info starts.
#

## In sticker items, what ID of sticker this item correlates to.
@export var sticker_id: String = "red"

func _init(data: Dictionary = {}) -> void:
	for key in data.keys():
		if !(key in self): continue
		
		self[key] = data[key]
	
	uuid = str(Global.uuid_counter)
	
	Global.uuid_counter += 1

## If used on an existing GameItem object, returns the icon that correlates with this item. 
func get_icon():
	if id == "sticker":
		if !ResourceLoader.exists("res://textures/stickers/%s.png" % [ sticker_id ]):
			return {
				"resource": load("res://textures/stickers/generic.png"),
				"scale": 0.75,
			}
		
		return {
			"resource": load("res://textures/stickers/%s.png" % [ sticker_id ]),
			"scale": 0.75,
		}
		
	return {
		"resource": load("res://textures/weapons/inhands/%s.png" % [ id ]),
		"scale": 1.0,
	}
