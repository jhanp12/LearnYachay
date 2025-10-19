extends Control

signal answer_clicked(is_correct: bool, node: Control)

@onready var button: Button = $Button
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

var is_correct_answer = false
var move_speed = 100
var base_color: Color
var hover_color: Color

func _ready():
	# Configurar botón con estilo atractivo
	button.size = Vector2(150, 80)
	button.add_theme_font_size_override("font_size", 20)
	button.pressed.connect(_on_button_pressed)
	
	# Configurar colores aleatorios para cada botón
	setup_button_style()
	
	# Conectar señales para efectos hover
	button.mouse_entered.connect(_on_button_hover)
	button.mouse_exited.connect(_on_button_unhover)
	
	# Iniciar animación default del sprite
	animated_sprite_2d.play("default")
	
	# Animación de entrada
	animate_entrance()

func setup_button_style():
	# Colores aleatorios suaves para niños
	var colors = [
		Color(0.9, 0.6, 0.8),  # Rosa suave
		Color(0.6, 0.8, 0.9),  # Azul suave
		Color(0.8, 0.9, 0.6),  # Verde suave
		Color(0.9, 0.8, 0.6),  # Amarillo suave
		Color(0.8, 0.6, 0.9),  # Morado suave
		Color(0.6, 0.9, 0.8)   # Turquesa suave
	]
	
	base_color = colors[randi() % colors.size()]
	hover_color = base_color.lightened(0.2)
	
	# Aplicar estilo al botón
	var style_normal = StyleBoxFlat.new()
	style_normal.bg_color = base_color
	style_normal.corner_radius_top_left = 15
	style_normal.corner_radius_top_right = 15
	style_normal.corner_radius_bottom_left = 15
	style_normal.corner_radius_bottom_right = 15
	style_normal.border_width_top = 2
	style_normal.border_width_bottom = 2
	style_normal.border_width_left = 2
	style_normal.border_width_right = 2
	style_normal.border_color = base_color.darkened(0.3)
	
	var style_hover = StyleBoxFlat.new()
	style_hover.bg_color = hover_color
	style_hover.corner_radius_top_left = 15
	style_hover.corner_radius_top_right = 15
	style_hover.corner_radius_bottom_left = 15
	style_hover.corner_radius_bottom_right = 15
	style_hover.border_width_top = 3
	style_hover.border_width_bottom = 3
	style_hover.border_width_left = 3
	style_hover.border_width_right = 3
	style_hover.border_color = hover_color.darkened(0.2)
	
	button.add_theme_stylebox_override("normal", style_normal)
	button.add_theme_stylebox_override("hover", style_hover)
	button.add_theme_stylebox_override("pressed", style_hover)
	
	# Color de texto
	button.add_theme_color_override("font_color", Color(0.2, 0.2, 0.4))
	button.add_theme_color_override("font_hover_color", Color(0.1, 0.1, 0.3))

func animate_entrance():
	# Animación de entrada suave
	scale = Vector2(0.3, 0.3)
	rotation = randf_range(-0.3, 0.3)
	
	var tween = create_tween()
	tween.set_parallel(true)
	
	# Escala
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	# Rotación
	tween.tween_property(self, "rotation", 0.0, 0.4).set_ease(Tween.EASE_OUT)
	
	# Efecto de rebote suave
	await tween.finished
	var bounce_tween = create_tween()
	bounce_tween.tween_property(self, "scale", Vector2(1.05, 1.05), 0.1)
	bounce_tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.1)

func setup_answer(answer_text: String, correct: bool):
	button.text = answer_text
	is_correct_answer = correct
	
	# Si es la respuesta correcta, añadir un brillo sutil
	if is_correct_answer:
		add_correct_answer_hint()

func add_correct_answer_hint():
	# Efecto sutil de brillo para respuesta correcta (muy discreto)
	var tween = create_tween()
	tween.set_loops()
	tween.tween_property(self, "modulate", Color(1.1, 1.1, 1.1), 2.0)
	tween.tween_property(self, "modulate", Color(1.0, 1.0, 1.0), 2.0)

