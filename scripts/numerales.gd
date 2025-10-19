extends Control

@onready var question_label: Label = $UI/QuestionLabel
@onready var score_label: Label = $UI/ScoreLabel
@onready var feedback_label: Label = $UI/FeedbackLabel
@onready var answer_container: Control = $AnswerContainer
@onready var timer: Timer = $Timer
@onready var exit_button: Button = $ExitButton

var current_question = ""
var correct_answer = 0
var correct_answer_fraction = ""
var score = 0
var question_count = 0
var total_questions = 20  # 5 básicas + 5 fracciones + 5 visuales
var answers_pool = []

# Escenas
var answer_image_scene = preload("res://scenes/answer_image.tscn")
var fraction_circle_scene = preload("res://scenes/fraction_circle.tscn")

# Variable para el visual de fracción actual
var current_fraction_visual = null

func _ready():
	setup_ui()
	generate_new_question()
	timer.timeout.connect(_on_timer_timeout)
	timer.start()
	exit_button.pressed.connect(_on_exit_button_pressed)
	
func setup_ui():
	# Configurar labels con animaciones de entrada
	question_label.text = ""
	question_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	question_label.add_theme_font_size_override("font_size", 32)
	question_label.add_theme_color_override("font_color", Color(0.2, 0.4, 0.8))
	
	score_label.text = "Puntuación: 0"
	score_label.add_theme_font_size_override("font_size", 24)
	score_label.add_theme_color_override("font_color", Color(0.3, 0.7, 0.3))
	
	feedback_label.text = ""
	feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feedback_label.add_theme_font_size_override("font_size", 28)
	
	# Animación de entrada para la UI
	animate_ui_entrance()
	
func _on_exit_button_pressed():
	var exit_tween = create_tween()
	exit_tween.tween_property(self, "modulate", Color.TRANSPARENT, 0.5)
	exit_tween.tween_callback(func(): get_tree().change_scene_to_file("res://scenes/matematicas/matematicas.tscn"))

func animate_ui_entrance():
	# Animación suave de aparición
	var tween = create_tween()
	tween.set_parallel(true)
	
	question_label.modulate.a = 0
	score_label.modulate.a = 0
	
	tween.tween_property(question_label, "modulate:a", 1.0, 0.8)
	tween.tween_property(score_label, "modulate:a", 1.0, 0.8)
	tween.tween_property(question_label, "scale", Vector2(1.1, 1.1), 0.4)
	tween.tween_property(question_label, "scale", Vector2(1.0, 1.0), 0.4).set_delay(0.4)

func generate_new_question():
	clear_feedback()
	clear_answers()
	clear_fraction_visual()
	
	# Animación de cambio de pregunta
	animate_question_change()
	
	if question_count < 5:
		generate_basic_math()
	elif question_count < 10:
		generate_fraction_math()
	else:
		# Nuevas preguntas gráficas con círculos (preguntas 10-14)
		generate_fraction_visual_question()
	
	await get_tree().create_timer(0.3).timeout
	question_label.text = current_question
	create_answer_options()

func animate_question_change():
	var tween = create_tween()
	tween.tween_property(question_label, "scale", Vector2(0.8, 0.8), 0.2)
	tween.tween_property(question_label, "scale", Vector2(1.0, 1.0), 0.2)
	
	# Cambio de color gradual
	var color_tween = create_tween()
	color_tween.tween_method(change_question_color, 0.0, 1.0, 0.5)

func change_question_color(_progress: float):
	var colors = [
		Color(0.8, 0.2, 0.4), # Rosa
		Color(0.2, 0.6, 0.8), # Azul
		Color(0.6, 0.2, 0.8), # Morado
		Color(0.8, 0.6, 0.2)  # Naranja
	]
	var color_index = question_count % colors.size()
	question_label.add_theme_color_override("font_color", colors[color_index])

