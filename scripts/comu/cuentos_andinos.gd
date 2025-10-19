extends Control

# Referencias a los nodos
@onready var title_label: Label = $UI/Panel/VBoxContainer/HeaderContainer/title_label
@onready var language_button: Button = $UI/Panel/VBoxContainer/HeaderContainer/LanguageButton
@onready var story_title: Label = $UI/Panel/VBoxContainer/StoryContainer/StoryTitle
@onready var story_text: RichTextLabel = $UI/Panel/VBoxContainer/StoryContainer/StoryText
@onready var story_image: Sprite2D = $UI/Panel/VBoxContainer/StoryContainer/StoryImage

@onready var question_label: Label = $UI/Panel/VBoxContainer/QuestionContainer/QuestionLabel
@onready var answer_a: Button = $UI/Panel/VBoxContainer/QuestionContainer/AnswersContainer/AnswerA
@onready var answer_b: Button = $UI/Panel/VBoxContainer/QuestionContainer/AnswersContainer/AnswerB
@onready var answer_c: Button = $UI/Panel/VBoxContainer/QuestionContainer/AnswersContainer/AnswerC
@onready var feedback_label: Label = $UI/Panel/VBoxContainer/QuestionContainer/FeedbackLabel
@onready var prev_button: Button = $UI/Panel/VBoxContainer/NavigationContainer/PrevButton
@onready var next_button: Button = $UI/Panel/VBoxContainer/NavigationContainer/NextButton
@onready var score_label: Label = $UI/Panel/VBoxContainer/NavigationContainer/ScoreLabel
@onready var game_over_panel: Panel = $UI/GameOverPanel
@onready var final_score: Label = $UI/GameOverPanel/GameOverContainer/FinalScore
@onready var restart_button: Button = $UI/GameOverPanel/GameOverContainer/RestartButton
@onready var exit_button: Button = $ExitButton

# Variables del juego
var current_story = 0
var score = 0
var answered = false
var current_language = "español"  # "español" o "quechua"

# Variables para animaciones
var tween: Tween
var color_timer: Timer
var current_bg_color: Color = Color(0.2, 0.7, 1.0, 0.8)  # Azul cielo inicial
var color_cycle = 0

# Colores dinámicos para fondos
var background_colors = [
	Color(0.2, 0.7, 1.0, 0.8),    # Azul cielo
	Color(0.9, 0.6, 0.2, 0.8),    # Naranja atardecer
	Color(0.3, 0.8, 0.4, 0.8),    # Verde montaña
	Color(0.8, 0.3, 0.7, 0.8),    # Rosa amanecer
	Color(0.6, 0.4, 0.9, 0.8)     # Púrpura místico
]

