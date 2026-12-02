extends Node

const BGM_DAY: AudioStreamMP3 = preload("res://assets/bgm/day.mp3")
const BGM_EVENING_CHILL: AudioStreamMP3 = preload("res://assets/bgm/evening_chill.mp3")

var _bgm_player: AudioStreamPlayer


func _ready() -> void:
	# Tetap berjalan mulus meskipun SceneTree dipause saat efek fade Transitioner
	process_mode = Node.PROCESS_MODE_ALWAYS

	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.name = "BGMPlayer"
	_bgm_player.bus = &"Master"
	add_child(_bgm_player)


func play_bgm(stream: AudioStream, volume_db: float = 0.0) -> void:
	if stream == null:
		return

	if _bgm_player.stream == stream and _bgm_player.playing:
		return

	if stream is AudioStreamMP3:
		stream.loop = true

	_bgm_player.stream = stream
	_bgm_player.volume_db = volume_db
	_bgm_player.play()


func play_day_bgm() -> void:
	play_bgm(BGM_DAY)


func play_evening_bgm() -> void:
	play_bgm(BGM_EVENING_CHILL)


func stop_bgm() -> void:
	_bgm_player.stop()
