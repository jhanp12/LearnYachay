extends Control

# Referencias a nodos
@onready var question_label: Label = $UI/question_label
@onready var circle: Control = $GameArea/Circle
@onready var segments_container: Node2D = $GameArea/Circle/segments_container
@onready var check_button: Button = $UI/ButtonContainer/CheckButton
@onready var next_button: Button = $UI/ButtonContainer/NextButton
@onready var result_label: Label = $result_label
@onready var exit_button: Button = $ExitButton

# Variables del juego
var current_question = {}
var painted_segments = 0
var total_segments = 8  # Se actualizará dinámicamente
var questions = []
var current_question_index = 0
var circle_control: Control
var painted_segments_array = []
var segment_colors = []
var tween: Tween
var particle_colors = [Color.RED, Color.BLUE, Color.GREEN, Color.YELLOW, Color.PURPLE, Color.CYAN, Color.ORANGE, Color.PINK]
var question_answered_correctly = false

func _ready():
	setup_ui()
	generate_questions()
	setup_circle()
	show_current_question()
	create_animated_background()
	
	# Conectar señales
	next_button.pressed.connect(_on_next_button_pressed)
	check_button.pressed.connect(_on_check_button_pressed)
	exit_button.pressed.connect(_on_exit_button_pressed)
	
	# Crear tween para animaciones
	tween = create_tween()
	tween.set_parallel(true)

func setup_ui():
	if has_node("UI/Title"):
		var title = $UI/Title
		title.text = "🎨 Juego de Fracciones Divertido 🎨"
		title.add_theme_font_size_override("font_size", 28)
		title.modulate = Color.MAGENTA
		
		# Animación del título
		animate_title_bounce(title)
	
	if has_node("Background"):
		$Background.color = Color(0.4, 0.8, 1.0)
	
	result_label.text = ""
	
	# Estilizar botones
	style_button(next_button, Color.GREEN)
	style_button(check_button, Color.ORANGE)

func generate_questions():
	questions = [
		# Fracciones simples
		{"type": "simple", "numerator": 1, "denominator": 2, "text": "Pinta 1/2 del círculo"},
		{"type": "simple", "numerator": 1, "denominator": 3, "text": "Pinta 1/3 del círculo"},
		{"type": "simple", "numerator": 2, "denominator": 3, "text": "Pinta 2/3 del círculo"},
		{"type": "simple", "numerator": 1, "denominator": 4, "text": "Pinta 1/4 del círculo"},
		{"type": "simple", "numerator": 3, "denominator": 4, "text": "Pinta 3/4 del círculo"},
		
		# Sumas de fracciones con mismo denominador
		{"type": "sum", "fractions": [{"num": 1, "den": 2}, {"num": 1, "den": 2}], "result_num": 2, "result_den": 2, "text": "Pinta 1/2 + 1/2"},
		{"type": "sum", "fractions": [{"num": 1, "den": 4}, {"num": 1, "den": 4}], "result_num": 2, "result_den": 4, "text": "Pinta 1/4 + 1/4"},
		{"type": "sum", "fractions": [{"num": 1, "den": 3}, {"num": 1, "den": 3}], "result_num": 2, "result_den": 3, "text": "Pinta 1/3 + 1/3"},
		{"type": "sum", "fractions": [{"num": 2, "den": 5}, {"num": 1, "den": 5}], "result_num": 3, "result_den": 5, "text": "Pinta 2/5 + 1/5"},
		{"type": "sum", "fractions": [{"num": 1, "den": 6}, {"num": 2, "den": 6}], "result_num": 3, "result_den": 6, "text": "Pinta 1/6 + 2/6"},
		
		# Sumas de fracciones con diferentes denominadores (convertidas)
		{"type": "sum", "fractions": [{"num": 1, "den": 2}, {"num": 1, "den": 4}], "result_num": 3, "result_den": 4, "text": "Pinta 1/2 + 1/4"},
		{"type": "sum", "fractions": [{"num": 1, "den": 3}, {"num": 1, "den": 6}], "result_num": 3, "result_den": 6, "text": "Pinta 1/3 + 1/6"},
		{"type": "sum", "fractions": [{"num": 2, "den": 3}, {"num": 1, "den": 6}], "result_num": 5, "result_den": 6, "text": "Pinta 2/3 + 1/6"},
		
		# Restas de fracciones con mismo denominador
		{"type": "subtract", "fractions": [{"num": 3, "den": 4}, {"num": 1, "den": 4}], "result_num": 2, "result_den": 4, "text": "Pinta 3/4 - 1/4"},
		{"type": "subtract", "fractions": [{"num": 2, "den": 3}, {"num": 1, "den": 3}], "result_num": 1, "result_den": 3, "text": "Pinta 2/3 - 1/3"},
		{"type": "subtract", "fractions": [{"num": 4, "den": 5}, {"num": 2, "den": 5}], "result_num": 2, "result_den": 5, "text": "Pinta 4/5 - 2/5"},
		{"type": "subtract", "fractions": [{"num": 5, "den": 6}, {"num": 2, "den": 6}], "result_num": 3, "result_den": 6, "text": "Pinta 5/6 - 2/6"},
		
		# Restas de fracciones con diferentes denominadores
		{"type": "subtract", "fractions": [{"num": 3, "den": 4}, {"num": 1, "den": 2}], "result_num": 1, "result_den": 4, "text": "Pinta 3/4 - 1/2"},
		{"type": "subtract", "fractions": [{"num": 2, "den": 3}, {"num": 1, "den": 6}], "result_num": 3, "result_den": 6, "text": "Pinta 2/3 - 1/6"},
		{"type": "subtract", "fractions": [{"num": 1, "den": 2}, {"num": 1, "den": 4}], "result_num": 1, "result_den": 4, "text": "Pinta 1/2 - 1/4"},
	]