# Datos de los cuentos andinos (bilingüe)
var stories = [
	{
		"title": {
			"español": "El Cóndor y la Pastorcita",
			"quechua": "Kuntur Michiq Warmamanta"
		},
		"text": {
			"español": "En las altas montañas de los Andes vivía una pastorcita llamada Sumac. Cada día llevaba sus llamas a pastar cerca del nevado. Un día, un gran cóndor bajó del cielo y le habló: 'Niña valiente, te he visto cuidar con amor a tus animales. Por tu bondad, te regalo esta pluma mágica que te protegerá siempre.' Sumac recibió la pluma dorada y desde entonces, ningún puma se acercó a sus llamas.",
			"quechua": "Uku urqukunapi Sumac sutiyuq michiq warma tiyakurqa. Sapa punchaw llamakunata michiq rirqa rit'i urqu qayllanman. Huk punchaw hatun kuntur hanaq pachaka hurqamurqa, paywan rimaspa: 'Mana manchaq warma, munakuywan uywaykikunata qhawarisqayki. Allin sonqoykiraykum kay layqa phuruta qosqayki, wiñaypaq amachanaykipaq.' Sumac quri phurata chaskirurqa, chaymantapacha mana ima pumapas llamankunaman asikurqachu."
		},
		"question": {
			"español": "¿Por qué el cóndor le regaló la pluma mágica a Sumac?",
			"quechua": "¿Imaraykutaq kuntur Sumacman layqa phurata qorqa?"
		},
		"answers": {
			"español": [
				"Porque era muy bonita",
				"Por su bondad al cuidar los animales",
				"Porque le tenía miedo"
			],
			"quechua": [
				"Ancha sumaq kasqanrayku",
				"Uywakunata allin qawarisqanrayku",
				"Manchakusqanrayku"
			]
		},
		"correct": 1,
		"image_path": "res://sprites/Images/condor.png",
		"color": Color(0.2, 0.7, 1.0, 0.8)  # Azul cielo
	},
	{
		"title": {
			"español": "El Zorro y el Cuy",
			"quechua": "Atuj Quwimanta"
		},
		"text": {
			"español": "En un pequeño pueblo de la sierra, un zorro astuto siempre trataba de atrapar al cuy del abuelo Tayta. El cuy era muy inteligente y cada vez que el zorro se acercaba, se escondía entre las piedras. Un día, el cuy le dijo al zorro: 'Si quieres ser mi amigo, deja de perseguirme y te enseñaré dónde hay maíz tierno.' El zorro aceptó y desde entonces fueron buenos amigos.",
			"quechua": "Huk uchuy llaqtapi yuyaysapa atuj sapa kuti tayta awkaq quwinta hap'iyta munarqa. Quwi ancha yuyaysapa karqa, atuj asikuptin rumikunapi pakakuq karqa. Huk punchaw quwi atujman nirqa: 'Masinay kaypta munanki chayqa, ama qatipaychu, maypichus llampu sara tarikun yachachikamusqayki.' Atuj kuskirurqa, chaymantapacha allin masikunam karqaku."
		},
		"question": {
			"español": "¿Cómo resolvió el cuy el problema con el zorro?",
			"quechua": "¿Imaynatataq quwi atujwan sasachakuyninpi allicharqa?"
		},
		"answers": {
			"español": [
				"Escapando para siempre",
				"Pidiéndole ayuda al abuelo",
				"Ofreciéndole amistad y comida"
			],
			"quechua": [
				"Wiñaypaq ayqespa",
				"Tayta awkapa yanapakuyninpi mañakuspa",
				"Masikay kaspa mikhuywan qospa"
			]
		},
		"correct": 2,
		"image_path": "res://sprites/Images/conejillo-de-indias.png",
		"color": Color(0.9, 0.6, 0.2, 0.8)  # Naranja tierra
	},
	{
		"title": {
			"español": "La Laguna Encantada",
			"quechua": "Layqa Qucha"
		},
		"text": {
			"español": "En lo alto de la cordillera había una laguna de aguas cristalinas. Los habitantes del pueblo contaban que en las noches de luna llena, una hermosa ñusta (princesa inca) aparecía bailando sobre las aguas. Un joven pastor la vio una noche y quedó maravillado por su belleza. La ñusta le sonrió y desapareció, dejando una flor de cantuta flotando en el agua como señal de buena suerte.",
			"quechua": "Cordillera patanpi ch'uya yakuyuq qucha kasqa. Llaqta runakunaqa niraqku hunt'a killapa tutankunapi sumaq ñusta yakupa hawanpi tususpa rikurispanqa. Huk wayna michiq huk tuta riqsirqa, sumaq kayninmanta musphaspam qhawarirqa. Ñusta asirikuspa chinkapurqa, allin suertepaq huk kantuta t'ikanta yakupi qhipaspa."
		},
		"question": {
			"español": "¿Cuándo aparecía la ñusta en la laguna?",
			"quechua": "¿Hayk'aqtaq ñusta quchapi rikuriq kasqa?"
		},
		"answers": {
			"español": [
				"Todas las noches",
				"En las noches de luna llena",
				"Solo en el día"
			],
			"quechua": [
				"Tukuy tutakunapi",
				"Hunt'a killapa tutankunapi",
				"P'unchayllapim"
			]
		},
		"correct": 1,
		"image_path": "res://sprites/Images/lago.png",
		"color": Color(0.3, 0.8, 0.4, 0.8)  # Verde agua
	},
	{
		"title": {
			"español": "El Picaflor y la Flor de Retama",
			"quechua": "Qinti Retama T'ikamanta"
		},
		"text": {
			"español": "Había una vez un pequeño picaflor que vivía en un árbol de retama amarilla. Cada mañana, el picaflor visitaba todas las flores del valle para recoger néctar. Pero su flor favorita era la retama de su casa, porque su abuela le había dicho que esas flores traían alegría al corazón. Un día, la retama se secó por la sequía. El picaflor lloró tanto que sus lágrimas revivieron la flor, llenándola de color dorado.",
			"quechua": "Ñaupa pacha huk uchuy qinti q'illu retama sachapiqa tiyaq kasqa. Sapa paqarin qinti tukuy quebrada t'ikakunata watariq, misk'i yakuta huñunanpaq. Ichaqa aswan munasqan wasinpa retaman kasqa, mamamamanqa niraq kay t'ikakunaqa sonqoman kusikuyta apamusqanqa. Huk punchaw retama ch'akisqa chakana pisiyusqanrayku. Qinti ancha waqarqa, waynin yakukunawanmi t'ika musuqmanta kawsarirqa, q'illu llimp'ita hunt'aspa."
		},
		"question": {
			"español": "¿Qué revivió la flor de retama?",
			"quechua": "¿Imataq retama t'ikapi musuqmanta kawsarichirqa?"
		},
		"answers": {
			"español": [
				"La lluvia del cielo",
				"Las lágrimas del picaflor",
				"El agua del río"
			],
			"quechua": [
				"Hanaq pachapa parata",
				"Qintipa waqayninpa yakunkuna",
				"Mayupa yakun"
			]
		},
		"correct": 1,
		"image_path": "res://sprites/Images/colibri.png",
		"color": Color(0.8, 0.3, 0.7, 0.8)  # Rosa flor
	},
	{
		"title": {
			"español": "El Niño y el Apu",
			"quechua": "Erqe Apumanta"
		},
		"text": {
			"español": "Huayna era un niño que vivía al pie del cerro Apu Ausangate. Su familia era muy pobre, pero él siempre ayudaba a su mamá y respetaba la naturaleza. Una noche soñó que el Apu, el espíritu de la montaña, bajaba a visitarlo. 'Niño de buen corazón', le dijo el Apu, 'por tu respeto a la Pachamama, encontrarás una sorpresa junto al manantial.' Al despertar, Huayna corrió al manantial y encontró pepitas de oro que sacaron a su familia de la pobreza.",
			"quechua": "Huayna sutiyuq erqe Apu Ausangate urqu chupanpiqa tiyaq kasqa. Ayllu wakcha kasqa ichaqa payqa sapa kuti mamanta yanapaq, sallqakunatapas yupaychaq kasqa. Huk tuta musqurqa Apu, urquq animanqa, watukuq hamurqasqa. 'Allin sonqoyuq erqe', Apu nirqa, 'Pachamama yupaychasqaykimanta, pukukuq patapi huk aycha tarikunki.' Huayna rikhuspa pukukuq pataman phawayarqa, chaypi q'uri murukunata tarirqa, chaymi ayllu wakchaykunamanta lloqsichirqa."
		},
		"question": {
			"español": "¿Por qué el Apu ayudó a Huayna?",
			"quechua": "¿Imaraykutaq Apu Huaynata yanapakurqa?"
		},
		"answers": {
			"español": [
				"Porque era muy pobre",
				"Por su buen corazón y respeto a la naturaleza",
				"Porque se lo pidió en sueños"
			],
			"quechua": [
				"Ancha wakcha kasqanrayku",
				"Allin sonqoyuq, sallqata yupaychaq kasqanrayku",
				"Musquypi mañakusqanrayku"
			]
		},
		"correct": 1,
		"image_path": "res://sprites/Images/montana.png",
		"color": Color(0.6, 0.4, 0.9, 0.8)  # Púrpura místico
	}
]

