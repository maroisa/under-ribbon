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

const BUS_MASTER: StringName = &"Master"
const BUS_MUSIC: StringName = &"Music"
const BUS_VOICE: StringName = &"Voice"

var master_volume: float = 100.0
var music_volume: float = 100.0
var voice_volume: float = 100.0

var _bgm_player: AudioStreamPlayer
var _sfx_player: AudioStreamPlayer
var _voice_player: AudioStreamPlayer
var _current_bgm_key: String = ""
var _bgm_hash_cache: Dictionary = {}


func _ready() -> void:
	# Tetap berjalan mulus meskipun SceneTree dipause saat efek fade Transitioner
	process_mode = Node.PROCESS_MODE_ALWAYS

	_setup_audio_buses()

	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.name = "BGMPlayer"
	_bgm_player.bus = BUS_MUSIC
	add_child(_bgm_player)

	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.name = "SFXPlayer"
	_sfx_player.bus = BUS_MUSIC
	_sfx_player.max_polyphony = 4
	add_child(_sfx_player)

	_voice_player = AudioStreamPlayer.new()
	_voice_player.name = "VoicePlayer"
	_voice_player.bus = BUS_VOICE
	add_child(_voice_player)

	_apply_bus_volume(BUS_MASTER, master_volume)
	_apply_bus_volume(BUS_MUSIC, music_volume)
	_apply_bus_volume(BUS_VOICE, voice_volume)

	get_tree().node_added.connect(_on_node_added)
	_connect_existing_buttons(get_tree().root)


func _setup_audio_buses() -> void:
	_ensure_bus(BUS_MUSIC, BUS_MASTER)
	_ensure_bus(BUS_VOICE, BUS_MASTER)


func _ensure_bus(bus_name: StringName, send_to: StringName) -> void:
	if AudioServer.get_bus_index(bus_name) != -1:
		return

	AudioServer.add_bus()
	var bus_idx: int = AudioServer.bus_count - 1
	AudioServer.set_bus_name(bus_idx, String(bus_name))
	AudioServer.set_bus_send(bus_idx, send_to)


func _apply_bus_volume(bus_name: StringName, volume_percent: float) -> void:
	var bus_idx: int = AudioServer.get_bus_index(bus_name)
	if bus_idx == -1:
		return

	var clamped: float = clampf(volume_percent, 0.0, 100.0)
	if clamped <= 0.0:
		AudioServer.set_bus_mute(bus_idx, true)
		AudioServer.set_bus_volume_db(bus_idx, -80.0)
	else:
		AudioServer.set_bus_mute(bus_idx, false)
		AudioServer.set_bus_volume_db(bus_idx, linear_to_db(clamped / 100.0))


func set_master_volume(volume_percent: float) -> void:
	master_volume = clampf(volume_percent, 0.0, 100.0)
	_apply_bus_volume(BUS_MASTER, master_volume)


func set_music_volume(volume_percent: float) -> void:
	music_volume = clampf(volume_percent, 0.0, 100.0)
	_apply_bus_volume(BUS_MUSIC, music_volume)


func set_voice_volume(volume_percent: float) -> void:
	voice_volume = clampf(volume_percent, 0.0, 100.0)
	_apply_bus_volume(BUS_VOICE, voice_volume)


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


func _get_bgm_key(stream: AudioStream) -> String:
	if stream == null:
		return ""

	var path: String = stream.resource_path
	if not path.is_empty() and _bgm_hash_cache.has(path):
		return _bgm_hash_cache[path]

	var key: String = path if not path.is_empty() else str(stream.get_instance_id())
	if stream is AudioStreamMP3 and not stream.data.is_empty():
		var ctx := HashingContext.new()
		ctx.start(HashingContext.HASH_MD5)
		ctx.update(stream.data)
		key = ctx.finish().hex_encode()

	if not path.is_empty():
		_bgm_hash_cache[path] = key
	return key


func play_bgm(stream: AudioStream, volume_db: float = 0.0) -> void:
	if stream == null:
		return

	var next_key: String = _get_bgm_key(stream)
	var is_same_stream: bool = (
		_bgm_player.stream == stream
		or (not _current_bgm_key.is_empty() and _current_bgm_key == next_key)
	)
	if is_same_stream and _bgm_player.playing:
		_bgm_player.volume_db = volume_db
		return

	if stream is AudioStreamMP3:
		stream.loop = true

	_current_bgm_key = next_key
	_bgm_player.stream = stream
	_bgm_player.volume_db = volume_db
	_bgm_player.play()

func stop_bgm() -> void:
	_current_bgm_key = ""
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
