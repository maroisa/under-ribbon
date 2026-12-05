extends Node


var dialogue = preload("res://assets/dialogue_boy/scene1.dialogue")

func _ready() -> void:
	AudioManager.play_bgm(AudioManager.BGM_DAY)
	DialogueManager.show_dialogue_balloon(dialogue)

func end():
	Transitioner.fade_to(load("res://scenes_boy/scene2.tscn"))
