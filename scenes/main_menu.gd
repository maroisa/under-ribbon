extends Control

@onready var next_scene = preload("res://scenes/scene1.tscn")

func _ready() -> void:
	%MainTab.show()
	%SettingsTab.hide()
	
	for child in %MainTab/C/VB.get_children():
		child.mouse_entered.connect(func():
			create_tween().tween_property(child, "scale", Vector2(1.1, 1.1), 0.05))
		child.mouse_exited.connect(func():
			create_tween().tween_property(child, "scale", Vector2(1, 1), 0.05))

	%MainTab/C/VB/ExitButton.pressed.connect(func():
		get_tree().quit())
	
	%MainTab/C/VB/SettingButton.pressed.connect(func():
		%MainTab.hide()
		%SettingsTab.show())
	
	%MainTab/C/VB/StartButton.pressed.connect(func():
		GameManager.reset_points()
		Transitioner.fade_to(next_scene))
	
	%SettingsTab/BackButton.pressed.connect(func():
		%MainTab.show()
		%SettingsTab.hide())
	
	%SettingsTab/Fullscreen/CheckButton.toggled.connect(func(toggled_on: bool):
		if toggled_on:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			return
		
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED))
