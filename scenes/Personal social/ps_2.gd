extends Control

# Referencias a nodos UI
@onready var scenario_panel = $ScenarioPanel
@onready var scenario_label = $ScenarioPanel/VBoxContainer/ScenarioLabel
@onready var scenario_image = $ScenarioPanel/VBoxContainer/ScenarioImage
@onready var choices_container = $ScenarioPanel/VBoxContainer/ChoicesContainer
@onready var result_panel = $ResultPanel
@onready var result_label = $ResultPanel/VBoxContainer/ResultLabel
@onready var result_image = $ResultPanel/VBoxContainer/ResultImage
@onready var next_button = $ResultPanel/VBoxContainer/NextButton
@onready var exit_button: Button = $ExitButton

# Variables del juego
var current_scenario_index = 0
var score = 0
var scenarios = []
var game_finished = false

# Estructura de datos para los escenarios
func _ready():
	initialize_scenarios()
	setup_ui()
	start_game()
	exit_button.pressed.connect(_on_exit_button_pressed)
	
func _on_exit_button_pressed():
	var exit_tween = create_tween()
	exit_tween.tween_property(self, "modulate", Color.TRANSPARENT, 0.5)
	exit_tween.tween_callback(func(): get_tree().change_scene_to_file("res://scenes/Personal social/ps.tscn"))