# Textos de la interfaz
var ui_texts = {
	"title": {
		"español": "🌈 Ñawi - Lee y Comprende ✨",
		"quechua": "🌈 Ñawi - Ñawinchaspa Yachay ✨"
	},
	"language_button": {
		"español": "🌎 Cambiar a Quechua",
		"quechua": "🌎 Español simiman tikray"
	},
	"prev_button": {
		"español": "⬅️ Anterior",
		"quechua": "⬅️ Ñawpaq"
	},
	"next_button": {
		"español": "Siguiente ➡️",
		"quechua": "Qhipaman ➡️"
	},
	"score": {
		"español": "⭐ Puntaje:",
		"quechua": "⭐ Chanin:"
	},
	"correct": {
		"español": "¡Correcto! 🎉✨",
		"quechua": "¡Allinmi! 🎉✨"
	},
	"incorrect": {
		"español": "Incorrecto. La respuesta era:",
		"quechua": "Pantasqa. Kutichiymi karqa:"
	},
	"game_over_title": {
		"español": "¡Felicitaciones! 🏆",
		"quechua": "¡Kusikuychik! 🏆"
	},
	"excellent": {
		"español": "¡Excelente! 🌟 Eres un gran lector.",
		"quechua": "¡Allinmi! 🌟 Hatun ñawiqmi kanki."
	},
	"very_good": {
		"español": "¡Muy bien! 🎯 Sigue practicando.",
		"quechua": "¡Allinmi! 🎯 Yachakunaytam qatiy."
	},
	"good_try": {
		"español": "¡Buen intento! 💪 Puedes mejorar.",
		"quechua": "¡Allin ruwasqa! 💪 Aswan allinman atinki."
	},
	"final_score": {
		"español": "🏅 Puntaje final:",
		"quechua": "🏅 Tukuchisqa chanin:"
	},
	"restart": {
		"español": "🔄 Jugar de Nuevo",
		"quechua": "🔄 Musuqmanta Pukllay"
	}
}