func _process(delta):
	# Movimiento suave con pequeña oscilación vertical
	position.x -= move_speed * delta
	position.y += sin(Time.get_ticks_msec() * 0.002 + position.x * 0.01) * 0.5
	
	if position.x < -200:
		animate_exit()

func animate_exit():
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale", Vector2(0.1, 0.1), 0.3)
	tween.tween_property(self, "rotation", randf_range(-1.0, 1.0), 0.3)
	tween.tween_property(self, "modulate", Color.TRANSPARENT, 0.3)
	await tween.finished
	queue_free()

func _on_button_hover():
	# Animación hover
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale", Vector2(1.1, 1.1), 0.2).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "rotation", randf_range(-0.1, 0.1), 0.2)

func _on_button_unhover():
	# Volver al estado normal
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.2).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "rotation", 0.0, 0.2)

func _on_button_pressed():
	# Animación de click
	animate_click()
	answer_clicked.emit(is_correct_answer, self)

func animate_click():
	var tween = create_tween()
	tween.set_parallel(true)
	
	if is_correct_answer:
		# Animación de éxito: explosión de estrellas
		animate_success_click()
	else:
		# Animación de error: temblor y desvanecimiento
		animate_error_click()

func animate_success_click():
	# Cambiar a animación de éxito si tienes una, sino mantener default
	# animated_sprite_2d.play("success") # descomenta si tienes animación de éxito
	
	# Efecto de éxito
	var tween = create_tween()
	tween.set_parallel(true)
	
	# Brillo dorado
	tween.tween_property(self, "modulate", Color.GOLD, 0.2)
	tween.tween_property(self, "scale", Vector2(1.3, 1.3), 0.3).set_ease(Tween.EASE_OUT)
	
	# Rotación de celebración
	tween.tween_property(self, "rotation", PI * 2, 0.5).set_ease(Tween.EASE_OUT)
	
	# Partículas simuladas con múltiples copias pequeñas
	create_success_particles()
	
	# Desvanece después del efecto
	await tween.finished
	var fade_tween = create_tween()
	fade_tween.tween_property(self, "modulate", Color.TRANSPARENT, 0.3)
	await fade_tween.finished
	queue_free()

func animate_error_click():
	# Mantener animación default para errores
	animated_sprite_2d.play("default")
	
	# Efecto de error
	var tween = create_tween()
	tween.set_parallel(true)
	
	# Color rojizo y temblor
	tween.tween_property(self, "modulate", Color.LIGHT_CORAL, 0.1)
	
	# Temblor
	var original_pos = position
	for i in range(8):
		tween.tween_property(self, "position", original_pos + Vector2(randf_range(-10, 10), randf_range(-10, 10)), 0.05)
	
	tween.tween_property(self, "position", original_pos, 0.1)
	tween.tween_property(self, "scale", Vector2(0.8, 0.8), 0.2)
	
	await tween.finished
	
	# Desvanece rápidamente
	var fade_tween = create_tween()
	fade_tween.set_parallel(true)
	fade_tween.tween_property(self, "modulate", Color.TRANSPARENT, 0.2)
	fade_tween.tween_property(self, "scale", Vector2(0.1, 0.1), 0.2)
	await fade_tween.finished
	queue_free()

func create_success_particles():
	# Crear efecto de partículas simples
	for i in range(8):
		var particle = create_simple_particle()
		get_parent().add_child(particle)
		
		var angle = i * PI / 4
		var target_pos = position + Vector2(cos(angle), sin(angle)) * 100
		
		var particle_tween = create_tween()
		particle_tween.set_parallel(true)
		particle_tween.tween_property(particle, "position", target_pos, 0.6).set_ease(Tween.EASE_OUT)
		particle_tween.tween_property(particle, "modulate", Color.TRANSPARENT, 0.6)
		particle_tween.tween_property(particle, "scale", Vector2(0.1, 0.1), 0.6)
		
		# Limpiar partícula
		particle_tween.finished.connect(func(): particle.queue_free())

func create_simple_particle() -> Control:
	var particle = ColorRect.new()
	particle.size = Vector2(8, 8)
	particle.color = Color.YELLOW
	particle.position = position + Vector2(button.size.x/2, button.size.y/2)
	
	# Forma de estrella simple usando rotación
	particle.rotation = randf() * PI * 2
	
	return particle
