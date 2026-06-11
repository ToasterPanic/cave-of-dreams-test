extends Node

const ticks_per_ai_process = 3
var visual_optimization = true
var freecam = false
var fullbright = false
var extra_fruity_mode = false
var debug_show_markers = false
var developer = true

func set_visual_optimization(value: bool): visual_optimization = value
func set_freecam(value: bool): freecam = value
func set_fullbright(value: bool): fullbright = value
func set_debug_show_markers(value: bool): debug_show_markers = value
func set_developer(value: bool): developer = value

## Prints a message to the console.
func print(value: String):
	LimboConsole.print_line(value)
	prints(value)

## If developer mode is enabled, prints a message to the console.
func devprint(value: String): if developer: 
	LimboConsole.print_line(value)
	prints(value)

## If developer mode is enabled, prints a warning message to the console.
func devprintwarn(value: String): if developer: 
	LimboConsole.warn(value)
	push_warning(value)
	
## Prints an error message to the console, and optionally pauses execution
func printerr(value: String, pause_execution: bool = false):
	LimboConsole.error(value)
	if pause_execution: assert(false, value)
	else: push_error(value)

const enemies = {
	"dreamer": preload("res://scenes/dreamer.tscn")
}

func _ready() -> void:
	LimboConsole.register_command(set_developer, "developer", "Enable or disable developer mode")
	
	LimboConsole.register_command(set_visual_optimization, "visual_optimization", "Set whether to enable various code-based visual optimizations")
	LimboConsole.register_command(set_freecam, "freecam", "Enable or disable freecam")
	LimboConsole.register_command(set_fullbright, "fullbright", "Enable or disable fullbright")
	LimboConsole.register_command(set_debug_show_markers, "debug_show_markers", "Enable or disable debug_show_markers")
