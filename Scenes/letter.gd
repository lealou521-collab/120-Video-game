extends Node2D
@onready var accept_button: Button = %Accept
@onready var reject_button: Button = %Reject
@onready var welcome: RichTextLabel = %Welcome_to_Waterloo

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	welcome.hide()
	accept_button.pressed.connect(_on_accept_button_pressed)
	reject_button.pressed.connect(_on_reject_button_pressed)

func _on_accept_button_pressed():
	#reveal welcome to UW text box
	welcome.reveal()
	#time pause
	#Transition out before quitting
	SceneManager.transition_out("fade")
	get_tree().quit()
	
func _on_reject_button_pressed():
	#Return to UW map
	SceneManager.transition_out("fade")
	SceneManager.change_scene("res://Scenes/UW_Map.tscn")