func initialize_scenarios():
	scenarios = [
		{
			"text": "Durante la reunión comunal, tu tío empieza a discutir en voz alta. ¿Qué haces?",
			"image_path": "res://sprites/Images/PS/R1.jpg",
			"choices": [
				{
					"text": "A. Le pides que se calme con respeto",
					"is_positive": true,
					"result": "Tu tío se calma y la reunión continúa en armonía. Todos te agradecen por manejar la situación con madurez.",
					"result_image": "res://images/resultado_positivo1.png"
				},
				{
					"text": "B. Te ríes",
					"is_positive": false,
					"result": "Tu risa empeora la situación. Otros se sienten incómodos y la reunión se vuelve tensa.",
					"result_image": "res://images/resultado_negativo1.png"
				},
				{
					"text": "C. Le gritas que se calle",
					"is_positive": false,
					"result": "Los gritos empeoran todo. Ahora hay dos personas discutiendo y la reunión se arruina.",
					"result_image": "res://images/resultado_negativo2.png"
				}
			]
		},
		{
			"text": "Ves a un niño siendo molestado por otros en el parque. ¿Qué haces?",
			"image_path": "res://sprites/Images/PS/R2.jpg",
			"choices": [
				{
					"text": "A. Finges no ver nada",
					"is_positive": false,
					"result": "El niño sigue siendo molestado. Tu inacción permitió que continuara la injusticia.",
					"result_image": "res://images/resultado_negativo3.png"
				},
				{
					"text": "B. Intervienes y ayudas al niño",
					"is_positive": true,
					"result": "El niño se siente protegido y los molestones se van. Has demostrado valentía y compasión.",
					"result_image": "res://images/resultado_positivo2.png"
				},
				{
					"text": "C. Te unes a molestar al niño",
					"is_positive": false,
					"result": "El niño se siente peor. Has elegido ser parte del problema en lugar de la solución.",
					"result_image": "res://images/resultado_negativo4.png"
				}
			]
		},
		{
			"text": "Tu amigo te pide que le hagas la tarea mientras él juega videojuegos. ¿Qué respondes?",
			"image_path": "res://sprites/Images/PS/R3.jpg",
			"choices": [
				{
					"text": "A. Le haces toda la tarea",
					"is_positive": false,
					"result": "Tu amigo no aprende nada y se vuelve más dependiente. No le has ayudado realmente.",
					"result_image": "res://images/resultado_negativo5.png"
				},
				{
					"text": "B. Te niegas sin explicar por qué",
					"is_positive": false,
					"result": "Tu amigo se siente rechazado y confundido. Podrías haber explicado mejor tu posición.",
					"result_image": "res://images/resultado_negativo6.png"
				},
				{
					"text": "C. Le ayudas a entenderla, pero no se la haces",
					"is_positive": true,
					"result": "Tu amigo aprende y valora tu ayuda. Le has enseñado responsabilidad.",
					"result_image": "res://images/resultado_positivo3.png"
				}
			]
		},
		{
			"text": "En el mercado, el vendedor se equivoca y te da más vuelto del que te corresponde. ¿Qué haces?",
			"image_path": "res://sprites/Images/PS/R4.jpg",
			"choices": [
				{
					"text": "A. Te quedas callado y te vas",
					"is_positive": false,
					"result": "El vendedor descubre el error más tarde y pierde dinero. Tu silencio causó un problema a alguien trabajador.",
					"result_image": "res://images/resultado_negativo7.png"
				},
				{
					"text": "B. Le devuelves el dinero extra",
					"is_positive": true,
					"result": "El vendedor te agradece profundamente y otros clientes admiran tu honestidad. Has dado un gran ejemplo.",
					"result_image": "res://images/resultado_positivo4.png"
				},
				{
					"text": "C. Finges no darte cuenta",
					"is_positive": false,
					"result": "Te sientes culpable el resto del día. La deshonestidad no trae verdadera felicidad.",
					"result_image": "res://images/resultado_negativo8.png"
				}
			]
		},
		{
			"text": "Tu hermana menor rompió tu juguete favorito por accidente y está llorando. ¿Cómo reaccionas?",
			"image_path": "res://sprites/Images/PS/R5.jpg",
			"choices": [
				{
					"text": "A. Te vas sin decir nada",
					"is_positive": false,
					"result": "Tu hermana se siente abandonada y culpable. Tu frialdad lastimó más que las palabras.",
					"result_image": "res://images/resultado_negativo10.png"
				},
				{
					"text": "B. Le gritás y la hacés sentir peor",
					"is_positive": false,
					"result": "Tu hermana llora más fuerte y tus padres se enojan contigo. Has empeorado una situación accidental.",
					"result_image": "res://images/resultado_negativo9.png"
				},
				{
					"text": "C. La consolás y le decís que está bien",
					"is_positive": true,
					"result": "Tu hermana se calma y promete ser más cuidadosa. Has fortalecido el vínculo familiar con tu comprensión.",
					"result_image": "res://images/resultado_positivo5.png"
				}
			]
		},
		{
			"text": "En la escuela, ves que alguien dejó caer su billetera sin darse cuenta. ¿Qué haces?",
			"image_path": "res://sprites/Images/PS/R6.jpg",
			"choices": [
				{
					"text": "A. Corrés a devolvérsela inmediatamente",
					"is_positive": true,
					"result": "La persona te agradece enormemente y el director te felicita públicamente. Tu honestidad es reconocida por todos.",
					"result_image": "res://images/resultado_positivo6.png"
				},
				{
					"text": "B. Fingís no haberla visto",
					"is_positive": false,
					"result": "La persona busca desesperadamente su billetera. Podrías haber evitado su sufrimiento fácilmente.",
					"result_image": "res://images/resultado_negativo12.png"
				},
				{
					"text": "C. La agarrás y te la quedás",
					"is_positive": false,
					"result": "Más tarde descubren que fuiste tú. Pierdes la confianza de tus compañeros y maestros.",
					"result_image": "res://images/resultado_negativo11.png"
				}
			]
		},
		{
			"text": "Tu abuela te pide ayuda para cargar las bolsas del supermercado, pero estás jugando con tus amigos. ¿Qué haces?",
			"image_path": "res://sprites/Images/PS/R7.jpg",
			"choices": [
				{
					"text": "A. La ignorás completamente",
					"is_positive": false,
					"result": "Tu abuela se ve triste y decepcionada. Has perdido una oportunidad de mostrar amor y respeto.",
					"result_image": "res://images/resultado_negativo14.png"
				},
				{
					"text": "B. Dejás el juego y ayudás a tu abuela",
					"is_positive": true,
					"result": "Tu abuela sonríe orgullosa y tus amigos admiran tu respeto familiar. Has mostrado verdaderos valores.",
					"result_image": "res://images/resultado_positivo7.png"
				},
				{
					"text": "C. Le decís que esperé un poco más",
					"is_positive": false,
					"result": "Tu abuela se cansa esperando y se siente poco valorada. Los adultos mayores merecen prioridad.",
					"result_image": "res://images/resultado_negativo13.png"
				}
			]
		},
		{
			"text": "En el recreo, un compañero nuevo se ve solo y triste porque nadie lo incluye. ¿Qué haces?",
			"image_path": "res://sprites/Images/PS/R8.jpg",
			"choices": [
				{
					"text": "A. Lo mirás pero no haces nada",
					"is_positive": false,
					"result": "El niño sigue sintiéndose excluido y solo. Tu inacción prolongó su tristeza innecesariamente.",
					"result_image": "res://images/resultado_negativo15.png"
				},
				{
					"text": "B. Te burlás de él con otros",
					"is_positive": false,
					"result": "El niño se siente peor y no quiere volver a la escuela. Has contribuido al bullying.",
					"result_image": "res://images/resultado_negativo16.png"
				},
				{
					"text": "C. Te acercás e invitás a jugar con tu grupo",
					"is_positive": true,
					"result": "El niño nuevo sonríe por primera vez y se hace amigo de todos. Has creado una nueva amistad hermosa.",
					"result_image": "res://images/resultado_positivo8.png"
				}
			]
		},
		{
			"text": "Encontrás un gatito herido en la calle mientras caminas a casa. ¿Qué decides hacer?",
			"image_path": "res://sprites/Images/PS/R9.jpg",
			"choices": [
				{
					"text": "A. Lo llevás a casa y pedís ayuda a tus padres",
					"is_positive": true,
					"result": "Tus padres te ayudan a llevar el gatito al veterinario. Has salvado una vida y mostrado gran compasión.",
					"result_image": "res://images/resultado_positivo9.png"
				},
				{
					"text": "B. Lo molestás porque está indefenso",
					"is_positive": false,
					"result": "El gatito sufre más dolor. Maltratar a un animal indefenso muestra falta total de empatía.",
					"result_image": "res://images/resultado_negativo18.png"
				},
				{
					"text": "C. Seguís caminando porque no es tu problema",
					"is_positive": false,
					"result": "El gatito sufre más y podría no sobrevivir. Perdiste la oportunidad de hacer una diferencia real.",
					"result_image": "res://images/resultado_negativo17.png"
				}
			]
		},
		{
			"text": "Tu mamá te pide que ordenes tu cuarto, pero prefieres ver televisión. ¿Cómo respondes?",
			"image_path": "res://sprites/Images/PS/R10.jpg",
			"choices": [
				{
					"text": "A. Te hacés el sordo y seguís viendo TV",
					"is_positive": false,
					"result": "Tu mamá se siente irrespetada y te castiga sin televisión. La desobediencia siempre tiene consecuencias.",
					"result_image": "res://images/resultado_negativo20.png"
				},
				{
					"text": "B. Apagás la TV y ordenás tu cuarto inmediatamente",
					"is_positive": true,
					"result": "Tu mamá se siente orgullosa de tu responsabilidad y te permite ver TV después. La obediencia trae recompensas.",
					"result_image": "res://images/resultado_positivo10.png"
				},
				{
					"text": "C. Le decís 'en un ratito' pero no lo haces",
					"is_positive": false,
					"result": "Tu mamá se frustra y se enoja contigo. Las promesas rotas dañan la confianza familiar.",
					"result_image": "res://images/resultado_negativo19.png"
				}
			]
		}
	]

