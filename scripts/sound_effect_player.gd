class_name SoundEffectPlayer extends AudioStreamPlayer3D

var should_play_once = false
var delete_on_end = false

func start():
	play()
	
	await finished
	
	if delete_on_end: queue_free()
