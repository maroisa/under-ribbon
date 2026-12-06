extends Control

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
		Transitioner.fade_to(load("res://scenes/scene1.tscn")))
	
	%SettingsTab/BackButton.pressed.connect(func():
		%MainTab.show()
		%SettingsTab.hide())
	
	%SettingsTab/M/VB/Fullscreen/CheckButton.toggled.connect(func(toggled_on: bool):
		if toggled_on:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			return
		
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED))
	
	var master_slider = $BG/M/P/M/SettingsTab/M/VB/MasterVolume/HSlider
	var music_slider = $BG/M/P/M/SettingsTab/M/VB/MusicVolume/HSlider
	var voice_slider = $BG/M/P/M/SettingsTab/M/VB/VoiceVolume/HSlider

	master_slider.value = AudioManager.master_volume
	music_slider.value = AudioManager.music_volume
	voice_slider.value = AudioManager.voice_volume

	$BG/M/P/M/SettingsTab/M/VB/MasterVolume/Label.text = "Master Volume (" + str(int(AudioManager.master_volume)) + "%)"
	$BG/M/P/M/SettingsTab/M/VB/MusicVolume/Label.text = "Music Volume (" + str(int(AudioManager.music_volume)) + "%)"
	$BG/M/P/M/SettingsTab/M/VB/VoiceVolume/Label.text = "Voice Volume (" + str(int(AudioManager.voice_volume)) + "%)"

	master_slider.drag_ended.connect(on_master_drag_ended)
	music_slider.drag_ended.connect(on_music_drag_ended)
	voice_slider.drag_ended.connect(on_voice_drag_ended)

func on_master_drag_ended(value_changed: bool):
	if !value_changed:
		return
	
	var label = $BG/M/P/M/SettingsTab/M/VB/MasterVolume/Label
	var value = $BG/M/P/M/SettingsTab/M/VB/MasterVolume/HSlider.value
	label.text = "Master Volume (" + str(int(value)) + "%)"
	AudioManager.set_master_volume(value)

func on_music_drag_ended(value_changed: bool):
	if !value_changed:
		return
	
	var label = $BG/M/P/M/SettingsTab/M/VB/MusicVolume/Label
	var value = $BG/M/P/M/SettingsTab/M/VB/MusicVolume/HSlider.value
	label.text = "Music Volume (" + str(int(value)) + "%)"
	AudioManager.set_music_volume(value)

func on_voice_drag_ended(value_changed: bool):
	if !value_changed:
		return
	
	var label = $BG/M/P/M/SettingsTab/M/VB/VoiceVolume/Label
	var value = $BG/M/P/M/SettingsTab/M/VB/VoiceVolume/HSlider.value
	label.text = "Voice Volume (" + str(int(value)) + "%)"
	AudioManager.set_voice_volume(value)
