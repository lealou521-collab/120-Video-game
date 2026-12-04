extends Control

signal text_animation_done
signal choice_selected 
signal save_requested(slot: int)
signal load_requested(slot: int)

#Preload the player choice scene
const ChoiceButtonScene = preload("res://Scenes/button.tscn")

@onready var save_button: Button = %Save
@onready var load_button: Button = %Load
@onready var save_menu_panel: PanelContainer = %SaveMenuPanel
@onready var save_slots_container: HBoxContainer = %SaveSlotsContainer
@onready var back_button: Button = %Back


var menu_mode: String = ""

@onready var dialogue_line = %DialogueLine
@onready var speaker_name = %SpeakerName
@onready var choice_list = %ChoiceList
@onready var text_blip_sound = %TextBlipSound
@onready var text_blip_timer = %TextBlipTimer
@onready var sentence_pause_timer = %SentencePauseTimer
@onready var hearts = %Hearts

const ANIMATION_SPEED : int = 30
const NO_SOUND_CHARS : Array = [".", "!", "?"]
var animate_text : bool = false
var current_visible_characters : int = 0
var current_character_details : Dictionary



# Player name displayed for the protagonist speaker
var player_name : String = "Y/N"

func _ready():
	#Hide save slot panel
	save_menu_panel.hide()
	#Hide choice list until choice moment
	choice_list.hide()
	dialogue_line.text = ""
	speaker_name.text = ""
	#text_blip_timer.timeout.connect(_on_text_blip_timeout)
	sentence_pause_timer.timeout.connect(_on_sentence_pause_timeout)
	save_button.pressed.connect(_on_save_button_pressed)
	load_button.pressed.connect(_on_load_button_pressed)
	back_button.pressed.connect(_on_back_button_pressed)

func _process(delta):
	if animate_text and sentence_pause_timer.is_stopped():
		if dialogue_line.visible_ratio < 1:
			dialogue_line.visible_ratio += (1.0/dialogue_line.text.length()) * (ANIMATION_SPEED * delta)
			if dialogue_line.visible_characters > current_visible_characters:
				current_visible_characters = dialogue_line.visible_characters
				var current_char = dialogue_line.text[current_visible_characters - 1]
				if current_visible_characters < dialogue_line.text.length():
					var next_char = dialogue_line.text[current_visible_characters]
					if NO_SOUND_CHARS.has(current_char) and next_char == " ":
						text_blip_timer.stop()
						sentence_pause_timer.start()
		else:
			animate_text = false
			text_blip_timer.stop()
			text_animation_done.emit()

func change_line(character_name: Character.Name, line : String):
	speaker_name.text = Character.CHARACTER_DETAILS[character_name]["name"]
	current_visible_characters = 0
	dialogue_line.text = line
	dialogue_line.visible_characters = 0
	# Start text animation
	animate_text = true
	text_blip_timer.start()

func skip_text_animation():
	dialogue_line.visible_ratio = 1

func display_choices(choices : Array):
	#Clear exisiting choices
	for child in choice_list.get_children():
		child.queue_free()
	
	#Create a new button for each choice
	for choice in choices:
		var choice_button = ChoiceButtonScene.instantiate()
		choice_button.text = choice["text"]
		#Add button to choice container
		choice_list.add_child(choice_button)
		#Attach signal to button
		choice_button.pressed.connect(_on_choice_button_pressed.bind(choice))
	
	#Show the choice list
	choice_list.show()

func reset():
	animate_text = false
	text_blip_timer.stop()
	dialogue_line.text = ""
	speaker_name.text = ""
	choice_list.hide()

func _on_text_blip_timeout():
	text_blip_sound.play_sound(current_character_details)

func _on_save_button_pressed():
	menu_mode = "save"
	_open_save_menu()


func _on_load_button_pressed():
	menu_mode = "load"
	_open_save_menu()


func _open_save_menu():
	save_menu_panel.show()
	for child in save_slots_container.get_children():
		child.queue_free()
	for i in range(SaveManager.MAX_SLOTS):
		var btn := Button.new()
		var info = SaveManager.get_save_info(i)
		if info.is_empty():
			btn.text = "Slot %d - Empty" % (i + 1)
		else:
			btn.text = "Slot %d - %s" % [
				i + 1,
				info.get("timestamp", "Saved Game")]
		if menu_mode == "load":
			if info.is_empty():
				btn.disabled = true
		btn.pressed.connect(_on_slot_selected.bind(i))
		save_slots_container.add_child(btn)


func _on_slot_selected(slot: int):
	if menu_mode == "save":
		save_requested.emit(slot)
	elif menu_mode == "load":
		if SaveManager.has_save(slot):
			load_requested.emit(slot)
	save_menu_panel.hide()


func _on_back_button_pressed():
	save_menu_panel.hide()

func _on_sentence_pause_timeout():
	text_blip_timer.start()

func _on_choice_button_pressed(choice : Dictionary):
	choice_selected.emit(choice)
	choice_list.hide()
