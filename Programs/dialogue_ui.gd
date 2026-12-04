extends Control

signal text_animation_done
signal choice_selected 
#Preload the player choice scene
const ChoiceButtonScene = preload("res://Scenes/button.tscn")

@onready var dialogue_line = %DialogueLine
@onready var speaker_name = %SpeakerName
@onready var choice_list = %ChoiceList
@onready var text_blip_sound = %TextBlipSound
@onready var text_blip_timer = %TextBlipTimer
@onready var sentence_pause_timer = %SentencePauseTimer

const ANIMATION_SPEED : int = 30
const NO_SOUND_CHARS : Array = [".", "!", "?"]
var animate_text : bool = false
var current_visible_characters : int = 0
var current_character_details : Dictionary

# Player name displayed for the protagonist speaker
var player_name : String = "Y/N"

func _ready():
	#Hide choice list until choice moment
	choice_list.hide()
	dialogue_line.text = ""
	speaker_name.text = ""
	#text_blip_timer.timeout.connect(_on_text_blip_timeout)
	sentence_pause_timer.timeout.connect(_on_sentence_pause_timeout)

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

#func _on_text_blip_timeout():
	#text_blip_sound.play_sound(current_character_details)

func _on_sentence_pause_timeout():
	text_blip_timer.start()

func _on_choice_button_pressed(choice : Dictionary):
	choice_selected.emit(choice)
	choice_list.hide()