func generate_basic_math():
	var operations = ["+", "-", "*", "/"]
	var op = operations[randi() % operations.size()]
	
	var a = randi_range(100, 999)
	var b = randi_range(100, 999)
	
	match op:
		"+":
			correct_answer = a + b
			current_question = str(a) + " + " + str(b) + " = ?"
		"-":
			correct_answer = a - b
			current_question = str(a) + " - " + str(b) + " = ?"
		"*":
			# Multiplicación simple
			a = randi_range(10, 99)
			b = randi_range(2, 9)
			correct_answer = a * b
			current_question = str(a) + " × " + str(b) + " = ?"
		"/":
			# División simple (resultado entero)
			b = randi_range(2, 9)
			correct_answer = randi_range(10, 50)
			a = correct_answer * b
			current_question = str(a) + " ÷ " + str(b) + " = ?"

func generate_fraction_math():
	var operations = ["+", "-"]
	var op = operations[randi() % operations.size()]
	
	# Fracciones simples
	var num1 = randi_range(1, 5)
	var den1 = randi_range(2, 8)
	var num2 = randi_range(1, 5)
	var den2 = den1  # Mismo denominador para simplificar
	
	match op:
		"+":
			var result_num = num1 + num2
			correct_answer = float(result_num) / float(den1)
			correct_answer_fraction = str(result_num) + "/" + str(den1)
			current_question = str(num1) + "/" + str(den1) + " + " + str(num2) + "/" + str(den2) + " = ?"
		"-":
			if num1 < num2:
				var temp = num1
				num1 = num2
				num2 = temp
			var result_num = num1 - num2
			correct_answer = float(result_num) / float(den1)
			correct_answer_fraction = str(result_num) + "/" + str(den1)
			current_question = str(num1) + "/" + str(den1) + " - " + str(num2) + "/" + str(den2) + " = ?"

# Nueva función para generar preguntas visuales con círculos
func generate_fraction_visual_question():
	# Fracciones específicas para representar visualmente
	var fractions = [
	{"num": 1, "den": 2, "name": "un medio"},       # 1/2
	{"num": 1, "den": 3, "name": "un tercio"},      # 1/3
	{"num": 2, "den": 3, "name": "dos tercios"},    # 2/3
	{"num": 1, "den": 4, "name": "un cuarto"},      # 1/4
	{"num": 3, "den": 4, "name": "tres cuartos"},   # 3/4
	{"num": 1, "den": 5, "name": "un quinto"},      # 1/5
	{"num": 2, "den": 5, "name": "dos quintos"},    # 2/5
	{"num": 3, "den": 5, "name": "tres quintos"},   # 3/5
	{"num": 1, "den": 6, "name": "un sexto"},       # 1/6
	{"num": 5, "den": 6, "name": "cinco sextos"},   # 5/6
	# Nuevas fracciones añadidas
	{"num": 1, "den": 8, "name": "un octavo"},
	{"num": 3, "den": 8, "name": "tres octavos"},
	{"num": 5, "den": 8, "name": "cinco octavos"},
	{"num": 7, "den": 8, "name": "siete octavos"},
	{"num": 1, "den": 10, "name": "un décimo"},
	{"num": 3, "den": 10, "name": "tres décimos"},
	{"num": 7, "den": 10, "name": "siete décimos"},
	{"num": 9, "den": 10, "name": "nueve décimos"},
	{"num": 1, "den": 12, "name": "un doceavo"},
	{"num": 5, "den": 12, "name": "cinco doceavos"},
	{"num": 7, "den": 12, "name": "siete doceavos"},
	{"num": 11, "den": 12, "name": "once doceavos"},
	{"num": 2, "den": 4, "name": "dos cuartos"},
	{"num": 4, "den": 6, "name": "cuatro sextos"},
	{"num": 2, "den": 8, "name": "dos octavos"},
	{"num": 4, "den": 8, "name": "cuatro octavos"},
	{"num": 6, "den": 8, "name": "seis octavos"},
	{"num": 2, "den": 10, "name": "dos décimos"},
	{"num": 4, "den": 10, "name": "cuatro décimos"},
	{"num": 6, "den": 10, "name": "seis décimos"},
	{"num": 8, "den": 10, "name": "ocho décimos"}
]
	var _total_questions = 35 
	var selected_fraction = fractions[randi() % fractions.size()]
	var num = selected_fraction.num
	var den = selected_fraction.den
	
	correct_answer = float(num) / float(den)
	correct_answer_fraction = str(num) + "/" + str(den)
	
	current_question = "¿Qué fracción representa el área coloreada del círculo?"
	
	# Crear y mostrar el círculo visual
	create_fraction_circle_visual(num, den)

