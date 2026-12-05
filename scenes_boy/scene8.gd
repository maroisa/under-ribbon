extends Node

var texts = [
	"BEEP... BEEP... BEEP... Belelektronik sekolah bergema panjang, menandakan seluruh rangkaian jam pelajaran di hari pertama resmi berakhir."
]


func _ready() -> void:
	AudioManager.play_bgm(AudioManager.BGM_EVENING_CHILL)
	$Label.text = ""
	$Label.visible_characters = 0
	
	var text_length = 0
	
	for i in texts:
		GameManager.add_log("", i)
		$Label.visible_characters = 0
		$Label.text = i
		text_length = i.length()
		while $Label.visible_characters < text_length:
			$Label.visible_characters += 1
			await get_tree().create_timer(0.01).timeout
		
		await get_tree().create_timer(1).timeout
	
	Transitioner.fade_to(load("res://scenes_boy/scene9.tscn"))
