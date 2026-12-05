extends Node

var dialogue = preload("res://assets/dialogue_boy/scene7.dialogue")

func _ready() -> void:
	DialogueManager.show_dialogue_balloon(dialogue)

func end():
	Transitioner.fade_to(load("res://scenes_boy/scene8.tscn"))
