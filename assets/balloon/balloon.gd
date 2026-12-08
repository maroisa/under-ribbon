extends CanvasLayer
## A basic dialogue balloon for use with Dialogue Manager.

## The dialogue resource
@export var dialogue_resource: DialogueResource

## Start from a given cue when using balloon as a [Node] in a scene.
@export var start_from_cue: String = ""

## If running as a [Node] in a scene then auto start the dialogue.
@export var auto_start: bool = false

## If all other input is blocked as long as dialogue is shown.
@export var will_block_other_input: bool = true

## The action to use for advancing the dialogue
@export var next_action: StringName = &"ui_accept"

## The action to use to skip typing the dialogue
@export var skip_action: StringName = &"ui_cancel"

## A sound player for voice lines (if they exist).
@onready var audio_stream_player: AudioStreamPlayer = %AudioStreamPlayer

## Temporary game states
var temporary_game_states: Array = []

## See if we are waiting for the player
var is_waiting_for_input: bool = false

## See if we are running a long mutation and should hide the balloon
var will_hide_balloon: bool = false

## A dictionary to store any ephemeral variables
var locals: Dictionary = {}

var _locale: String = TranslationServer.get_locale()

## The current line
var dialogue_line: DialogueLine:
	set(value):
		if value:
			dialogue_line = value
			apply_dialogue_line()
		else:
			_stop_skip()
			# The dialogue has finished so close the balloon
			if owner == null:
				queue_free()
			else:
				hide()
	get:
		return dialogue_line

## A cooldown timer for delaying the balloon hide when encountering a mutation.
var mutation_cooldown: Timer = Timer.new()

## The base balloon anchor
@onready var balloon: Control = %Balloon

## The label showing the name of the currently speaking character
@onready var character_label: RichTextLabel = %CharacterLabel

## The label showing the currently spoken dialogue
@onready var dialogue_label: DialogueLabel = %DialogueLabel

## The menu of responses
@onready var responses_menu: DialogueResponsesMenu = %ResponsesMenu

## Indicator to show that player can progress dialogue.
@onready var progress: Polygon2D = %Progress

## Container and label for dialogue history log.
@onready var log_container: ColorRect = %LogContainer
@onready var log_label: Label = %LogLabel
@onready var skip_button: TextureButton = $Balloon/M2/HelperContainer/SkipButton
@onready var hide_button: TextureButton = $Balloon/M2/HideButton
@onready var dialogue_box: VBoxContainer = $Balloon/VB
@onready var helper_container: HBoxContainer = $Balloon/M2/HelperContainer

const SKIP_DELAY: float = 0.08

var log_scroll: ScrollContainer = null
var is_skipping: bool = false
var is_ui_hidden: bool = false
var _is_skip_advancing: bool = false


func _ready() -> void:
	balloon.hide()
	log_container.hide()
	_setup_log_ui()
	Engine.get_singleton("DialogueManager").mutated.connect(_on_mutated)

	# If the responses menu doesn't have a next action set, use this one
	if responses_menu.next_action.is_empty():
		responses_menu.next_action = next_action

	mutation_cooldown.timeout.connect(_on_mutation_cooldown_timeout)
	add_child(mutation_cooldown)
	
	skip_button.toggle_mode = true
	skip_button.toggled.connect(_on_skip_toggled)
	hide_button.toggle_mode = true
	hide_button.toggled.connect(_on_hide_toggled)
	GameManager.skip_stopped.connect(_stop_skip)
	$Balloon/M2/HelperContainer/LogButton.pressed.connect(_toggle_log)
	$Balloon/M2/HelperContainer/PauseButton.toggled.connect(func(toggle_mode: bool):
		get_tree().paused = toggle_mode)

	if auto_start:
		if not is_instance_valid(dialogue_resource):
			assert(false, DMConstants.get_error_message(DMConstants.ERR_MISSING_RESOURCE_FOR_AUTOSTART))
		start()



func _process(_delta: float) -> void:
	if is_instance_valid(dialogue_line):
		progress.visible = not dialogue_label.is_typing and dialogue_line.responses.size() == 0 and not dialogue_line.has_tag("voice")


func _unhandled_input(_event: InputEvent) -> void:
	# Only the balloon is allowed to handle input while it's showing
	if will_block_other_input:
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	## Detect a change of locale and update the current dialogue line to show the new language
	if what == NOTIFICATION_TRANSLATION_CHANGED and _locale != TranslationServer.get_locale() and is_instance_valid(dialogue_label):
		_locale = TranslationServer.get_locale()
		var visible_ratio: float = dialogue_label.visible_ratio
		await dialogue_line.refresh()
		if visible_ratio < 1:
			dialogue_label.skip_typing()