# Función para crear el círculo visual de fracciones
func create_fraction_circle_visual(numerator: int, denominator: int):
	# Crear el círculo usando la escena FractionCircle
	current_fraction_visual = fraction_circle_scene.instantiate()
	$UI.add_child(current_fraction_visual)
	
	# Posicionar el círculo en el centro, debajo de la pregunta
	current_fraction_visual.position = Vector2(
		get_viewport().size.x / 2 - 110,  # Centrado horizontalmente
		question_label.position.y + 120   # Debajo de la pregunta
	)
	
	# Configurar el círculo con la fracción
	current_fraction_visual.setup_fraction(numerator, denominator)

# Función para limpiar el visual de fracción
func clear_fraction_visual():
	if current_fraction_visual:
		current_fraction_visual.queue_free()
		current_fraction_visual = null

func create_answer_options():
	answers_pool.clear()
	
	# Agregar respuesta correcta
	if question_count >= 10:
		# Para preguntas visuales, usar fracciones exactas
		answers_pool.append(correct_answer_fraction)
	elif question_count >= 5:
		# Para fracciones normales, simplificar
		var parts = correct_answer_fraction.split("/")
		var num = parts[0].to_int()
		var den = parts[1].to_int()
		var gcd_val = gcd(num, den)
		answers_pool.append(str(num/gcd_val) + "/" + str(den/gcd_val))
	else:
		# Para matemáticas básicas
		answers_pool.append(str(correct_answer))
	
	# Agregar respuestas incorrectas
	for i in range(4):
		var wrong_answer
		
		if question_count >= 10:
			# Para preguntas visuales - generar fracciones incorrectas similares
			wrong_answer = generate_similar_wrong_fraction()
		elif question_count >= 5:
			# Respuestas fraccionarias incorrectas normales
			var wrong_num = randi_range(1, 10)
			var wrong_den = randi_range(2, 8)
			wrong_answer = str(wrong_num) + "/" + str(wrong_den)
		else:
			# Respuestas numéricas incorrectas
			var offset = randi_range(-100, 100)
			if offset == 0:
				offset = randi_range(1, 50)
			wrong_answer = str(correct_answer + offset)
		
		if wrong_answer not in answers_pool and wrong_answer != correct_answer_fraction:
			answers_pool.append(wrong_answer)
	
	# Llenar hasta 5 opciones si es necesario
	while answers_pool.size() < 5:
		var extra_wrong
		if question_count >= 10:
			extra_wrong = generate_similar_wrong_fraction()
		else:
			extra_wrong = str(correct_answer + randi_range(-200, 200))
		
		if extra_wrong not in answers_pool:
			answers_pool.append(extra_wrong)
	
	# Mezclar respuestas
	answers_pool.shuffle()

# Generar fracciones incorrectas similares para preguntas visuales
func generate_similar_wrong_fraction() -> String:
	var parts = correct_answer_fraction.split("/")
	var correct_num = parts[0].to_int()
	var correct_den = parts[1].to_int()
	
	# Estrategias para generar respuestas incorrectas convincentes
	var strategy = randi() % 4
	match strategy:
		0: # Mismo denominador, numerador diferente
			var wrong_num = correct_num + randi_range(-2, 2)
			if wrong_num <= 0: wrong_num = 1
			if wrong_num >= correct_den: wrong_num = correct_den - 1
			if wrong_num == correct_num: wrong_num = correct_num + 1
			return str(wrong_num) + "/" + str(correct_den)
		1: # Mismo numerador, denominador diferente
			var wrong_den = correct_den + randi_range(-2, 2)
			if wrong_den <= correct_num: wrong_den = correct_num + 1
			if wrong_den <= 1: wrong_den = 2
			if wrong_den == correct_den: wrong_den = correct_den + 1
			return str(correct_num) + "/" + str(wrong_den)
		2: # Fracción invertida (si es posible)
			if correct_den <= 6: # Evitar denominadores muy grandes
				return str(correct_den) + "/" + str(correct_num)
			else:
				return str(randi_range(1, 4)) + "/" + str(randi_range(5, 8))
		_: # Fracción completamente diferente pero similar
			var wrong_num = randi_range(1, 6)
			var wrong_den = randi_range(wrong_num + 1, 8)
			return str(wrong_num) + "/" + str(wrong_den)

