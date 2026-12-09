#Documentation
#Asher du Plooy (ADP)
extends Node2D

#Signals to communicate when the transitions are finished
signal transition_out_completed
signal transition_in_completed

#Black ColorRect for transition animations
var transition_layer: CanvasLayer
var transition_rect: ColorRect
var transition_time: float = 0.5
var next_dialogue_file: String = ""
var changing_scene := false

func _ready() -> void:
	#Creates a new canvas layer
	transition_layer = CanvasLayer.new()
	#Sets it to the top most layer to cover the other nodes in the main_scene
	transition_layer.layer = 100 
	#Creates a new ColorRect and sets it to black
	transition_rect = ColorRect.new()
	transition_rect.color = Color.BLACK
	#Make ColorRect fill the entire screen
	transition_rect.anchor_right = 1.0
	transition_rect.anchor_bottom = 1.0
	#Hide and add transition later on
	transition_rect.visible = false
	transition_layer.add_child(transition_rect)
	get_tree().root.add_child.call_deferred(transition_layer)

func transition_out(effect: String = "fade"):
	"""
	Calls the corresponding transition depending on string entered
	If nothing is entered the transition defaults to fade.
	"""
	match effect:
		"fade":
			_fade_out()
		_:
			_fade_out()

func transition_in(effect : String = "fade"):
	"""
	Calls the corresponding transition depending on string entered
	If nothing is entered the transition defaults to fade.
	"""
	match effect:
		"fade":
			_fade_in()
		_:
			_fade_in()

func _fade_out():
	"""
	Makes the black ColorRect less and less visible to emulate a fade out transition
	"""
	transition_rect.position = Vector2.ZERO
	transition_rect.modulate.a = 0
	transition_rect.visible = true
	
	var tween = create_tween()
	tween.tween_property(transition_rect,"modulate:a", 1.0, transition_time)
	tween.tween_callback(func():
		transition_out_completed.emit())

func _fade_in():
	"""
	Makes the black ColorRect more and more visible to emulate a fade in transition
	"""
	transition_rect.position = Vector2.ZERO
	transition_rect.modulate.a = 1
	transition_rect.visible = true
	
	var tween = create_tween()
	tween.tween_property(transition_rect,"modulate:a", 0.0, transition_time)
	tween.tween_callback(func():
		transition_rect.visible = false
		transition_in_completed.emit()
	)

func change_scene(path :String):
	"""
	Change the scene to the designated path
	"""
	get_tree().change_scene_to_file(path)
