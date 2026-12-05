extends Node

const BGM_DAY: AudioStreamMP3 = preload("res://assets/bgm/day.mp3")
const BGM_CLASS: AudioStreamMP3 = preload("res://assets/bgm/class.mp3")
const BGM_EVENING_CHILL: AudioStreamMP3 = preload("res://assets/bgm/evening_chill.mp3")
const BGM_CANTEEN: AudioStreamMP3 = preload("res://assets/bgm/canteen.mp3")
const BGM_ENDING: AudioStreamMP3 = preload("res://assets/bgm/ending.mp3")

const CLICK: AudioStreamWAV = preload("res://assets/bgm/click.wav")

const VOICE_EEHH: AudioStreamWAV = preload("res://assets/voices/eehh.wav")
const VOICE_EH: AudioStreamWAV = preload("res://assets/voices/eh.wav")
const VOICE_EHEHEH: AudioStreamWAV = preload("res://assets/voices/eheheh.wav")
const VOICE_HAI: AudioStreamWAV = preload("res://assets/voices/haaaaaiii.wav")
const VOICE_HALLO: AudioStreamWAV = preload("res://assets/voices/hallo.wav")
const VOICE_HHMPH: AudioStreamWAV = preload("res://assets/voices/hhmph.wav")
const VOICE_HMM: AudioStreamWAV = preload("res://assets/voices/hmm.wav")
const VOICE_OKEE: AudioStreamWAV = preload("res://assets/voices/okee.wav")
const VOICE_UUUHHH: AudioStreamWAV = preload("res://assets/voices/uuuhhh.wav")
const VOICE_WAAAHH: AudioStreamWAV = preload("res://assets/voices/waaahh.wav")

var _bgm_player: AudioStreamPlayer
var _sfx_player: AudioStreamPlayer
var _voice_player: AudioStreamPlayer


func _ready() -> void:
	# Tetap berjalan mulus meskipun SceneTree dipause saat efek fade Transitioner
	process_mode = Node.PROCESS_MODE_ALWAYS

	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.name = "BGMPlayer"
	_bgm_player.bus = &"Master"
	add_child(_bgm_player)

	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.name = "SFXPlayer"
	_sfx_player.bus = &"Master"
	_sfx_player.max_polyphony = 4
	add_child(_sfx_player)

	_voice_player = AudioStreamPlayer.new()
	_voice_player.name = "VoicePlayer"
	_voice_player.bus = &"Master"
	add_child(_voice_player)

	get_tree().node_added.connect(_on_node_added)
	_connect_existing_buttons(get_tree().root)


func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		_connect_button(node)


func _connect_existing_buttons(node: Node) -> void:
	if node is BaseButton:
		_connect_button(node)
	for child: Node in node.get_children():
		_connect_existing_buttons(child)


func _connect_button(button: BaseButton) -> void:
	if not button.pressed.is_connected(play_click):
		button.pressed.connect(play_click)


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

func stop_bgm() -> void:
	_bgm_player.stop()


func play_sfx(stream: AudioStream, volume_db: float = 0.0) -> void:
	if stream == null:
		return

	_sfx_player.stream = stream
	_sfx_player.volume_db = volume_db
	_sfx_player.play()


func play_click(volume_db: float = 0.0) -> void:
	play_sfx(CLICK, volume_db)


func play_voice(stream: AudioStream, volume_db: float = 0.0) -> void:
	if stream == null or GameManager.is_skipping:
		return

	_voice_player.stop()
	_voice_player.stream = stream
	_voice_player.volume_db = volume_db
	_voice_player.play()


func stop_voice() -> void:
	_voice_player.stop()