## Start some dialogue
func start(with_dialogue_resource: DialogueResource = null, cue: String = "", extra_game_states: Array = []) -> void:
	temporary_game_states = [self] + extra_game_states
	is_waiting_for_input = false
	if is_instance_valid(with_dialogue_resource):
		dialogue_resource = with_dialogue_resource
	if not cue.is_empty():
		start_from_cue = cue
	dialogue_line = await dialogue_resource.get_next_dialogue_line(start_from_cue, temporary_game_states)
	show()


## Apply any changes to the balloon given a new [DialogueLine].
func apply_dialogue_line() -> void:
	mutation_cooldown.stop()

	progress.hide()
	is_waiting_for_input = false
	balloon.focus_mode = Control.FOCUS_ALL
	balloon.grab_focus()

	character_label.visible = not dialogue_line.character.is_empty()
	character_label.text = tr(dialogue_line.character, "dialogue")

	dialogue_label.hide()
	dialogue_label.dialogue_line = dialogue_line

	responses_menu.hide()
	responses_menu.responses = dialogue_line.responses

	# Show our balloon
	balloon.show()
	will_hide_balloon = false

	dialogue_label.show()
	if not dialogue_line.text.is_empty():
		var speaker: String = tr(dialogue_line.character, "dialogue") if not dialogue_line.character.is_empty() else ""
		GameManager.add_log(speaker, dialogue_line.text)
		if log_container.visible:
			_refresh_log_text()
		if is_skipping:
			dialogue_label.skip_typing()
		else:
			dialogue_label.type_out()
			await dialogue_label.finished_typing

	# Wait for next line
	if dialogue_line.has_tag("voice"):
		if is_skipping:
			audio_stream_player.stop()
			await _advance_skip_after_delay()
		else:
			audio_stream_player.stream = load(dialogue_line.get_tag_value("voice"))
			audio_stream_player.play()
			await audio_stream_player.finished
			next(dialogue_line.next_id)
	elif dialogue_line.responses.size() > 0:
		_stop_skip()
		balloon.focus_mode = Control.FOCUS_NONE
		responses_menu.show()
		responses_menu.focus_first_item()
	elif dialogue_line.time != "":
		if is_skipping:
			await _advance_skip_after_delay()
		else:
			var time: float = dialogue_line.text.length() * 0.02 if dialogue_line.time == "auto" else dialogue_line.time.to_float()
			await get_tree().create_timer(time, false).timeout
			next(dialogue_line.next_id)
	else:
		is_waiting_for_input = true
		balloon.focus_mode = Control.FOCUS_ALL
		balloon.grab_focus()
		if is_skipping:
			await _advance_skip_after_delay()


## Go to the next line
func next(next_id: String) -> void:
	AudioManager.stop_voice()
	dialogue_line = await dialogue_resource.get_next_dialogue_line(next_id, temporary_game_states)


#region Signals


func _on_mutation_cooldown_timeout() -> void:
	if will_hide_balloon:
		will_hide_balloon = false
		balloon.hide()


func _on_mutated(mutation: Dictionary) -> void:
	if not mutation.is_inline:
		is_waiting_for_input = false
		will_hide_balloon = true
		mutation_cooldown.start(0.1)


func _exit_tree() -> void:
	GameManager.is_skipping = false
	AudioManager.stop_voice()


func _on_balloon_gui_input(event: InputEvent) -> void:
	if is_ui_hidden:
		var clicked: bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed()
		if clicked or event.is_action_pressed(next_action) or event.is_action_pressed(skip_action):
			get_viewport().set_input_as_handled()
			AudioManager.play_click()
			_set_ui_hidden(false)
		return

	if log_container.visible:
		get_viewport().set_input_as_handled()
		return

	if is_skipping:
		var clicked: bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed()
		if clicked or event.is_action_pressed(skip_action) or event.is_action_pressed(next_action):
			get_viewport().set_input_as_handled()
			AudioManager.play_click()
			_stop_skip()
			return

	# See if we need to skip typing of the dialogue
	if dialogue_label.is_typing:
		var mouse_was_clicked: bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed()
		var skip_button_was_pressed: bool = event.is_action_pressed(skip_action)
		if mouse_was_clicked or skip_button_was_pressed:
			get_viewport().set_input_as_handled()
			AudioManager.play_click()
			dialogue_label.skip_typing()
			return

	if not is_waiting_for_input: return
	if dialogue_line.responses.size() > 0: return

	# When there are no response options the balloon itself is the clickable thing
	get_viewport().set_input_as_handled()

	if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		AudioManager.play_click()
		next(dialogue_line.next_id)
	elif event.is_action_pressed(next_action) and get_viewport().gui_get_focus_owner() == balloon:
		AudioManager.play_click()
		next(dialogue_line.next_id)


