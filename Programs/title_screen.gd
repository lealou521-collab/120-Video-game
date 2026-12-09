#Documentation
#Asher du Plooy (ADP)
extends Node2D

#Creating variables for the 2D ui
@onready var title_menu: VBoxContainer = %TitleMenu
@onready var name_input_panel: PanelContainer = %NameInputPanel
@onready var name_input: LineEdit = %NameInput
@onready var new_game_button: Button = %NewGameButton
@onready var load_game_button: Button = %LoadGameButton
@onready var quit_button: Button = %QuitButton
@onready var continue_button: Button = %ContinueButton
@onready var back_button: Button = %BackButton

#Constant for how long the fade will last
const FADE_TIME: float = 0.25

#For the load game slot selection (built dynamically)
var load_slot_container: VBoxContainer
var is_in_load_menu: bool = false

func _ready():
	#Ensure NameInputPanel starts hidden
	name_input_panel.modulate.a = 0.0
	name_input_panel.hide()
	
	#Connect signals
	new_game_button.pressed.connect(_on_new_game_button_pressed)
	load_game_button.pressed.connect(_on_load_game_pressed)
	quit_button.pressed.connect(_on_quit_button_pressed)
	continue_button.pressed.connect(_on_continue_pressed)
	back_button.pressed.connect(_on_back_pressed)
	SceneManager.transition_out_completed.connect(_on_transition_out_completed, CONNECT_ONE_SHOT)

func _on_new_game_button_pressed():
	"""
	Resets all variables connected to player progresses 
	Fades out the title menu and fades in the name input panel
	"""
	GameState.reset()
	AffectionManager.reset()
	LocationManager.reset()
	_fade_out_node(title_menu, func():
		name_input_panel.show()
		_fade_in_node(name_input_panel)
		name_input.grab_focus()
	)

func _on_continue_pressed() -> void:
	"""
	Sets the player_name to the inputted name. If none is inputted then "Y/N" is selected
	Transitions to the map screen
	"""
	var chosen_name := name_input.text.strip_edges()
	if chosen_name.is_empty():
		chosen_name = "Y/N"
	GameState.player_name = chosen_name
	SceneManager.transition_out_completed.connect(
		func(): SceneManager.change_scene("res://scenes/UW_Map.tscn"),
		CONNECT_ONE_SHOT
	)
	SceneManager.transition_out()

func _on_load_game_pressed() -> void:
	"""
	Pulls up the load menu if any save files exist
	If none exist clicking the button will do nothing
	"""
	#Check if any saves exist at all
	var has_any_save := false
	for i in SaveManager.MAX_SLOTS:
		if SaveManager.has_save(i):
			has_any_save = true
			break
	if not has_any_save:
		return

	_fade_out_node(title_menu, func():
		_show_load_menu()
	)

func _show_load_menu() -> void:
	"""
	Fades in the load menu
	Builds the load menu dynamaiclly rather than calling 2D nodes
	Labels the slots empty unless containing data. 
	If containing data they are labelled with the time they were saved at
	"""
	is_in_load_menu = true
	#Build the load slot UI dynamically
	load_slot_container = VBoxContainer.new()
	load_slot_container.theme_type_variation = "VBoxContainer"
	load_slot_container.add_theme_constant_override("separation", 20)

	var label := Label.new()
	label.text = "Load Game"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	load_slot_container.add_child(label)

	for i in SaveManager.MAX_SLOTS:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(400, 0)
		var info = SaveManager.get_save_info(i)
		if info.is_empty():
			btn.text = "Empty"
			btn.disabled = true
		else:
			var timestamp: String = info.get("timestamp", "")
			btn.text = timestamp
			btn.pressed.connect(_on_load_slot_pressed.bind(i))
		load_slot_container.add_child(btn)

	var back_btn := Button.new()
	back_btn.text = "Back"
	back_btn.custom_minimum_size = Vector2(400, 0)
	back_btn.pressed.connect(_on_back_pressed)
	load_slot_container.add_child(back_btn)

	#Add to the same CenterContainer that holds TitleMenu
	title_menu.get_parent().add_child(load_slot_container)
	load_slot_container.modulate.a = 0.0
	_fade_in_node(load_slot_container)

func _on_load_slot_pressed(slot: int) -> void:
	"""
	Loads the game data from SaveManager
	Transitions to the main scene so that the player can resume where they left off
	"""
	if SaveManager.load_game(slot):
		SceneManager.transition_out()
		SceneManager.transition_out_completed.connect(
			func(): SceneManager.change_scene("res://scenes/main_scene.tscn"),
			CONNECT_ONE_SHOT
		)

func _close_load_menu() -> void:
	"""
	Fades out the load menu and shows the title menu if the close button is pressed
	"""
	is_in_load_menu = false
	if load_slot_container:
		_fade_out_node(load_slot_container, func():
			load_slot_container.queue_free()
			load_slot_container = null
			title_menu.modulate.a = 0.0
			title_menu.show()
			_fade_in_node(title_menu)
		)

func _on_transition_out_completed():
	"""
	Transitions to the map with SceneManager
	"""
	SceneManager.change_scene("res://Scenes/UW_Map.tscn")

func _on_quit_button_pressed():
	"""
	The game closes
	"""
	get_tree().quit()

func _on_back_pressed() -> void:
	"""
	If the player is in the load menu that is closed and they are directed back to the title menu
	Otherwise it is assumed they are in the name input panel 
	They are also directed back to the title menu after hiding the panel.
	"""
	if is_in_load_menu:
		_close_load_menu()
	else:
		_fade_out_node(name_input_panel, func():
			name_input_panel.hide()
			title_menu.modulate.a = 0.0
			title_menu.show()
			_fade_in_node(title_menu)
		)

func _fade_out_node(node: Control, callback: Callable = Callable()) -> void:
	"""
	Creates a animation to fade out panels
	"""
	var tween := create_tween()
	tween.tween_property(node, "modulate:a", 0.0, FADE_TIME)
	if callback.is_valid():
		tween.tween_callback(callback)

func _fade_in_node(node: Control, callback: Callable = Callable()) -> void:
	"""
	Creates a animation to fade in panels
	"""
	node.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(node, "modulate:a", 1.0, FADE_TIME)
	if callback.is_valid():
		tween.tween_callback(callback)