func _ready():
	# Inicializar timer para cambio de colores
	color_timer = Timer.new()
	add_child(color_timer)
	color_timer.wait_time = 8.0  # Cambiar color cada 8 segundos
	color_timer.timeout.connect(_cycle_background_color)
	color_timer.start()
	
	# Inicializar tween para animaciones
	tween = create_tween()
	tween.set_loops()
	
	# Conectar señales de los botones
	answer_a.pressed.connect(_on_answer_selected.bind(0))
	answer_b.pressed.connect(_on_answer_selected.bind(1))
	answer_c.pressed.connect(_on_answer_selected.bind(2))
	prev_button.pressed.connect(_on_prev_pressed)
	next_button.pressed.connect(_on_next_pressed)
	restart_button.pressed.connect(_on_restart_pressed)
	language_button.pressed.connect(_on_language_changed)
	exit_button.pressed.connect(_on_exit_button_pressed)
	# Configurar UI inicial
	game_over_panel.visible = false
	_setup_ui_colors()
	_update_ui_language()
	_load_story()
	_update_navigation()
	_start_title_animation()
	
func _on_exit_button_pressed():
	var exit_tween = create_tween()
	exit_tween.tween_property(self, "modulate", Color.TRANSPARENT, 0.5)
	exit_tween.tween_callback(func(): get_tree().change_scene_to_file("res://scenes/Comu/comunicacion.tscn"))

func _setup_ui_colors():
	# Configurar colores iniciales para hacer la interfaz más atractiva
	if title_label:
		title_label.modulate = Color.WHITE
	
	# Hacer que los botones sean más coloridos
	_style_buttons()

func _style_buttons():
	# Añadir un poco de color a los botones de respuesta
	var button_colors = [
		Color(1.0, 0.8, 0.8),  # Rosa claro
		Color(0.8, 1.0, 0.8),  # Verde claro
		Color(0.8, 0.8, 1.0)   # Azul claro
	]
	
	var buttons = [answer_a, answer_b, answer_c]
	for i in range(buttons.size()):
		if buttons[i]:
			buttons[i].modulate = button_colors[i]

func _start_title_animation():
	# Animación sutil del título que pulsa suavemente
	if title_label:
		var pulse_tween = create_tween()
		pulse_tween.set_loops()
		pulse_tween.tween_property(title_label, "scale", Vector2(1.05, 1.05), 2.0)
		pulse_tween.tween_property(title_label, "scale", Vector2(1.0, 1.0), 2.0)

func _cycle_background_color():
	# Cambiar gradualmente el color de fondo
	color_cycle = (color_cycle + 1) % background_colors.size()
	current_bg_color = background_colors[color_cycle]
	
	# CORRECCIÓN: Verificar que el tween tenga propiedades para animar
	var bg_tween = create_tween()
	bg_tween.tween_property(self, "modulate", current_bg_color, 2.0)
	
func _update_background_color(color: Color):
	# Actualizar el color de fondo suavemente
	modulate = color

