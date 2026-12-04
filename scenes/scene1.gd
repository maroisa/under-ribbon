extends Node


var dialogue = preload("res://assets/dialogue/scene1.dialogue")

func _ready() -> void:
	AudioManager.play_day_bgm()
	DialogueManager.show_dialogue_balloon(dialogue)

func end():
	Transitioner.fade_to(load("res://scenes/scene2.tscn"))
