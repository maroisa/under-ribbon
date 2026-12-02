extends Node

@onready var next_scene = preload("res://scenes/scene5.tscn")
@onready var next_scene2 = preload("res://scenes/scene6.tscn")


@onready var dialogue = preload("res://assets/dialogue/scene4.dialogue")

func _ready() -> void:
	DialogueManager.show_dialogue_balloon(dialogue)

func end(choice: int):
	GameManager.hobby_choice = choice
	
	if choice == 5: 
		Transitioner.fade_to(next_scene2)
		return
	
	Transitioner.fade_to(next_scene)