func _load_story():
	var story = stories[current_story]
	
	# Animación de entrada para el nuevo cuento
	_animate_story_transition()
	
	# Cargar contenido del cuento según idioma
	story_title.text = story["title"][current_language]
	story_text.text = story["text"][current_language]
	question_label.text = story["question"][current_language]
	
	# Configurar respuestas con animación
	var answers = story["answers"][current_language]
	answer_a.text = "A) " + answers[0]
	answer_b.text = "B) " + answers[1]
	answer_c.text = "C) " + answers[2]
	
	# Limpiar feedback y resetear estado
	feedback_label.text = ""
	answered = false
	_enable_answer_buttons(true)
	
	# Cargar imagen con animación
	if ResourceLoader.exists(story["image_path"]):
		story_image.texture = load(story["image_path"])
		_animate_image_entrance()
	else:
		story_image.texture = null
	
	# Cambiar color de tema según el cuento
	_change_theme_color(story["color"])

func _animate_story_transition():
	# Animación suave de transición entre cuentos
	if story_title and story_text:
		story_title.modulate.a = 0.0
		story_text.modulate.a = 0.0
		
		var fade_tween = create_tween()
		fade_tween.parallel().tween_property(story_title, "modulate:a", 1.0, 0.5)
		fade_tween.parallel().tween_property(story_text, "modulate:a", 1.0, 0.8)

func _animate_image_entrance():
	# Animación de entrada para la imagen
	if story_image:
		story_image.scale = Vector2(0.3, 0.8)
		story_image.modulate.a = 0.0
		
		var image_tween = create_tween()
		image_tween.parallel().tween_property(story_image, "scale", Vector2(0.2, 0.2), 0.6)
		image_tween.parallel().tween_property(story_image, "modulate:a", 1.0, 0.6)
		
		# Pequeña rotación para hacerla más dinámica
		image_tween.parallel().tween_property(story_image, "rotation", 0.05, 0.3)
		image_tween.tween_property(story_image, "rotation", 0.0, 0.3)

func _change_theme_color(color: Color):
	# Cambiar gradualmente el color del tema
	var theme_tween = create_tween()
	theme_tween.tween_method(_update_theme_color, modulate, color, 1.0)

func _update_theme_color(color: Color):
	modulate = color

func _update_ui_language():
	title_label.text = ui_texts["title"][current_language]
	language_button.text = ui_texts["language_button"][current_language]
	prev_button.text = ui_texts["prev_button"][current_language]
	next_button.text = ui_texts["next_button"][current_language]
	_update_score()
	
	# Animación al cambiar idioma
	_animate_language_change()

func _animate_language_change():
	# Pequeña animación al cambiar de idioma
	if language_button:
		var lang_tween = create_tween()
		lang_tween.tween_property(language_button, "scale", Vector2(1.1, 1.1), 0.1)
		lang_tween.tween_property(language_button, "scale", Vector2(1.0, 1.0), 0.1)

func _on_language_changed():
	if current_language == "español":
		current_language = "quechua"
	else:
		current_language = "español"
	
	_update_ui_language()
	_load_story()

func _on_answer_selected(answer_index: int):
	if answered:
		return
	
	answered = true
	var story = stories[current_story]
	
	# Animación de los botones
	_animate_button_selection(answer_index)
	
	if answer_index == story["correct"]:
		score += 1
		feedback_label.text = ui_texts["correct"][current_language]
		feedback_label.modulate = Color.GREEN
		_show_success_animation()
	else:
		var correct_answer = story["answers"][current_language][story["correct"]]
		feedback_label.text = ui_texts["incorrect"][current_language] + " " + correct_answer
		feedback_label.modulate = Color.ORANGE_RED
		_show_wrong_animation()
	
	_enable_answer_buttons(false)
	_update_score()

func _animate_button_selection(selected_index: int):
	# Animar el botón seleccionado
	var buttons = [answer_a, answer_b, answer_c]
	var selected_button = buttons[selected_index]
	
	if selected_button:
		var button_tween = create_tween()
		button_tween.tween_property(selected_button, "scale", Vector2(1.1, 1.1), 0.2)
		button_tween.tween_property(selected_button, "scale", Vector2(1.0, 1.0), 0.2)

func _show_success_animation():
	# Animación de éxito con partículas visuales simuladas
	_create_success_effect()

