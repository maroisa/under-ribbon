extends Node

var dialogue = preload("res://assets/dialogue/scene7.dialogue")

func _ready() -> void:
	DialogueManager.show_dialogue_balloon(dialogue)

func end():
	Transitioner.fade_to(load("res://scenes/scene8.tscn"))
