extends Node

enum Ending {
	END_1, ## Pulang Mandiri (Node 11A -> end 1 | Target Relation: 0 - 4)
	END_2, ## Teman Baik (Node 11B-A -> 11B-B -> End 2 | Dominan Relation: 5 - 6)
	END_3, ## Romantis / Lorong (Node 11C-A -> 11C-BA/BB -> end 3 | Dominan Relation: 7 - 8)
}

const ENDING_SCENE_PATHS: Dictionary = {
	Ending.END_1: "res://scenes/end1.tscn",
	Ending.END_2: "res://scenes/end2.tscn",
	Ending.END_3: "res://scenes/end3.tscn",
}

signal skip_stopped

var username: String = "Budi"
var hobby_choice: int = 4
var is_skipping: bool = false


func stop_skip() -> void:
	if is_skipping:
		is_skipping = false
		skip_stopped.emit()

var relation: int = 0
var active: int = 0
var reflective: int = 0
var sensory: int = 0
var visual: int = 0
var verbal: int = 0
var intuitive: int = 0
var sequential: int = 0
var global: int = 0

var dialogue_log: Array[Dictionary] = []
var _bbcode_regex: RegEx = RegEx.create_from_string("\\[/?[a-zA-Z0-9_= #]+\\]")


func add_log(speaker: String, text: String) -> void:
	var clean_text: String = _strip_bbcode(text).strip_edges()
	if clean_text.is_empty():
		return
	dialogue_log.append({
		"speaker": _strip_bbcode(speaker).strip_edges(),
		"text": clean_text,
	})


func clear_log() -> void:
	dialogue_log.clear()


func _strip_bbcode(source: String) -> String:
	var replaced: String = source.replace("[br]", "\n").replace("[/br]", "")
	return _bbcode_regex.sub(replaced, "", true)


func add_relation(amount: int) -> void:
	relation += amount

func add_active(amount: int) -> void:
	active += amount

func add_reflective(amount: int) -> void:
	reflective += amount

func add_sensory(amount: int) -> void:
	sensory += amount

func add_visual(amount: int) -> void:
	visual += amount

func add_verbal(amount: int) -> void:
	verbal += amount

func add_intuitive(amount: int) -> void:
	intuitive += amount

func add_sequential(amount: int) -> void:
	sequential += amount

func add_global(amount: int) -> void:
	global += amount

func reset_points() -> void:
	relation = 0
	active = 0
	reflective = 0
	sensory = 0
	visual = 0
	verbal = 0
	intuitive = 0
	sequential = 0
	global = 0
	clear_log()

func can_unlock_6c() -> bool:
	return relation >= 1

func can_unlock_11b() -> bool:
	return relation > 4

func can_unlock_11c() -> bool:
	return relation > 5


func get_accumulated_points() -> Dictionary:
	return {
		"relation": relation,
		"active": active,
		"reflective": reflective,
		"sensory": sensory,
		"visual": visual,
		"verbal": verbal,
		"intuitive": intuitive,
		"sequential": sequential,
		"global": global,
	}

func get_total_score() -> int:
	return relation + active + reflective + sensory + visual + verbal + intuitive + sequential + global

## Menentukan kecenderungan karakteristik dominan pemain dari 4 pasangan dimensi Felder-Silverman:
## - Processing    : active vs reflective
## - Perception    : sensory vs intuitive
## - Input         : visual vs verbal
## - Understanding : sequential vs global
func get_dominant_traits() -> Dictionary:
	return {
		"processing": "active" if active > reflective else ("reflective" if reflective > active else "balanced"),
		"perception": "sensory" if sensory > intuitive else ("intuitive" if intuitive > sensory else "balanced"),
		"input": "visual" if visual > verbal else ("verbal" if verbal > visual else "balanced"),
		"understanding": "sequential" if sequential > global else ("global" if global > sequential else "balanced"),
	}

## Menentukan target ending berdasarkan akumulasi poin relation sesuai Sheet 1:
## - END_3 (Romantis / Lorong) : relation 7 - 8 poin
## - END_2 (Teman Baik)        : relation 5 - 6 poin
## - END_1 (Pulang Mandiri)    : relation 0 - 4 poin
func determine_ending() -> Ending:
	if relation >= 7:
		return Ending.END_3
	elif relation >= 5:
		return Ending.END_2
	return Ending.END_1

func get_target_ending_scene() -> String:
	return ENDING_SCENE_PATHS[determine_ending()]

func route_to_ending_scene() -> void:
	var target_ending: Ending = determine_ending()
	var target_path: String = ENDING_SCENE_PATHS[target_ending]

	print("[GameManager] Akumulasi Poin: ", get_accumulated_points())
	print("[GameManager] Karakteristik Dominan: ", get_dominant_traits())

	match target_ending:
		Ending.END_3:
			print("[GameManager] Mengarahkan ke End 3 (Romantis / Lorong) -> ", target_path)
			Transitioner.fade_to(load(target_path))
		Ending.END_2:
			print("[GameManager] Mengarahkan ke End 2 (Teman Baik) -> ", target_path)
			Transitioner.fade_to(load(target_path))
		Ending.END_1, _:
			print("[GameManager] Mengarahkan ke End 1 (Pulang Mandiri) -> ", target_path)
			Transitioner.fade_to(load(target_path))