func _show_wrong_animation():
	# Animación sutil para respuesta incorrecta
	if feedback_label:
		var shake_tween = create_tween()
		var original_pos = feedback_label.position
		shake_tween.tween_property(feedback_label, "position", original_pos + Vector2(5, 0), 0.1)
		shake_tween.tween_property(feedback_label, "position", original_pos - Vector2(5, 0), 0.1)
		shake_tween.tween_property(feedback_label, "position", original_pos, 0.1)

func _create_success_effect():
	# Simular efecto de confeti con el score label
	if score_label:
		var celebration_tween = create_tween()
		celebration_tween.tween_property(score_label, "scale", Vector2(1.3, 1.3), 0.3)
		celebration_tween.tween_property(score_label, "scale", Vector2(1.0, 1.0), 0.3)
		
		# Cambiar temporalmente el color
		var original_color = score_label.modulate
		celebration_tween.parallel().tween_property(score_label, "modulate", Color.GOLD, 0.3)
		celebration_tween.tween_property(score_label, "modulate", original_color, 0.3)

func _enable_answer_buttons(enabled: bool):
	answer_a.disabled = not enabled
	answer_b.disabled = not enabled
	answer_c.disabled = not enabled
	
	# Efecto visual cuando se deshabilitan
	if not enabled:
		var buttons = [answer_a, answer_b, answer_c]
		for button in buttons:
			if button:
				var disable_tween = create_tween()
				disable_tween.tween_property(button, "modulate:a", 0.6, 0.3)

func _update_score():
	score_label.text = ui_texts["score"][current_language] + " " + str(score) + "/5"

func _update_navigation():
	prev_button.disabled = current_story == 0
	next_button.disabled = current_story == stories.size() - 1
	
	# Efecto visual para botones deshabilitados
	prev_button.modulate.a = 1.0 if not prev_button.disabled else 0.5
	next_button.modulate.a = 1.0 if not next_button.disabled else 0.5

func _on_prev_pressed():
	if current_story > 0:
		_animate_navigation_transition()
		current_story -= 1
		_load_story()
		_update_navigation()

func _on_next_pressed():
	if current_story < stories.size() - 1:
		_animate_navigation_transition()
		current_story += 1
		_load_story()
		_update_navigation()
	else:
		_show_game_over()

func _animate_navigation_transition():
	# Animación suave al cambiar de cuento
	var nav_tween = create_tween()
	nav_tween.tween_property(self, "modulate:a", 0.8, 0.2)
	nav_tween.tween_property(self, "modulate:a", 1.0, 0.2)

func _show_game_over():
	game_over_panel.visible = true
	var percentage = (score * 100) / stories.size()
	var message = ""
	
	if percentage >= 80:
		message = ui_texts["excellent"][current_language]
	elif percentage >= 60:
		message = ui_texts["very_good"][current_language]
	else:
		message = ui_texts["good_try"][current_language]
	
	final_score.text = message + "\n" + ui_texts["final_score"][current_language] + " " + str(score) + "/5"
	restart_button.text = ui_texts["restart"][current_language]
	
	# Animación de entrada del panel final
	_animate_game_over_panel()

func _animate_game_over_panel():
	# Animación espectacular para el final del juego
	if game_over_panel:
		game_over_panel.scale = Vector2(0.5, 0.5)
		game_over_panel.modulate.a = 0.0
		
		var final_tween = create_tween()
		final_tween.parallel().tween_property(game_over_panel, "scale", Vector2(1.0, 1.0), 0.8)
		final_tween.parallel().tween_property(game_over_panel, "modulate:a", 1.0, 0.8)
		
		# Efecto de celebración con el botón de reinicio
		final_tween.tween_callback(_celebrate_final_score)

func _celebrate_final_score():
	# Animación de celebración para el puntaje final
	if final_score and restart_button:
		var celebrate_tween = create_tween()
		celebrate_tween.set_loops(3)
		celebrate_tween.tween_property(final_score, "scale", Vector2(1.1, 1.1), 0.5)
		celebrate_tween.tween_property(final_score, "scale", Vector2(1.0, 1.0), 0.5)
		
		# Hacer que el botón de reinicio sea más llamativo
		var restart_tween = create_tween()
		restart_tween.tween_property(restart_button, "modulate", Color.LIGHT_GREEN, 1.0)

