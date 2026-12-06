extends Node

var dialogue = preload("res://assets/dialogue_boy/end3.dialogue")

var texts = [
	[
		"Kamu tersenyum ramah dan mengutarakan bahwa kamu sangat senang bisa berjalan bersamanya.",
		"Setibanya di gerbang depan, Angger memegang tali tasnya erat-erat lalu menatap matamu penuh kehangatan.",
	],
	[
		"Angger melambaikan tangannya dengan senyuman anggun sebelum melangkah menuju mobil jemputannya. Kamu memperhatikan langkahnya dengan perasaan hangat saat hari pertama sekolah resmi usai."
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
