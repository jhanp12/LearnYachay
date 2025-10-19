
# Area2D Script
extends Area2D

@export var scene_path: String = "res://scenes/fracciones_pintando.tscn"
var player_in_area = false
var player_reference = null

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _process(_delta):
	# Detectar la tecla E cuando el jugador está en el área
	if player_in_area and Input.is_action_just_pressed("interact"):
		change_scene()

func change_scene():
	# Función que cambia la escena
	get_tree().change_scene_to_file(scene_path)

func _on_body_entered(body):
	if body.name == "Player":
		player_in_area = true
		player_reference = body
		body.show_button_e()
		# Conectar la señal del botón del jugador a esta función
		if body.button and not body.button.pressed.is_connected(change_scene):
			body.button.pressed.connect(change_scene)

func _on_body_exited(body):
	if body.name == "Player":
		player_in_area = false
		body.hide_button_e()
		# Desconectar la señal del botón cuando el jugador sale del área
		if body.button and body.button.pressed.is_connected(change_scene):
			body.button.pressed.disconnect(change_scene)
		player_reference = null
