# GameScene.gd
extends Node2D

# Referencias a nodos
@onready var back_button: Button = $UILayer/BackButton
@onready var ui_layer: CanvasLayer = $UILayer
@onready var player: CharacterBody2D = $Player
# Variables del juego
var current_player_name: String = ""
var is_moving: bool = false

func _ready():
	load_current_player()
	setup_ui()
	
	# Conectar señales
	back_button.pressed.connect(_on_back_button_pressed)

func _input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not is_moving:
			var target_position = get_global_mouse_position()
			player.move_to(target_position)

func load_current_player():
	if FileAccess.file_exists("user://current_player.save"):
		var file = FileAccess.open("user://current_player.save", FileAccess.READ)
		if file:
			var json_string = file.get_as_text()
			file.close()
			
			var json = JSON.new()
			var parse_result = json.parse(json_string)
			if parse_result == OK:
				var data = json.data
				if data.has("current_player"):
					current_player_name = data["current_player"]

func setup_ui():
	# Configurar UI
	back_button.text = "🏠 Menú"
	
	# Mostrar nombre del jugador si existe
	if not current_player_name.is_empty():
		var welcome_label = Label.new()
		welcome_label.text = "¡Hola " + current_player_name + "!"
		welcome_label.add_theme_font_size_override("font_size", 24)
		welcome_label.position = Vector2(20, 20)
		ui_layer.add_child(welcome_label)

func _on_back_button_pressed():
	# Volver al menú principal
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