func spawn_answer_image():
	var answer_img = answer_image_scene.instantiate()
	answer_container.add_child(answer_img)
	
	# Posición inicial fuera de pantalla (derecha)
	answer_img.position.x = get_viewport().size.x + 100
	answer_img.position.y = randf_range(300, get_viewport().size.y - 200)  # Más abajo para evitar el círculo
	
	# Asignar respuesta aleatoria
	var answer_text = answers_pool[randi() % answers_pool.size()]
	var is_correct = false
	
	if question_count >= 10:
		# Para preguntas visuales
		is_correct = (answer_text == correct_answer_fraction)
	elif question_count >= 5:
		# Para fracciones normales
		is_correct = is_correct_fraction(answer_text)
	else:
		# Para matemáticas básicas
		is_correct = (answer_text == str(correct_answer))
	
	answer_img.setup_answer(answer_text, is_correct)
	
	# Conectar señal
	answer_img.answer_clicked.connect(_on_answer_clicked)

func is_correct_fraction(answer_text: String) -> bool:
	if "/" not in answer_text:
		return false
	
	var parts = answer_text.split("/")
	if parts.size() != 2:
		return false
	
	var num = parts[0].to_int()
	var den = parts[1].to_int()
	
	if den == 0:
		return false
	
	return abs(float(num) / float(den) - correct_answer) < 0.001

func _on_answer_clicked(is_correct: bool, answer_node):
	# Animación de feedback
	animate_feedback(is_correct)
	
	# Animar el círculo de fracción si existe
	if current_fraction_visual:
		if is_correct:
			current_fraction_visual.animate_success()
		else:
			current_fraction_visual.animate_error()
	
	if is_correct:
		score += 1
		feedback_label.text = "¡Correcto! +1 ⭐"
		feedback_label.add_theme_color_override("font_color", Color.GREEN)
		# Animación de éxito
		animate_success()
		
		# SOLO AQUÍ incrementamos el contador de preguntas
		question_count += 1
		
		# Actualizamos la pantalla de puntuación
		update_score_display()
		
		# Verificar si el juego ha terminado
		if question_count >= total_questions:
			await get_tree().create_timer(1.5).timeout
			end_game()
		else:
			# Eliminar todas las respuestas y continuar
			clear_answers()
			await get_tree().create_timer(1.5).timeout
			generate_new_question()
	else:
		score -= 1
		feedback_label.text = "Incorrecto. -1 💔"
		feedback_label.add_theme_color_override("font_color", Color.RED)
		# Animación de error
		animate_error()
		answer_node.queue_free()
		
		# Actualizar puntuación sin avanzar pregunta
		update_score_display()
	
	# Verificar si el juego ha terminado
	if question_count >= total_questions:
		await get_tree().create_timer(1.5).timeout
		end_game()
	else:
		# Si respondió correctamente, eliminar todas las respuestas y continuar
		if is_correct:
			clear_answers()
			await get_tree().create_timer(1.5).timeout
			generate_new_question()

