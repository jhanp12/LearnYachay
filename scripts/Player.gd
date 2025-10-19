# Player.gd
extends CharacterBody2D

# Referencias a nodos
@onready var animated_sprite = $AnimatedSprite2D
@onready var collision_shape = $CollisionShape2D
@onready var button_e: AnimatedSprite2D = $"Button E"
@onready var button: Button = $"Button E/Button"

# Variables de movimiento
var speed: float = 200.0
var target_position: Vector2
var is_moving: bool = false

# Direcciones para animaciones
enum Direction {
	UP,
	DOWN,
	LEFT,
	RIGHT
}

# Variable para recordar la última dirección
var last_direction: Direction = Direction.DOWN

func _ready():
	# Configurar posición inicial
	target_position = global_position
	
	# Configurar animación idle por defecto
	play_idle_animation(Direction.DOWN)
	
	# Conectar la señal del botón
	button.pressed.connect(_on_button_pressed)

func _physics_process(delta):
	if is_moving:
		move_towards_target(delta)

func _input(event):
	# Manejar la entrada del teclado
	if event.is_action_pressed("interact"):  # Usar la misma acción que el Area2D
		handle_interaction()

func _on_button_pressed():
	# Esta función se ejecuta cuando se presiona el botón
	handle_interaction()

func handle_interaction():
	# Esta función ahora está vacía porque la lógica específica 
	# (como cambiar escenas) la manejan los Area2D individualmente
	print("Botón de interacción presionado")
	# Aquí puedes agregar lógica general de interacción si es necesaria

func move_to(new_position: Vector2):
	target_position = new_position
	is_moving = true
	
	# Determinar dirección y reproducir animación correspondiente
	var direction = get_movement_direction()
	last_direction = direction  # Recordar la dirección
	play_movement_animation(direction)

func move_towards_target(_delta):
	var distance_to_target = global_position.distance_to(target_position)
	
	if distance_to_target < 5.0:
		# Llegamos al destino
		global_position = target_position
		is_moving = false
		play_idle_animation(last_direction)  # Usar idle en la última dirección
	else:
		# Continuar moviéndose hacia el objetivo
		var direction_vector = (target_position - global_position).normalized()
		velocity = direction_vector * speed
		move_and_slide()

func get_movement_direction() -> Direction:
	var direction_vector = (target_position - global_position).normalized()
	
	# Determinar la dirección principal basada en el vector
	if abs(direction_vector.x) > abs(direction_vector.y):
		# Movimiento horizontal es mayor
		if direction_vector.x > 0:
			return Direction.RIGHT
		else:
			return Direction.LEFT
	else:
		# Movimiento vertical es mayor
		if direction_vector.y > 0:
			return Direction.DOWN
		else:
			return Direction.UP

func play_movement_animation(direction: Direction):
	if not animated_sprite.sprite_frames:
		return
	
	match direction:
		Direction.UP:
			if animated_sprite.sprite_frames.has_animation("caminar_arriba"):
				animated_sprite.play("caminar_arriba")
		Direction.DOWN:
			if animated_sprite.sprite_frames.has_animation("caminar_abajo"):
				animated_sprite.play("caminar_abajo")
		Direction.LEFT:
			if animated_sprite.sprite_frames.has_animation("caminar_izquierda"):
				animated_sprite.play("caminar_izquierda")
		Direction.RIGHT:
			if animated_sprite.sprite_frames.has_animation("caminar_derecha"):
				animated_sprite.play("caminar_derecha")

func play_idle_animation(direction: Direction):
	if not animated_sprite.sprite_frames:
		return
	
	match direction:
		Direction.UP:
			if animated_sprite.sprite_frames.has_animation("idle_arriba"):
				animated_sprite.play("idle_arriba")
		Direction.DOWN:
			if animated_sprite.sprite_frames.has_animation("idle_abajo"):
				animated_sprite.play("idle_abajo")
		Direction.LEFT:
			if animated_sprite.sprite_frames.has_animation("idle_izquierda"):
				animated_sprite.play("idle_izquierda")
		Direction.RIGHT:
			if animated_sprite.sprite_frames.has_animation("idle_derecha"):
				animated_sprite.play("idle_derecha")

# Función para obtener la posición actual (útil para la cámara)
func get_player_position() -> Vector2:
	return global_position
	
func show_button_e():
	button_e.visible = true
	button_e.play("default")  # Inicia la animación

func hide_button_e():
	button_e.visible = false
	button_e.stop()
