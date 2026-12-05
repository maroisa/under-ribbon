extends Node


const choice_text = [
	"Kamu menceritakan bahwa kamu suka bermain video game di rumah untuk mengisi waktu luang.",
	"Kamu menjawab bahwa kamu sering mendengarkan musik di rumah saat santai.",
	"Kamu menyebutkan bahwa di waktu luang kamu cukup sering membaca buku di rumah.",
	"Kamu menceritakan bahwa kamu tertarik pada dunia penulisan dan terkadang mencoba menulis cerita sendiri di waktu luang.",
]

const choice_text2 = [
	"Pertanyaan itu dilontarkannya dengan nada ramah namun tetap menjaga kesopanan sebagai teman sebangku yang baru dikenal.",
	"Kamu menyebutkan genre atau musisi yang biasa kamu dengarkan, dan Angger menyimak dengan sopan sembari menikmati makanannya.",
	"Kalian bertukar beberapa judul secara singkat, menemukan titik temu obrolan yang menyenangkan tanpa terasa memaksakan kedekatan.",
	"Ia mengapresiasi hobimu dengan nada jujur dan santun, menghargai bakat teman barunya."
]


const choices = [ "bermain", "musik", "membaca", "menulis", "kerja" ]

var dialogue = preload("res://assets/dialogue_boy/scene5.dialogue")

func _ready() -> void:
	AudioManager.play_bgm(AudioManager.BGM_CANTEEN)
	$Label.text = ""
	$Label.visible_characters = 0

	DialogueManager.show_dialogue_balloon(dialogue, choices[GameManager.hobby_choice])

func end():
	Transitioner.fade_to(load("res://scenes_boy/scene6.tscn"))


func play_text() -> void:
	$Label.text = ""
	$Label.visible_characters = 0
	
	var text_length = 0
	
	$Label.visible_characters = 0
	GameManager.add_log("", choice_text[GameManager.hobby_choice])
	$Label.text = choice_text[GameManager.hobby_choice]
	text_length = choice_text[GameManager.hobby_choice].length()
	while $Label.visible_characters < text_length:
		if GameManager.is_skipping:
			$Label.visible_characters = text_length
			break
		$Label.visible_characters += 1
		await get_tree().create_timer(0.01, false).timeout
	
	await get_tree().create_timer(0.08 if GameManager.is_skipping else 1.0, false).timeout
	$Label.text = ""
	$Label.visible_characters = 0

func play_text2() -> void:
	$Label.text = ""
	$Label.visible_characters = 0
	
	var text_length = 0
	
	$Label.visible_characters = 0
	GameManager.add_log("", choice_text2[GameManager.hobby_choice])
	$Label.text = choice_text2[GameManager.hobby_choice]
	text_length = choice_text2[GameManager.hobby_choice].length()
	while $Label.visible_characters < text_length:
		if GameManager.is_skipping:
			$Label.visible_characters = text_length
			break
		$Label.visible_characters += 1
		await get_tree().create_timer(0.01, false).timeout
	
	await get_tree().create_timer(0.08 if GameManager.is_skipping else 1.0, false).timeout
	$Label.text = ""
	$Label.visible_characters = 0

func play_text_kerja() -> void:
	var text = "Ia menanyakan sedikit tentang bidang yang kamu jalani tanpa terkesan terlalu mencampuri urusan pribadi, menunjukkan kesopanan khas murid baru."
	
	$Label.text = ""
	$Label.visible_characters = 0
	
	var text_length = 0
	
	$Label.visible_characters = 0
	GameManager.add_log("", text)
	$Label.text = text
	text_length = text.length()
	while $Label.visible_characters < text_length:
		if GameManager.is_skipping:
			$Label.visible_characters = text_length
			break
		$Label.visible_characters += 1
		await get_tree().create_timer(0.01, false).timeout
	
	await get_tree().create_timer(0.08 if GameManager.is_skipping else 1.0, false).timeout
	$Label.text = ""
	$Label.visible_characters = 0

func play_obrolansingkat():
	var text = "Obrolan singkat di meja kafe sekolah berjalan dengan tenang dan tertata. Meskipun ini adalah hari pertama dan kalian belum saling mengenal sebelumnya, sikap saling menghargai membuat rasa canggung perlahan mencair."
	
	$Label.text = ""
	$Label.visible_characters = 0
	
	var text_length = 0
	
	$Label.visible_characters = 0
	GameManager.add_log("", text)
	$Label.text = text
	text_length = text.length()
	while $Label.visible_characters < text_length:
		if GameManager.is_skipping:
			$Label.visible_characters = text_length
			break
		$Label.visible_characters += 1
		await get_tree().create_timer(0.01, false).timeout
	
	await get_tree().create_timer(0.08 if GameManager.is_skipping else 1.0, false).timeout
	$Label.text = ""
	$Label.visible_characters = 0

func play_obrolansingkat2() -> void:
	var text = "Kamu mengangguk pelan, menyetujui bahwa beradaptasi di sekolah baru memang membutuhkan waktu."
	
	$Label.text = ""
	$Label.visible_characters = 0
	
	var text_length = 0
	
	$Label.visible_characters = 0
	GameManager.add_log("", text)
	$Label.text = text
	text_length = text.length()
	while $Label.visible_characters < text_length:
		if GameManager.is_skipping:
			$Label.visible_characters = text_length
			break
		$Label.visible_characters += 1
		await get_tree().create_timer(0.01, false).timeout
	
	await get_tree().create_timer(0.08 if GameManager.is_skipping else 1.0, false).timeout
	$Label.text = ""
	$Label.visible_characters = 0