func animate_feedback(is_correct: bool):
	var tween = create_tween()
	tween.set_parallel(true)
	
	feedback_label.scale = Vector2.ZERO
	tween.tween_property(feedback_label, "scale", Vector2(1.2, 1.2), 0.3)
	tween.tween_property(feedback_label, "scale", Vector2(1.0, 1.0), 0.2).set_delay(0.3)
	
	if is_correct:
		tween.tween_property(feedback_label, "rotation", 0.1, 0.1)
		tween.tween_property(feedback_label, "rotation", -0.1, 0.1).set_delay(0.1)
		tween.tween_property(feedback_label, "rotation", 0.0, 0.1).set_delay(0.2)

func animate_success():
	# Efecto de brillo en la pregunta
	var tween = create_tween()
	tween.set_parallel(true)
	
	var _original_color = question_label.get_theme_color("font_color")
	tween.tween_property(question_label, "modulate", Color.YELLOW, 0.2)
	tween.tween_property(question_label, "modulate", Color.WHITE, 0.3).set_delay(0.2)

func animate_error():
	# Efecto de temblor
	var tween = create_tween()
	var original_pos = question_label.position
	
	for i in range(6):
		tween.tween_property(question_label, "position", original_pos + Vector2(randf_range(-5, 5), 0), 0.05)
	tween.tween_property(question_label, "position", original_pos, 0.1)

func update_score_display():
	score_label.text = "Puntuación: " + str(score) + " | Pregunta: " + str(question_count) + "/" + str(total_questions)
	
	# Animación del puntaje
	var tween = create_tween()
	tween.tween_property(score_label, "scale", Vector2(1.1, 1.1), 0.1)
	tween.tween_property(score_label, "scale", Vector2(1.0, 1.0), 0.1)

func end_game():
	# Detener el timer y limpiar respuestas
	timer.stop()
	clear_answers()
	clear_fraction_visual()
	
	# Animación final
	animate_game_end()
	
	# Mostrar resultado final
	question_label.text = "¡JUEGO TERMINADO! 🎉"
	
	var result_message = ""
	var percentage = float(score) / float(total_questions) * 100.0
	
	if score == total_questions:
		result_message = "¡PERFECTO! 🏆 " + str(score) + "/" + str(total_questions)
		feedback_label.add_theme_color_override("font_color", Color.GOLD)
	elif score >= total_questions * 0.7:
		result_message = "¡Muy bien! 🌟 " + str(score) + "/" + str(total_questions) + " (" + str(int(percentage)) + "%)"
		feedback_label.add_theme_color_override("font_color", Color.GREEN)
	elif score >= total_questions * 0.5:
		result_message = "Bien hecho 👍 " + str(score) + "/" + str(total_questions) + " (" + str(int(percentage)) + "%)"
		feedback_label.add_theme_color_override("font_color", Color.YELLOW)
	else:
		result_message = "Sigue practicando 💪 " + str(score) + "/" + str(total_questions) + " (" + str(int(percentage)) + "%)"
		feedback_label.add_theme_color_override("font_color", Color.RED)
	
	feedback_label.text = result_message
	score_label.text = "Resultado Final"

func animate_game_end():
	var tween = create_tween()
	tween.set_parallel(true)
	
	# Animación de celebración
	tween.tween_property(question_label, "scale", Vector2(1.3, 1.3), 0.5)
	tween.tween_property(question_label, "rotation", 0.1, 0.2)
	tween.tween_property(question_label, "rotation", -0.1, 0.2).set_delay(0.2)
	tween.tween_property(question_label, "rotation", 0.0, 0.2).set_delay(0.4)
	
	# Efecto de colores
	for i in range(5):
		var delay = i * 0.3
		tween.tween_method(flash_colors, 0.0, 1.0, 0.2).set_delay(delay)

func flash_colors(_progress: float):
	var colors = [Color.RED, Color.GREEN, Color.BLUE, Color.YELLOW, Color.MAGENTA]
	var color = colors[randi() % colors.size()]
	question_label.add_theme_color_override("font_color", color)

func clear_answers():
	for child in answer_container.get_children():
		child.queue_free()

func clear_feedback():
	feedback_label.text = ""

func _on_timer_timeout():
	spawn_answer_image()

func gcd(a: int, b: int) -> int:
	while b != 0:
		var temp = b
		b = a % b
		a = temp
	return a