func _on_responses_menu_response_selected(response: DialogueResponse) -> void:
	if log_container.visible or is_ui_hidden:
		return
	GameManager.add_log("> Pilihan (%s)" % GameManager.username, response.text)
	next(response.next_id)

func _setup_log_ui() -> void:
	log_container.process_mode = Node.PROCESS_MODE_ALWAYS
	log_container.mouse_filter = Control.MOUSE_FILTER_STOP
	log_container.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			AudioManager.play_click()
			$AnimationPlayer.play("log_hide")
			get_viewport().set_input_as_handled()
	)

	# Pastikan tombol HelperContainer tetap berada di layer atas agar LogButton bisa diklik untuk menutup log
	balloon.move_child($Balloon/M2, -1)

	log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	log_label.size_flags_vertical = Control.SIZE_SHRINK_BEGIN

	var label_parent: Node = log_label.get_parent()
	if label_parent is ScrollContainer:
		log_scroll = label_parent
	else:
		log_scroll = ScrollContainer.new()
		log_scroll.name = "LogScroll"
		log_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		log_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		log_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		label_parent.add_child(log_scroll)
		log_label.reparent(log_scroll)
		log_label.owner = self

func _on_hide_toggled(toggled_on: bool) -> void:
	_set_ui_hidden(toggled_on)


func _set_ui_hidden(hidden: bool) -> void:
	is_ui_hidden = hidden
	if is_instance_valid(hide_button) and hide_button.button_pressed != hidden:
		hide_button.set_pressed_no_signal(hidden)

	if hidden:
		_stop_skip()
		if log_container.visible:
			$AnimationPlayer.play("log_hide")

	dialogue_box.visible = not hidden
	helper_container.visible = not hidden


func _on_skip_toggled(toggled_on: bool) -> void:
	if not toggled_on:
		_stop_skip()
		return

	if log_container.visible:
		$AnimationPlayer.play("log_hide")

	if is_instance_valid(dialogue_line) and dialogue_line.responses.size() > 0:
		_stop_skip()
		return

	is_skipping = true
	GameManager.is_skipping = true

	if dialogue_label.is_typing:
		dialogue_label.skip_typing()
	elif is_waiting_for_input and is_instance_valid(dialogue_line):
		_advance_skip_after_delay()


func _stop_skip() -> void:
	is_skipping = false
	GameManager.is_skipping = false
	if is_instance_valid(skip_button) and skip_button.button_pressed:
		skip_button.set_pressed_no_signal(false)


func _advance_skip_after_delay() -> void:
	if _is_skip_advancing:
		return
	_is_skip_advancing = true
	var current_line: DialogueLine = dialogue_line
	await get_tree().create_timer(SKIP_DELAY, false).timeout
	_is_skip_advancing = false

	if not is_skipping or log_container.visible or not is_instance_valid(current_line) or dialogue_line != current_line:
		return
	if dialogue_line.responses.size() > 0:
		_stop_skip()
		return

	is_waiting_for_input = false
	next(dialogue_line.next_id)


func _toggle_log() -> void:
	if log_container.visible:
		$AnimationPlayer.play("log_hide")
		return

	_stop_skip()
	_refresh_log_text()
	$AnimationPlayer.play("log_show")
	await get_tree().process_frame
	if is_instance_valid(log_scroll):
		log_scroll.scroll_vertical = int(log_scroll.get_v_scroll_bar().max_value)

func _refresh_log_text() -> void:
	if GameManager.dialogue_log.is_empty():
		log_label.text = "Belum ada riwayat dialog."
		return

	var entries: PackedStringArray = []
	for item: Dictionary in GameManager.dialogue_log:
		var speaker: String = item["speaker"]
		var text: String = item["text"]
		if speaker.is_empty():
			entries.append(text)
		else:
			entries.append("%s: %s" % [speaker, text])

	log_label.text = "\n\n".join(entries)

func change_bg(bg: Texture2D):
	$Balloon.texture = bg

func change_actor(actor: Texture2D):
	$%Actor.texture = actor

#endregion
