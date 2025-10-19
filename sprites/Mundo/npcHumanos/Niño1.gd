extends CharacterBody2D

@onready var navigation_agent: NavigationAgent2D = $NavigationAgent2D
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

const SPEED = 150.0
var movement_direction: Vector2 = Vector2.ZERO
var last_direction: Vector2 = Vector2.DOWN
var target_position: Vector2
var timer: Timer

func _ready():
	# Crear e inicializar el temporizador
	timer = Timer.new()
	add_child(timer)
	timer.wait_time = 3.0  # Cambiar destino cada 3 segundos
	timer.timeout.connect(_on_timer_timeout)
	timer.start()
	
	# Configurar NavigationAgent
	navigation_agent.path_desired_distance = 4.0
	navigation_agent.target_desired_distance = 10.0
	_set_new_random_target()

func _physics_process(delta):
	if navigation_agent.is_navigation_finished():
		return
	
	var next_path_position = navigation_agent.get_next_path_position()
	movement_direction = global_position.direction_to(next_path_position)
	
	# Actualizar animaciones antes de mover
	_update_animation()
	
	velocity = movement_direction * SPEED
	move_and_slide()

func _update_animation():
	if velocity.length() > 5.0:  # Si se está moviendo
		last_direction = movement_direction
		
		if abs(movement_direction.x) > abs(movement_direction.y):
			if movement_direction.x > 0:
				animated_sprite.play("MoveDerecha")
			else:
				animated_sprite.play("MoveIzquierda")
		else:
			if movement_direction.y > 0:
				animated_sprite.play("MoveAbajo")
			else:
				animated_sprite.play("MoveArriba")
	else:  # Si está quieto
		if abs(last_direction.x) > abs(last_direction.y):
			if last_direction.x > 0:
				animated_sprite.play("IdleDerecha")
			else:
				animated_sprite.play("IdleIzquierda")
		else:
			if last_direction.y > 0:
				animated_sprite.play("IdleAbajo")
			else:
				animated_sprite.play("IdleArriba")

func _set_new_random_target():
	# Generar posición aleatoria en un radio de 500 píxeles
	var random_angle = randf() * 2 * PI
	var random_distance = randf_range(100, 500)
	target_position = global_position + Vector2(cos(random_angle), sin(random_angle)) * random_distance
	
	# Actualizar el destino de navegación
	navigation_agent.target_position = target_position

func _on_timer_timeout():
	_set_new_random_target()
