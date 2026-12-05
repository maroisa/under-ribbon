extends ColorRect

const BGBoy = preload("res://globals/bg_boy.gd")

func _ready() -> void:
	BG.set_script(null)
	BG.set_script(BGBoy)
	
	if BG.has_method("_ready"):
		BG._ready()
	
	$AnimationPlayer.animation_finished.connect(func(anim_name):
		Transitioner.fade_to(load("res://scenes_boy/scene1.tscn")))