func _on_restart_pressed():
	# Animación de salida antes de reiniciar
	var restart_tween = create_tween()
	restart_tween.tween_property(game_over_panel, "scale", Vector2(0.5, 0.5), 0.3)
	restart_tween.tween_property(game_over_panel, "modulate:a", 0.0, 0.3)
	restart_tween.tween_callback(_complete_restart)

func _complete_restart():
	current_story = 0
	score = 0
	game_over_panel.visible = false
	
	# Resetear colores y escalas
	modulate = Color.WHITE
	if final_score:
		final_score.scale = Vector2(1.0, 1.0)
	if restart_button:
		restart_button.modulate = Color.WHITE
	
	_update_ui_language()
	_load_story()
	_update_navigation()
	_update_score()
	
	# Animación de entrada al reiniciar
	var welcome_tween = create_tween()
	welcome_tween.tween_property(self, "scale", Vector2(0.9, 0.9), 0.2)
	welcome_tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.3)

# Función adicional para crear efectos de partículas simples
func _create_simple_particles(position: Vector2, color: Color):
	# Simular partículas con labels temporales
	for i in range(5):
		var particle = Label.new()
		particle.text = "✨"
		particle.modulate = color
		particle.position = position + Vector2(randf_range(-20, 20), randf_range(-20, 20))
		add_child(particle)
		
		var particle_tween = create_tween()
		particle_tween.parallel().tween_property(particle, "position", 
			particle.position + Vector2(randf_range(-50, 50), -100), 2.0)
		particle_tween.parallel().tween_property(particle, "modulate:a", 0.0, 2.0)
		particle_tween.tween_callback(particle.queue_free)

# Función para efectos de sonido visual (sin audio real)
func _visual_sound_effect(text: String, position: Vector2):
	var sound_label = Label.new()
	sound_label.text = text
	sound_label.position = position
	sound_label.modulate = Color.YELLOW
	add_child(sound_label)
	
	var sound_tween = create_tween()
	sound_tween.parallel().tween_property(sound_label, "position", position + Vector2(0, -30), 1.0)
	sound_tween.parallel().tween_property(sound_label, "modulate:a", 0.0, 1.0)
	sound_tween.tween_callback(sound_label.queue_free)

# Función para hacer que los botones tengan un efecto hover visual
func _setup_button_hover_effects():
	var buttons = [answer_a, answer_b, answer_c, prev_button, next_button, language_button, restart_button]
	
	for button in buttons:
		if button:
			# Conectar señales de mouse para efectos hover
			button.mouse_entered.connect(_on_button_hover.bind(button))
			button.mouse_exited.connect(_on_button_unhover.bind(button))

func _on_button_hover(button: Button):
	# Efecto cuando el mouse está sobre el botón
	var hover_tween = create_tween()
	hover_tween.tween_property(button, "scale", Vector2(1.05, 1.05), 0.1)

func _on_button_unhover(button: Button):
	# Efecto cuando el mouse sale del botón
	var unhover_tween = create_tween()
	unhover_tween.tween_property(button, "scale", Vector2(1.0, 1.0), 0.1)

# Función para añadir efectos de respiración a elementos importantes
func _add_breathing_effect(node: Node, scale_factor: float = 0.02):
	if node:
		var breathe_tween = create_tween()
		breathe_tween.set_loops()
		breathe_tween.tween_property(node, "scale", 
			Vector2(1.0 + scale_factor, 1.0 + scale_factor), 3.0)
		breathe_tween.tween_property(node, "scale", Vector2(1.0, 1.0), 3.0)

# Función para efectos especiales según el tipo de cuento
func _apply_story_special_effects():
	var _story = stories[current_story]
	
	# Efectos especiales según el cuento actual
	match current_story:
		0:  # Cóndor y Pastorcita
			_visual_sound_effect("🦅", Vector2(100, 50))
		1:  # Zorro y Cuy
			_visual_sound_effect("🦊", Vector2(150, 50))
		2:  # Laguna Encantada
			_visual_sound_effect("🌙", Vector2(200, 50))
		3:  # Picaflor y Retama
			_visual_sound_effect("🌸", Vector2(120, 50))
		4:  # Niño y Apu
			_visual_sound_effect("⛰️", Vector2(180, 50))

# Función mejorada de setup inicial
func _enhanced_setup():
	_setup_button_hover_effects()
	_add_breathing_effect(score_label, 0.01)
	
	# Añadir efectos especiales al cargar cada cuento
	_apply_story_special_effects()
