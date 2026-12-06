extends TextureRect

const credits: Dictionary = {
	"Dosen Pengampu": "Febri Liantoni, S.ST., M.Kom",
	"Art Director": "Alfarani Mayra Budiyona Putri (K3524042)",
	"Narrative Designer": "Cristian Alex Mulyawan (K3524024)",
	"Artist & Game Designer": "Wava Al Qudsi (K3524084)",
	"Programmer": "Ahmad Roisul Ahsan (K3524004)"
}

var current_credit = 0

func _ready() -> void:
	$M/Button.pressed.connect(func():
		Transitioner.fade_to(load("res://scenes/main_menu.tscn")))
	
	$AnimationPlayer.animation_finished.connect(func(anim_name: StringName):
		next())

func next():
	if current_credit < credits.size():
		current_credit += 1
	else: Transitioner.fade_to(load("res://scenes/main_menu.tscn"))
	
	$ColorRect/C/VB/TitleLabel.text = credits.keys()[current_credit - 1]
	$ColorRect/C/VB/NameLabel.text = credits.values()[current_credit - 1]
	$AnimationPlayer.play("show")
