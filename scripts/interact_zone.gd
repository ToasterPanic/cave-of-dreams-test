class_name InteractArea extends Area3D

## Emitted when the area is interacted with.
signal interact
## Emitted when the mouse starts touching this area.
signal selection_entered
## Emitted when the mouse stops touching this area.s
signal selection_exited

@export var label = "INTERACT"
@export var max_range: float = 3.0