func setup_ui():
	# Configurar la interfaz inicial
	result_panel.visible = false
	# Conectar botón solo una vez al inicio
	if not next_button.pressed.is_connected(_on_next_button_pressed):
		next_button.pressed.connect(_on_next_button_pressed)

func clear_choices_container():
	# Eliminar botones existentes
	for child in choices_container.get_children():
		if child is Button:
			child.queue_free()
	
	# Esperar un frame para que se complete la eliminación
	await get_tree().process_frame

func start_game():
	current_scenario_index = 0
	score = 0
	game_finished = false
	
	# Resetear modulate del panel de resultado
	result_panel.modulate = Color.WHITE
	
	show_scenario()

func show_scenario():
	if current_scenario_index >= scenarios.size():
		show_final_results()
		return
	
	# Mostrar panel de escenario, ocultar resultado
	scenario_panel.visible = true
	result_panel.visible = false
	
	var scenario = scenarios[current_scenario_index]
	
	# Configurar texto del escenario
	scenario_label.text = scenario.text
	
	# Configurar imagen si existe
	load_scenario_image(scenario)
	
	# Crear opciones de elección
	await create_choice_buttons(scenario)

func load_scenario_image(scenario: Dictionary):
	if scenario.has("image_path") and scenario.image_path != "":
		if ResourceLoader.exists(scenario.image_path):
			var texture = load(scenario.image_path)
			if texture:
				scenario_image.texture = texture
				scenario_image.visible = true
			else:
				scenario_image.visible = false
				print("Error al cargar imagen: ", scenario.image_path)
		else:
			scenario_image.visible = false
			print("Imagen no encontrada: ", scenario.image_path)
	else:
		scenario_image.visible = false

