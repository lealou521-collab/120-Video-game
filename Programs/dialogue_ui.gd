extends Control

signal choice_selected
#Preload the player choice scene
const ChoiceButtonScene = preload("res://Programs/button.tscn")

@onready var dialogue_line = %DialogueLine
@onready var speaker_name = %SpeakerName
@onready var choice_list = %ChoiceList

var current_visible_characters : int = 0

func _ready():
	#Hide choice list until choice moment
	choice_list.hide()
	dialogue_line.text = ""
	speaker_name. text = ""

func change_line(character_name: Character.Name, line : String):
	speaker_name.text = Character.CHARACTER_DETAILS[character_name]["name"]
	current_visible_characters = 0
	dialogue_line.text = line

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
		choice_button.pressed.connect(_on_choice_button_pressed.bind(choice["goto"]))
	
	#Show the choice list
	choice_list.show()

func _on_choice_button_pressed(anchor:String):
	choice_selected.emit(anchor)
	choice_list.hide()
