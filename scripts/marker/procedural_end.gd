@tool
extends Node3D

## Width of the editor doorway preview. Only shows in editor.
@export var width = 2.0
## Height of the editor doorway preview. Only shows in editor.
@export var height = 2.0
## TODO: Figure out what the fuck this is???
@export var s: Array[String] = []

func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		DebugDraw3D.draw_box(global_position + Vector3(0, (height / 2.0), 0), quaternion.normalized(), Vector3(0.001, height, width), Color(0, 1, 0), true)
