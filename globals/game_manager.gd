extends Node

enum Ending {
	END_1, ## Pulang Mandiri (Node 11A -> end 1 | Target Relation: 0 - 4)
	END_2, ## Teman Baik (Node 11B-A -> 11B-B -> End 2 | Dominan Relation: 5 - 6)
	END_3, ## Romantis / Lorong (Node 11C-A -> 11C-BA/BB -> end 3 | Dominan Relation: 7 - 8)
}

## Placeholder path scene ending (silakan sesuaikan ketika scene sudah dibuat)
const ENDING_SCENE_PATHS: Dictionary = {
	Ending.END_1: "res://scenes/end_1.tscn",
	Ending.END_2: "res://scenes/end_2.tscn",
	Ending.END_3: "res://scenes/end_3.tscn",
}

var username: String = "Budi"

var hobby_choice: int = 4

# Variabel akumulasi poin sesuai 7 variabel pada Storyboard
var relation: int = 0
var active: int = 0
var reflective: int = 0
var sensory: int = 0
var visual: int = 0
var verbal: int = 0
var intuitive: int = 0


#region Penambahan & Reset Poin (dipanggil dari berkas .dialogue)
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

func reset_points() -> void:
	relation = 0
	active = 0
	reflective = 0
	sensory = 0
	visual = 0
	verbal = 0
	intuitive = 0
#endregion


#region Syarat Percabangan Cerita (opsional untuk kondisi [if ...] di .dialogue)
## Syarat membuka opsi 6C-A (Ajak Alya ke kantin): relation >= 1
func can_unlock_6c() -> bool:
	return relation >= 1

## Syarat membuka opsi 11B-A (Tetap di kelas): relation > 4
func can_unlock_11b() -> bool:
	return relation > 4

## Syarat membuka opsi 11C-A (Jalan-jalan di lorong): relation > 5
func can_unlock_11c() -> bool:
	return relation > 5
#endregion


#region Akumulasi Poin & Penentuan Target Ending
## Mengembalikan rekap seluruh akumulasi poin saat ini.
func get_accumulated_points() -> Dictionary:
	return {
		"relation": relation,
		"active": active,
		"reflective": reflective,
		"sensory": sensory,
		"visual": visual,
		"verbal": verbal,
		"intuitive": intuitive,
	}

## Menghitung total keseluruhan poin yang terkumpul dari ketujuh variabel.
func get_total_score() -> int:
	return relation + active + reflective + sensory + visual + verbal + intuitive

## Menentukan kecenderungan karakteristik dominan pemain dari 3 pasangan dimensi:
## - Processing : active vs reflective
## - Perception : sensory vs intuitive
## - Input      : visual vs verbal
func get_dominant_traits() -> Dictionary:
	return {
		"processing": "active" if active > reflective else ("reflective" if reflective > active else "balanced"),
		"perception": "sensory" if sensory > intuitive else ("intuitive" if intuitive > sensory else "balanced"),
		"input": "visual" if visual > verbal else ("verbal" if verbal > visual else "balanced"),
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

## Mengembalikan placeholder path scene sesuai target ending hasil akumulasi poin.
func get_target_ending_scene() -> String:
	return ENDING_SCENE_PATHS[determine_ending()]
#endregion


#region Pengarahan Scene (Placeholder)
## Panggil fungsi ini di akhir permainan (misal pada fungsi end() di scene9.gd)
## untuk mengarahkan pemain ke scene ending sesuai akumulasi poin.
func route_to_ending_scene() -> void:
	var target_ending: Ending = determine_ending()
	var target_path: String = ENDING_SCENE_PATHS[target_ending]

	print("[GameManager] Akumulasi Poin: ", get_accumulated_points())
	print("[GameManager] Karakteristik Dominan: ", get_dominant_traits())

	match target_ending:
		Ending.END_3:
			# PLACEHOLDER: Pindah ke scene End 3 (Romantis / Lorong) — Relation: 7-8
			print("[GameManager] Mengarahkan ke End 3 (Romantis / Lorong) -> ", target_path)
			# Contoh saat scene sudah tersedia:
			# Transitioner.fade_to(load(target_path))

		Ending.END_2:
			# PLACEHOLDER: Pindah ke scene End 2 (Teman Baik) — Relation: 5-6
			print("[GameManager] Mengarahkan ke End 2 (Teman Baik) -> ", target_path)
			# Contoh saat scene sudah tersedia:
			# Transitioner.fade_to(load(target_path))

		Ending.END_1, _:
			# PLACEHOLDER: Pindah ke scene End 1 (Pulang Mandiri) — Relation: 0-4
			print("[GameManager] Mengarahkan ke End 1 (Pulang Mandiri) -> ", target_path)
			# Contoh saat scene sudah tersedia:
			# Transitioner.fade_to(load(target_path))
#endregion
