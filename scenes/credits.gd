extends TextureRect

const credits: Dictionary = {
	"Dosen Pengampu": "Pak Febri",
	"Project Manager": "Alfarani \"Ara\" Maera",
	"Story Writer": "Alex \"Zuki\" Mulyawan (K3524)",
	"Creative Director": "Wava \"Mok\" Al-Qudsy (K3524)",
	"Game Developer": "Ahmad Roisul (K3524004)"
}

var current_credit = 0

func _ready() -> void:
	$AnimationPlayer.animation_finished.connect(func(anim_name: StringName):
		next())

func next():
	if current_credit < credits.size():
		current_credit += 1
	else: Transitioner.fade_to(load("res://scenes/main_menu.tscn"))
	
	$ColorRect/C/VB/TitleLabel.text = credits.keys()[current_credit - 1]
	$ColorRect/C/VB/NameLabel.text = credits.values()[current_credit - 1]
	$AnimationPlayer.play("show")
