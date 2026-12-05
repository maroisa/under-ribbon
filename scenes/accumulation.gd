extends TextureRect

@onready var label: Label = %Label


func _ready() -> void:
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.text = build_accumulation_text()

	$M/P/M/VB/Button.pressed.connect(func() -> void:
		GameManager.reset_points()
		Transitioner.fade_to(load("res://scenes/credits.tscn"))
	)


func build_accumulation_text() -> String:
	var ending: GameManager.Ending = GameManager.determine_ending()
	var traits: Dictionary = GameManager.get_dominant_traits()
	var total_score: int = GameManager.get_total_score()

	var lines: PackedStringArray = [
		"HASIL AKUMULASI POIN - %s" % GameManager.username,
		"Ending Tercapai: %s" % get_ending_title(ending),
		"",
		"Rincian Poin:",
		"• Relation      : %d poin" % GameManager.relation,
		"• Processing    : Active (%d)  |  Reflective (%d)  -> Dominan: %s" % [
			GameManager.active,
			GameManager.reflective,
			format_trait_label(traits["processing"]),
		],
		"• Perception    : Sensory (%d) |  Intuitive (%d)   -> Dominan: %s" % [
			GameManager.sensory,
			GameManager.intuitive,
			format_trait_label(traits["perception"]),
		],
		"• Input         : Visual (%d)  |  Verbal (%d)      -> Dominan: %s" % [
			GameManager.visual,
			GameManager.verbal,
			format_trait_label(traits["input"]),
		],
		"• Understanding : Sequential (%d) | Global (%d)   -> Dominan: %s" % [
			GameManager.sequential,
			GameManager.global,
			format_trait_label(traits["understanding"]),
		],
		"• Total Poin    : %d poin" % total_score,
		"",
		"Kesimpulan:",
		"%s %s" % [get_ending_conclusion(ending), build_trait_conclusion(traits)],
	]

	return "\n".join(lines)


func get_ending_title(ending: GameManager.Ending) -> String:
	match ending:
		GameManager.Ending.END_3:
			return "Ending 3 - Lebih Dekat dari Teman (Romantis / Lorong)"
		GameManager.Ending.END_2:
			return "Ending 2 - Teman Baik"
		GameManager.Ending.END_1, _:
			return "Ending 1 - Pulang Mandiri"


func get_ending_conclusion(ending: GameManager.Ending) -> String:
	match ending:
		GameManager.Ending.END_3:
			return "Keberanian dan perhatianmu sepanjang hari pertama berhasil mencairkan suasana serta menumbuhkan kedekatan spesial dengan Alya."
		GameManager.Ending.END_2:
			return "Sikap ramah dan saling menghargai membuatmu berhasil menjalin pertemanan baru yang hangat dan nyaman bersama Alya."
		GameManager.Ending.END_1, _:
			return "Kamu memilih menjaga jarak dan menjalani hari pertama secara mandiri, sehingga hubunganmu dengan Alya masih sebatas teman sebangku biasa."


func build_trait_conclusion(traits: Dictionary) -> String:
	var processing_desc: String
	match traits["processing"]:
		"active":
			processing_desc = "proaktif dan berani mengambil inisiatif (Active)"
		"reflective":
			processing_desc = "tenang, pemikir, dan penuh pertimbangan (Reflective)"
		_:
			processing_desc = "seimbang antara berinisiatif dan mempertimbangkan situasi dengan tenang"

	var perception_desc: String
	match traits["perception"]:
		"sensory":
			perception_desc = "peka terhadap kenyamanan serta detail nyata di sekitar (Sensory)"
		"intuitive":
			perception_desc = "peka terhadap perasaan dan empati lawan bicara (Intuitive)"
		_:
			perception_desc = "seimbang dalam memperhatikan detail sekitar maupun perasaan orang lain"

	var input_desc: String
	match traits["input"]:
		"visual":
			input_desc = "cenderung menangkap suasana melalui pengamatan visual (Visual)"
		"verbal":
			input_desc = "nyaman membangun kedekatan lewat obrolan dan diskusi langsung (Verbal)"
		_:
			input_desc = "nyaman baik dalam mengamati secara visual maupun berkomunikasi langsung"

	var understanding_desc: String
	match traits["understanding"]:
		"sequential":
			understanding_desc = "memahami materi secara runtut dan langkah demi langkah (Sequential)"
		"global":
			understanding_desc = "memahami informasi melalui gambaran besar dan keterkaitan konsep secara menyeluruh (Global)"
		_:
			understanding_desc = "seimbang antara belajar terstruktur secara bertahap maupun melihat gambaran besar"

	return "Dari pilihan tindakanmu, kamu menunjukkan karakter yang %s, %s, %s, serta %s." % [
		processing_desc,
		perception_desc,
		input_desc,
		understanding_desc,
	]


func format_trait_label(trait_key: String) -> String:
	if trait_key == "balanced":
		return "Seimbang"
	return trait_key.capitalize()