# Función para determinar cuántos segmentos necesita el círculo según la pregunta
func get_segments_for_question(question_data: Dictionary) -> int:
	if question_data.type == "simple":
		return question_data.denominator
	elif question_data.type == "sum" or question_data.type == "subtract":
		# Para operaciones, usar el denominador del resultado
		return question_data.result_den
	return 8  # Valor por defecto

# Función para obtener cuántos segmentos deben pintarse
func get_expected_painted_segments(question_data: Dictionary) -> int:
	if question_data.type == "simple":
		return question_data.numerator
	elif question_data.type == "sum" or question_data.type == "subtract":
		# Para operaciones, usar el numerador del resultado
		return question_data.result_num
	return 0

func setup_circle():
	# Limpiar segmentos existentes
	for child in segments_container.get_children():
		child.queue_free()
	
	await get_tree().process_frame
	
	# Actualizar total_segments según la pregunta actual
	if current_question.size() > 0:
		total_segments = get_segments_for_question(current_question)
	
	# Inicializar array de segmentos pintados
	painted_segments_array.resize(total_segments)
	painted_segments_array.fill(false)
	
	# Generar colores aleatorios para cada segmento
	segment_colors.clear()
	for i in range(total_segments):
		segment_colors.append(particle_colors[i % particle_colors.size()])
	
	# Crear control del círculo
	circle_control = Control.new()
	circle_control.name = "CircleControl"
	circle_control.size = Vector2(250, 250)
	circle_control.custom_minimum_size = Vector2(250, 250)
	segments_container.add_child(circle_control)
	
	# Conectar eventos
	circle_control.draw.connect(_on_circle_draw)
	circle_control.gui_input.connect(_on_circle_input)
	
	# Animar la aparición del círculo
	circle_control.scale = Vector2.ZERO
	var appear_tween = create_tween()
	appear_tween.tween_property(circle_control, "scale", Vector2.ONE, 0.5)
	appear_tween.tween_callback(circle_control.queue_redraw)

func _on_circle_draw():
	if not circle_control:
		return
		
	var center_pos = circle_control.size / 2
	var radius = min(circle_control.size.x, circle_control.size.y) / 2 - 20
	
	# Dibujar todos los segmentos
	for i in range(total_segments):
		draw_segment(i, center_pos, radius)

func draw_segment(index: int, center_pos: Vector2, radius: float):
	var angle_start = (2 * PI * index) / total_segments - PI/2
	var angle_end = (2 * PI * (index + 1)) / total_segments - PI/2
	
	# Color del segmento
	var color = Color.WHITE
	if painted_segments_array[index]:
		color = segment_colors[index]
		# Efecto de brillo para segmentos pintados
		color = color.lightened(0.3)
	
	# Crear puntos del segmento
	var points = PackedVector2Array()
	points.append(center_pos)
	
	var steps = 32
	for i in range(steps + 1):
		var angle = angle_start + (angle_end - angle_start) * i / steps
		var point = center_pos + Vector2(cos(angle), sin(angle)) * radius
		points.append(point)
	
	# Dibujar el segmento con efecto de degradado
	circle_control.draw_colored_polygon(points, color)
	
	# Borde más grueso y colorido
	var border_color = Color.BLACK
	if painted_segments_array[index]:
		border_color = segment_colors[index].darkened(0.4)
	circle_control.draw_polyline(points, border_color, 3.0, true)
	
	# Líneas divisorias
	var start_point = center_pos + Vector2(cos(angle_start), sin(angle_start)) * radius
	var end_point = center_pos + Vector2(cos(angle_end), sin(angle_end)) * radius
	circle_control.draw_line(center_pos, start_point, Color.BLACK, 3.0)
	circle_control.draw_line(center_pos, end_point, Color.BLACK, 3.0)
	
	# Dibujar un pequeño círculo en el centro
	circle_control.draw_circle(center_pos, 15, Color.GOLD)

