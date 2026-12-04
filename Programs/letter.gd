extends Node2D
signal acceptance_letter_texture

@onready var accept_button: Button = %Accept
@onready var reject_button: Button = %Reject
@onready var quit_button: Button = %QuitButton
@onready var welcome: RichTextLabel = %Welcome_to_Waterloo
@onready var acceptance_letter: TextureRect = %AcceptanceLetter


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	quit_button.visible = false
	welcome.visible = false
	accept_button.pressed.connect(_on_accept_button_pressed)
	reject_button.pressed.connect(_on_reject_button_pressed)
	quit_button.pressed.connect(_on_quit_button_pressed)

func _on_accept_button_pressed():
	reject_button.disabled = true
	accept_button.disabled = true
	#reveal welcome to UW text box
	welcome.visible = true
	#Reveal quit button
	quit_button.visible = true

func _on_reject_button_pressed():
	#Return to UW map
	SceneManager.transition_out("fade")
	SceneManager.change_scene("res://Scenes/UW_Map.tscn")

func _on_quit_button_pressed():
	#Transition out before quitting
	SceneManager.transition_out("fade")
	get_tree().quit()
