extends Node

var dialogue = preload("res://assets/dialogue_boy/end2.dialogue")

var texts = [
	[
		"Angger menghentikan langkahnya dan membalikkan badan menghadap padamu dengan senyuman ramah."
	],
	[
		"Kamu membalas ucapan pamitnya dengan anggukan ramah dan mengutarakannya agar ia berhati-hati di jalan."
	]
]


func _ready() -> void:
	AudioManager.play_bgm(AudioManager.BGM_ENDING)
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
			if GameManager.is_skipping:
				$Label.visible_characters = text_length
				break
			$Label.visible_characters += 1
			await get_tree().create_timer(0.01, false).timeout
		
		await get_tree().create_timer(0.08 if GameManager.is_skipping else 1.0, false).timeout
	$Label.text = ""
	$Label.visible_characters = 0

func end():
	Transitioner.fade_to(load("res://scenes/accumulation.tscn"))