func _on_circle_input(event: InputEvent):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			var clicked_segment = get_segment_at_position(event.position)
			if clicked_segment >= 0:
				toggle_segment(clicked_segment)

func get_segment_at_position(pos: Vector2) -> int:
	var center_pos = circle_control.size / 2
	var radius = min(circle_control.size.x, circle_control.size.y) / 2 - 20
	var distance = pos.distance_to(center_pos)
	
	# Verificar si está dentro del círculo
	if distance > radius or distance < 20:
		return -1
	
	# Calcular ángulo
	var angle = atan2(pos.y - center_pos.y, pos.x - center_pos.x) + PI/2
	if angle < 0:
		angle += 2 * PI
	
	# Encontrar el segmento
	var segment_angle = 2 * PI / total_segments
	return int(angle / segment_angle) % total_segments

func toggle_segment(index: int):
	if index >= 0 and index < painted_segments_array.size():
		painted_segments_array[index] = !painted_segments_array[index]
		
		# Animación de rebote para el círculo cuando se pinta
		if painted_segments_array[index]:
			create_paint_animation(index)
			create_sparkle_effect()
		
		circle_control.queue_redraw()
		
		# Actualizar contador
		painted_segments = 0
		for painted in painted_segments_array:
			if painted:
				painted_segments += 1
		
		# Resetear el estado de respuesta correcta cuando se modifica
		question_answered_correctly = false
		result_label.text = ""
		update_next_button_state()
		
		print("Segmentos pintados: ", painted_segments, "/", total_segments)

func show_current_question():
	if current_question_index >= questions.size():
		question_label.text = "🎉 ¡Juego completado! ¡Eres increíble! 🎉"
		next_button.disabled = true
		check_button.disabled = true
		create_victory_animation()
		return
	
	current_question = questions[current_question_index]
	question_label.text = "🎯 " + current_question.text + " 🎯"
	
	# Configurar el círculo con el número correcto de segmentos ANTES de resetear
	setup_circle()
	
	result_label.text = ""
	question_answered_correctly = false
	
	check_button.disabled = false
	update_next_button_state()
	
	# Animación de entrada para la pregunta
	animate_question_entrance()

func reset_circle():
	painted_segments = 0
	if painted_segments_array.size() > 0:
		painted_segments_array.fill(false)
	if circle_control:
		circle_control.queue_redraw()

func update_next_button_state():
	next_button.disabled = !question_answered_correctly

func _on_check_button_pressed():
	var expected_segments = get_expected_painted_segments(current_question)
	var correct = painted_segments == expected_segments
	
	if correct:
		result_label.text = "🎉 ¡Excelente! ¡Correcto! 🎉"
		result_label.modulate = Color.GREEN
		question_answered_correctly = true
		update_next_button_state()
		create_success_animation()
		play_success_sound_effect()
	else:
		var result_text = ""
		if current_question.type == "simple":
			result_text = str(current_question.numerator) + "/" + str(current_question.denominator)
		elif current_question.type == "sum":
			result_text = str(current_question.result_num) + "/" + str(current_question.result_den)
		elif current_question.type == "subtract":
			result_text = str(current_question.result_num) + "/" + str(current_question.result_den)
		
		result_label.text = "😊 ¡Casi! La respuesta es " + result_text + " (pinta " + str(expected_segments) + " de " + str(total_segments) + " partes) 😊"
		result_label.modulate = Color.RED
		question_answered_correctly = false
		update_next_button_state()
		create_shake_animation()

func _on_next_button_pressed():
	if question_answered_correctly:
		current_question_index += 1
		show_current_question()
		create_transition_animation()

func _on_exit_button_pressed():
	var exit_tween = create_tween()
	exit_tween.tween_property(self, "modulate", Color.TRANSPARENT, 0.5)
	exit_tween.tween_callback(func(): get_tree().change_scene_to_file("res://scenes/matematicas/matematicas.tscn"))

# ===== FUNCIONES DE ANIMACIÓN =====

func animate_title_bounce(title_node: Label):
	var bounce_tween = create_tween()
	bounce_tween.set_loops()
	bounce_tween.tween_property(title_node, "scale", Vector2(1.1, 1.1), 1.0)
	bounce_tween.tween_property(title_node, "scale", Vector2(1.0, 1.0), 1.0)

