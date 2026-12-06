extends Node

var texts = [
	"Kamu melangkah keluar menyusuri koridor dan melewati gerbang utama sekolah seorang diri di bawah naungan sinar senja. Tidak ada percakapan berkesan atau hubungan dekat yang terjalin dengan teman sebangkumu.",
	"Bagi Angger maupun dirimu, hari pertama ini hanya berlalu sebagai formalitas murid baru yang saling menjaga jarak. Kamu menyampirkan tas di pundak dan melanjutkan perjalanan pulang menuju rumah secara mandiri.",
	
]


func _ready() -> void:
	AudioManager.play_bgm(AudioManager.BGM_ENDING)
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
	
	Transitioner.fade_to(load("res://scenes/accumulation.tscn"))