func create_choice_buttons(scenario: Dictionary):
	# Limpiar opciones anteriores
	await clear_choices_container()
	
	# Crear botones para las opciones
	for i in range(scenario.choices.size()):
		var choice = scenario.choices[i]
		var button = Button.new()
		button.text = choice.text
		button.custom_minimum_size.y = 50
		button.clip_contents = true
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		
		# Conectar la señal con el índice de la opción
		button.pressed.connect(_on_choice_selected.bind(i))
		
		choices_container.add_child(button)

func _on_choice_selected(choice_index: int):
	var scenario = scenarios[current_scenario_index]
	var selected_choice = scenario.choices[choice_index]
	
	# Deshabilitar todos los botones para evitar clicks múltiples
	disable_choice_buttons()
	
	# Actualizar puntuación
	if selected_choice.is_positive:
		score += 1
	
	# Mostrar resultado
	show_result(selected_choice)

func disable_choice_buttons():
	for child in choices_container.get_children():
		if child is Button:
			child.disabled = true

func show_result(choice_data: Dictionary):
	# Ocultar panel de escenario, mostrar resultado
	scenario_panel.visible = false
	result_panel.visible = true
	
	# Configurar texto del resultado
	result_label.text = choice_data.result
	
	# Configurar imagen del resultado si existe
	load_result_image(choice_data)
	
	# Cambiar apariencia según si la elección fue positiva o negativa
	style_result_panel(choice_data.is_positive)

func load_result_image(choice_data: Dictionary):
	if choice_data.has("result_image") and choice_data.result_image != "":
		if ResourceLoader.exists(choice_data.result_image):
			var texture = load(choice_data.result_image)
			if texture:
				result_image.texture = texture
				result_image.visible = true
			else:
				result_image.visible = false
				print("Error al cargar imagen de resultado: ", choice_data.result_image)
		else:
			result_image.visible = false
			print("Imagen de resultado no encontrada: ", choice_data.result_image)
	else:
		result_image.visible = false

func style_result_panel(is_positive: bool):
	if is_positive:
		result_panel.modulate = Color(0.7, 1.0, 0.7, 1.0)  # Verde claro
		next_button.text = "¡Bien hecho! Continuar"
	else:
		result_panel.modulate = Color(1.0, 0.7, 0.7, 1.0)  # Rojo claro
		next_button.text = "Inténtalo mejor. Continuar"

func _on_next_button_pressed():
	if game_finished:
		# Reiniciar el juego
		start_game()
	else:
		# Continuar al siguiente escenario
		current_scenario_index += 1
		show_scenario()

func show_final_results():
	game_finished = true
	scenario_panel.visible = false
	result_panel.visible = true
	
	var percentage = float(score) / float(scenarios.size()) * 100
	var final_message = create_final_message(percentage)
	
	result_label.text = final_message
	result_image.visible = false
	next_button.text = "🎉 ¡Jugar de nuevo! 🎉"

func create_final_message(percentage: float) -> String:
	var final_message = ""
	
	if percentage >= 80:
		final_message = "🌟 ¡EXCELENTE! 🌟\n\nHas demostrado gran sabiduría y valores positivos. Eres un ejemplo de buenas decisiones y empatía.\n\n🏆 Puntuación Final: %d/%d (%.0f%%)\n\n¡Felicidades por completar el desafío con tanto éxito!" % [score, scenarios.size(), percentage]
		result_panel.modulate = Color(1.0, 0.84, 0.0, 1.0)  # Dorado
	elif percentage >= 60:
		final_message = "👍 ¡BIEN HECHO! 👍\n\nTienes buenas intenciones y muestras valores positivos. Con un poco más de reflexión puedes ser aún mejor.\n\n📊 Puntuación Final: %d/%d (%.0f%%)\n\n¡Felicidades por completar el desafío!" % [score, scenarios.size(), percentage]
		result_panel.modulate = Color(0.7, 1.0, 0.7, 1.0)  # Verde claro
	else:
		final_message = "🤔 ¡PUEDES MEJORAR! 🤔\n\nEs importante reflexionar más sobre nuestras decisiones y cómo afectan a otros. ¡Inténtalo de nuevo!\n\n📈 Puntuación Final: %d/%d (%.0f%%)\n\n¡Gracias por completar el desafío!" % [score, scenarios.size(), percentage]
		result_panel.modulate = Color(1.0, 0.65, 0.0, 1.0)  # Naranja
	
	return final_message