func style_button(button: Button, color: Color):
	button.modulate = color
	button.add_theme_font_size_override("font_size", 16)

func create_animated_background():
	for i in range(10):
		create_floating_particle()

func create_floating_particle():
	var particle = ColorRect.new()
	particle.size = Vector2(8, 8)
	particle.color = particle_colors[randi() % particle_colors.size()]
	particle.position = Vector2(randf() * get_viewport().size.x, get_viewport().size.y + 50)
	add_child(particle)
	
	var particle_tween = create_tween()
	particle_tween.tween_property(particle, "position:y", -50, randf_range(3.0, 6.0))
	particle_tween.parallel().tween_property(particle, "rotation", randf() * PI * 2, randf_range(2.0, 4.0))
	particle_tween.tween_callback(particle.queue_free)

func create_paint_animation(_segment_index: int):
	if not circle_control:
		return
	
	var paint_tween = create_tween()
	paint_tween.tween_property(circle_control, "scale", Vector2(1.1, 1.1), 0.1)
	paint_tween.tween_property(circle_control, "scale", Vector2(1.0, 1.0), 0.1)

func create_sparkle_effect():
	for i in range(5):
		var sparkle = ColorRect.new()
		sparkle.size = Vector2(4, 4)
		sparkle.color = Color.YELLOW
		sparkle.position = circle_control.global_position + Vector2(randf_range(-50, 50), randf_range(-50, 50))
		get_parent().add_child(sparkle)
		
		var sparkle_tween = create_tween()
		sparkle_tween.tween_property(sparkle, "modulate", Color.TRANSPARENT, 0.5)
		sparkle_tween.parallel().tween_property(sparkle, "scale", Vector2(2.0, 2.0), 0.5)
		sparkle_tween.tween_callback(sparkle.queue_free)

func animate_question_entrance():
	question_label.modulate = Color.TRANSPARENT
	question_label.scale = Vector2(0.5, 0.5)
	
	var entrance_tween = create_tween()
	entrance_tween.parallel().tween_property(question_label, "modulate", Color.WHITE, 0.5)
	entrance_tween.parallel().tween_property(question_label, "scale", Vector2(1.0, 1.0), 0.5)

func create_success_animation():
	var success_tween = create_tween()
	success_tween.tween_property(result_label, "scale", Vector2(1.2, 1.2), 0.2)
	success_tween.tween_property(result_label, "scale", Vector2(1.0, 1.0), 0.2)
	
	# Crear confeti
	for i in range(20):
		create_confetti()

func create_confetti():
	var confetti = ColorRect.new()
	confetti.size = Vector2(6, 6)
	confetti.color = particle_colors[randi() % particle_colors.size()]
	confetti.position = Vector2(randf() * get_viewport().size.x, -10)
	add_child(confetti)
	
	var confetti_tween = create_tween()
	confetti_tween.tween_property(confetti, "position:y", get_viewport().size.y + 50, randf_range(2.0, 4.0))
	confetti_tween.parallel().tween_property(confetti, "rotation", randf() * PI * 4, randf_range(1.0, 3.0))
	confetti_tween.tween_callback(confetti.queue_free)

func create_shake_animation():
	var original_pos = result_label.position
	var shake_tween = create_tween()
	for i in range(6):
		var offset = Vector2(randf_range(-5, 5), randf_range(-5, 5))
		shake_tween.tween_property(result_label, "position", original_pos + offset, 0.05)
	shake_tween.tween_property(result_label, "position", original_pos, 0.05)

func create_victory_animation():
	var victory_tween = create_tween()
	victory_tween.tween_property(question_label, "scale", Vector2(1.3, 1.3), 0.5)
	victory_tween.parallel().tween_property(question_label, "modulate", Color.GOLD, 0.5)
	
	# Lluvia de confeti extra
	for i in range(50):
		create_confetti()

func create_transition_animation():
	if circle_control:
		var transition_tween = create_tween()
		transition_tween.tween_property(circle_control, "rotation", circle_control.rotation + PI * 2, 0.5)

func play_success_sound_effect():
	var sound_indicator = Label.new()
	sound_indicator.text = "♪♫♪"
	sound_indicator.position = result_label.position + Vector2(100, 0)
	sound_indicator.modulate = Color.CYAN
	add_child(sound_indicator)
	
	var sound_tween = create_tween()
	sound_tween.tween_property(sound_indicator, "position:y", sound_indicator.position.y - 50, 1.0)
	sound_tween.parallel().tween_property(sound_indicator, "modulate", Color.TRANSPARENT, 1.0)
	sound_tween.tween_callback(sound_indicator.queue_free)
