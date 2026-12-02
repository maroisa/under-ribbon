extends Node

@onready var next_scene = preload("res://scenes/accumulation.tscn")

var dialogue = preload("res://assets/dialogue/end2.dialogue")

var texts = [
	[
		"Alya menghentikan langkahnya dan membalikkan badan menghadap padamu dengan senyuman ramah."
	],
	[
		"Kamu membalas ucapan pamitnya dengan anggukan ramah dan mengutarakannya agar ia berhati-hati di jalan."
	]
]


func _ready() -> void:
	$Label.text = ""
	$Label.visible_characters = 0
	DialogueManager.show_dialogue_balloon(dialogue)

func play_text(choice: int) -> void:
	$Label.text = ""
	$Label.visible_characters = 0
	
	var text_length = 0
	
	for i in texts[choice]:
		GameManager.add_log("", i)
		$Label.visible_characters = 0
		$Label.text = i
		text_length = i.length()
		while $Label.visible_characters < text_length:
			$Label.visible_characters += 1
			await get_tree().create_timer(0.01).timeout
		
		await get_tree().create_timer(1).timeout
	$Label.text = ""
	$Label.visible_characters = 0

func end():
	Transitioner.fade_to(next_scene)
