extends Node

var username: String = "Budi"

var hobby_choice: int = 4

var relation: int = 0
var active: int = 0
var reflective: int = 0
var sensory: int = 0
var visual: int = 0
var verbal: int = 0
var intuitive: int = 0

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
