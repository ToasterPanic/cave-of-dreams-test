extends Node

const ticks_per_ai_process = 2
const max_entity_process_distance = 512 ^ 2

var visual_optimization = true
var freecam = false
var fullbright = false
var extra_fruity_mode = false
var debug_show_markers = false
var smooth_camera_movement = false
var game_master_flow_speed = 1.0
var developer = OS.is_debug_build() # If in editor, it should be enabled by default.
var selected

var uuid_counter = 0

var player_inventory = []
var player_currency = 0
var selected_map = preload("res://scenes/maps/hub.tscn")

var currency_sizes: Dictionary = {
	1: Color.hex(0xf2ff00FF),
	5: Color.hex(0xFFA100FF),
	10: Color.hex(0x00F7FFFF),
	100: Color.hex(0x000DFFFF),
	1000: Color.hex(0xE600FFFF)
}

func set_visual_optimization(value: bool): visual_optimization = value
func set_freecam(value: bool): freecam = value
func set_fullbright(value: bool): fullbright = value
func set_debug_show_markers(value: bool): debug_show_markers = value
func set_developer(value: bool): developer = value
func set_game_master_flow_speed(value: float): game_master_flow_speed = value

func t_fc(): 
	freecam = !freecam
	visual_optimization = !freecam
	
func t_fb(): fullbright = !fullbright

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
	
## Calculate the time it took to do things. Simply provide an array with several Time.get_ticks_usec() values, and a name for it to print under.
func profile_calculate(array: Array[int], name: String) -> void:
	if !developer: return
	
	print("[" + name + "] Profile results:")
	
	for n in array:
		var index = array.find(n)
		
		if index == 0: continue
		
		var difference = n - array[index - 1]
		
		print("[" + name + "] #" + str(index) + ": " + str(difference) + "usec")
		
	print("[" + name + "] Total time: " + str(array[array.size() - 1] - array[0]) + "usec")

const enemies = {
	"breakable_crate": preload("res://scenes/living/breakable_crate.tscn"),
	"dreamer": preload("res://scenes/dreamer.tscn"),
	"slime": preload("res://scenes/living/slime.tscn")
}

func _ready() -> void:
	LimboConsole.register_command(t_fc, "t_fc", "Toggle freecam + visual optimizations in one short cmd")
	LimboConsole.register_command(t_fb, "t_fb", "Toggle fullbright")
	
	LimboConsole.register_command(set_developer, "developer", "Enable or disable developer mode")
	
	LimboConsole.register_command(set_visual_optimization, "visual_optimization", "Set whether to enable various code-based visual optimizations")
	LimboConsole.register_command(set_freecam, "freecam", "Enable or disable freecam")
	LimboConsole.register_command(set_fullbright, "fullbright", "Enable or disable fullbright")
	LimboConsole.register_command(set_debug_show_markers, "debug_show_markers", "Enable or disable debug_show_markers")
	LimboConsole.register_command(set_game_master_flow_speed, "game_master_flow_speed", "Basically, the speed at which aggression swaps between NPCs. Nice for debugging.")
