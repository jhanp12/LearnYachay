extends Control

# Referencias a nodos
@onready var grid_container: GridContainer = $VBoxContainer/GameArea/GridContainer
@onready var score_label: Label = $VBoxContainer/HUD/ScoreContainer/ScoreLabel
@onready var time_label: Label = $VBoxContainer/HUD/ScoreContainer/TimeLabel
@onready var restart_button: Button = $VBoxContainer/HUD/ButtonsContainer/RestartButton
@onready var hint_button: Button = $VBoxContainer/HUD/ButtonsContainer/HintButton
@onready var info_panel: Panel = $InfoPanel
@onready var info_text: RichTextLabel = $InfoPanel/VBoxContainer/InfoText
@onready var close_info_button: Button = $InfoPanel/VBoxContainer/close_info_button
@onready var game_complete_panel: Panel = $GameCompletePanel
@onready var final_score_label: Label = $GameCompletePanel/VBoxContainer/FinalScoreLabel
@onready var play_again_button: Button = $GameCompletePanel/VBoxContainer/PlayAgainButton
@onready var exit_button: Button = $ExitButton

# Datos del juego
var cultural_data = {
	"tupac_amaru": {
		"personaje": "Túpac Amaru II",
		"relacionado": "Rebelión Anticolonial",
		"region": "Cuzco",
		"descripcion": "José Gabriel Condorcanqui, conocido como Túpac Amaru II, lideró la mayor rebelión anticolonial en el Perú del siglo XVIII. Su levantamiento en 1780 buscaba la liberación de los pueblos indígenas del yugo colonial español.",
		"imagen_personaje": "res://sprites/Images/Comu/tupac-amaru.jpg",
		"imagen_relacionado": "res://sprites/Images/Comu/rebelion_colonial.jpg",
		"color": Color.ORANGE_RED
	},
	"arguedas": {
		"personaje": "José María Arguedas",
		"relacionado": "Literatura Andina",
		"region": "Andahuaylas",
		"descripcion": "Escritor y antropólogo peruano, considerado uno de los más destacados narradores del indigenismo. Sus obras como 'Los ríos profundos' retratan la cultura andina con profundo conocimiento y sensibilidad.",
		"imagen_personaje": "res://sprites/Images/Comu/arguedas.jpg",
		"imagen_relacionado": "res://sprites/Images/Comu/literatura_andina.jpg",
		"color": Color.FOREST_GREEN
	},
	"marinera": {
		"personaje": "Marinera Norteña",
		"relacionado": "Danza Costeña",
		"region": "Costa Norte",
		"descripcion": "Danza tradicional peruana que representa el cortejo amoroso. La marinera norteña, especialmente de Trujillo, es elegante y llena de gracia, declarada Patrimonio Cultural de la Nación.",
		"imagen_personaje": "res://sprites/Images/Comu/marinera_bailarines.jpg",
		"imagen_relacionado": "res://sprites/Images/Comu/costa_norte.jpg",
		"color": Color.HOT_PINK
	},
	"tijeras": {
		"personaje": "Danza de Tijeras",
		"relacionado": "Tradición Ayacuchana",
		"region": "Ayacucho",
		"descripcion": "Danza ritual andina donde los danzantes realizan acrobacias al ritmo del violín y arpa, portando tijeras metálicas. Representa la conexión espiritual con los apus (montañas sagradas).",
		"imagen_personaje": "res://sprites/Images/Comu/danza_tijeras.jpg",
		"imagen_relacionado": "res://sprites/Images/Comu/ayacucho_tradicion.jpg",
		"color": Color.ROYAL_BLUE
	},
	"cajita_ritmos": {
		"personaje": "Cajón Peruano",
		"relacionado": "Música Afroperuana",
		"region": "Lima",
		"descripcion": "Instrumento de percusión creado por la comunidad afroperuana. El cajón es fundamental en géneros como el festejo, la zamacueca y el landó, siendo símbolo de resistencia cultural.",
		"imagen_personaje": "res://sprites/Images/Comu/cajon_peruano.jpg",
		"imagen_relacionado": "res://sprites/Images/Comu/musica_afroperuana.jpg",
		"color": Color.DARK_GOLDENROD
	},
	"inca_garcilaso": {
		"personaje": "Inca Garcilaso de la Vega",
		"relacionado": "Comentarios Reales",
		"region": "Cuzco",
		"descripcion": "Cronista mestizo del siglo XVI-XVII, hijo de conquistador español y princesa inca. Sus 'Comentarios Reales' son fundamentales para entender la historia y cultura incaica desde una perspectiva mestiza.",
		"imagen_personaje": "res://sprites/Images/Comu/inca_garcilaso.jpg",
		"imagen_relacionado": "res://sprites/Images/Comu/comentarios_reales.jpg",
		"color": Color.MEDIUM_PURPLE
	}
}

# Variables del juego
var cards: Array = []
var flipped_cards: Array = []
var matched_pairs: Array = []
var score: int = 0
var time_elapsed: float = 0.0
var game_started: bool = false
var game_complete: bool = false
var hints_used: int = 0

# Variables para efectos visuales
var rainbow_colors: Array = [
	Color.RED, Color.ORANGE, Color.YELLOW, Color.GREEN, 
	Color.CYAN, Color.BLUE, Color.MAGENTA, Color.PINK
]
var color_index: int = 0

# Escena de carta
var card_scene = preload("res://scenes/Personal social/card.tscn")

func _ready():
	setup_ui()
	setup_game()
	connect_signals()
	animate_entrance()
	exit_button.pressed.connect(_on_exit_button_pressed)

func _on_exit_button_pressed():
	var exit_tween = create_tween()
	exit_tween.tween_property(self, "modulate", Color.TRANSPARENT, 0.5)
	exit_tween.tween_callback(func(): get_tree().change_scene_to_file("res://scenes/Personal social/ps.tscn"))

func setup_ui():
	# Configurar el GridContainer para mostrar las cartas en una cuadrícula
	grid_container.columns = 4
	
	# Ocultar paneles inicialmente con efecto de transparencia
	info_panel.visible = false
	game_complete_panel.visible = false
	info_panel.modulate = Color(1, 1, 1, 0)
	game_complete_panel.modulate = Color(1, 1, 1, 0)
	
	# Hacer los botones más coloridos
	style_button(restart_button, Color.LIME_GREEN)
	style_button(hint_button, Color.LIGHT_BLUE)
	style_button(close_info_button, Color.ORANGE)
	style_button(play_again_button, Color.GOLD)
	
	# Estilo colorido para las etiquetas
	style_label(score_label, Color.PURPLE)
	style_label(time_label, Color.DARK_BLUE)

func style_button(button: Button, color: Color):
	# Crear un StyleBox colorido para el botón
	var style_box = StyleBoxFlat.new()
	style_box.bg_color = color
	style_box.corner_radius_top_left = 15
	style_box.corner_radius_top_right = 15
	style_box.corner_radius_bottom_left = 15
	style_box.corner_radius_bottom_right = 15
	style_box.border_width_left = 3
	style_box.border_width_right = 3
	style_box.border_width_top = 3
	style_box.border_width_bottom = 3
	style_box.border_color = Color.WHITE
	
	button.add_theme_stylebox_override("normal", style_box)
	
	# Efecto hover
	var hover_style = style_box.duplicate()
	hover_style.bg_color = color.lightened(0.2)
	button.add_theme_stylebox_override("hover", hover_style)
	
	# Efecto pressed
	var pressed_style = style_box.duplicate()
	pressed_style.bg_color = color.darkened(0.2)
	button.add_theme_stylebox_override("pressed", pressed_style)

func style_label(label: Label, color: Color):
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", 24)

func animate_entrance():
	# Animación de entrada suave para el UI
	var ui_elements = [score_label, time_label, restart_button, hint_button]
	
	for i in range(ui_elements.size()):
		var element = ui_elements[i]
		element.modulate = Color(1, 1, 1, 0)
		element.scale = Vector2(0.5, 0.5)
		
		# Usar timer en lugar de tween_delay
		await get_tree().create_timer(i * 0.1).timeout
		var element_tween = create_tween()
		element_tween.parallel().tween_property(element, "modulate", Color.WHITE, 0.5)
		element_tween.parallel().tween_property(element, "scale", Vector2.ONE, 0.5)

func connect_signals():
	restart_button.pressed.connect(_on_restart_pressed)
	hint_button.pressed.connect(_on_hint_pressed)
	close_info_button.pressed.connect(_on_close_info_pressed)
	play_again_button.pressed.connect(_on_restart_pressed)
	
	# Efectos de sonido visual al hacer hover en botones
	restart_button.mouse_entered.connect(func(): animate_button_hover(restart_button))
	hint_button.mouse_entered.connect(func(): animate_button_hover(hint_button))
	close_info_button.mouse_entered.connect(func(): animate_button_hover(close_info_button))
	play_again_button.mouse_entered.connect(func(): animate_button_hover(play_again_button))

func animate_button_hover(button: Button):
	var hover_tween = create_tween()
	hover_tween.tween_property(button, "scale", Vector2(1.1, 1.1), 0.1)
	hover_tween.tween_property(button, "scale", Vector2.ONE, 0.1)

func setup_game():
	clear_grid()
	create_cards()
	shuffle_cards()
	place_cards_in_grid()
	reset_game_state()
	animate_cards_entrance()

func clear_grid():
	for child in grid_container.get_children():
		child.queue_free()
	cards.clear()

func create_cards():
	# Crear pares de cartas para cada elemento cultural
	for key in cultural_data.keys():
		var data = cultural_data[key]
		
		# Carta del personaje/elemento principal
		var card1 = card_scene.instantiate()
		card1.setup_card(key + "_personaje", data.imagen_personaje, data.personaje, "personaje")
		card1.modulate = data.color.lightened(0.3)  # Aplicar color temático
		cards.append(card1)
		
		# Carta del elemento relacionado
		var card2 = card_scene.instantiate()
		card2.setup_card(key + "_relacionado", data.imagen_relacionado, data.relacionado, "relacionado")
		card2.modulate = data.color.lightened(0.3)  # Aplicar color temático
		cards.append(card2)

func shuffle_cards():
	# Algoritmo Fisher-Yates para mezclar cartas
	for i in range(cards.size() - 1, 0, -1):
		var j = randi() % (i + 1)
		var temp = cards[i]
		cards[i] = cards[j]
		cards[j] = temp

func place_cards_in_grid():
	for card in cards:
		grid_container.add_child(card)
		card.card_clicked.connect(_on_card_clicked)

func animate_cards_entrance():
	# Animación de entrada en cascada para las cartas
	for i in range(cards.size()):
		var card = cards[i]
		card.scale = Vector2.ZERO
		card.rotation = randf() * PI * 2
		
		await get_tree().create_timer(i * 0.02).timeout
		var card_tween = create_tween()
		card_tween.parallel().tween_property(card, "scale", Vector2.ONE, 0.3)
		card_tween.parallel().tween_property(card, "rotation", 0.0, 0.3)
		card_tween.tween_callback(func(): add_bounce_effect(card))

func add_bounce_effect(card):
	var bounce_tween = create_tween()
	bounce_tween.tween_property(card, "scale", Vector2(1.1, 1.1), 0.1)
	bounce_tween.tween_property(card, "scale", Vector2.ONE, 0.1)

func reset_game_state():
	flipped_cards.clear()
	matched_pairs.clear()
	score = 0
	time_elapsed = 0.0
	game_started = false
	game_complete = false
	hints_used = 0
	update_ui()

func _process(delta):
	if game_started and not game_complete:
		time_elapsed += delta
		update_ui()
		animate_score_rainbow()

func animate_score_rainbow():
	# Efecto arcoíris sutil en la puntuación
	if int(time_elapsed) % 2 == 0:
		color_index = (color_index + 1) % rainbow_colors.size()
		var rainbow_tween = create_tween()
		rainbow_tween.tween_property(score_label, "modulate", rainbow_colors[color_index], 0.5)

func update_ui():
	score_label.text = "🌟 Puntos: " + str(score)
	var minutes = int(time_elapsed / 60)
	var seconds = int(time_elapsed) % 60
	time_label.text = "⏰ Tiempo: %02d:%02d" % [minutes, seconds]

func _on_card_clicked(card):
	if not game_started:
		game_started = true
		show_start_celebration()
	
	if flipped_cards.size() >= 2:
		return
	
	if card in flipped_cards:
		return
	
	if card.card_id in matched_pairs:
		return
	
	# Efecto visual al clickear carta
	animate_card_click(card)
	card.flip_card()
	flipped_cards.append(card)
	
	if flipped_cards.size() == 2:
		check_match()

func show_start_celebration():
	# Pequeña celebración al comenzar
	var celebration_tween = create_tween()
	celebration_tween.tween_property(self, "modulate", Color.YELLOW.lightened(0.8), 0.2)
	celebration_tween.tween_property(self, "modulate", Color.WHITE, 0.2)

func animate_card_click(card):
	var click_tween = create_tween()
	click_tween.tween_property(card, "scale", Vector2(0.9, 0.9), 0.05)
	click_tween.tween_property(card, "scale", Vector2.ONE, 0.05)

func check_match():
	var card1 = flipped_cards[0]
	var card2 = flipped_cards[1]
	
	# Extraer la clave base del ID de la carta
	var key1 = card1.card_id.replace("_personaje", "").replace("_relacionado", "")
	var key2 = card2.card_id.replace("_personaje", "").replace("_relacionado", "")
	
	if key1 == key2 and card1.card_type != card2.card_type:
		# ¡Match encontrado!
		await get_tree().create_timer(0.5).timeout
		animate_match_success(card1, card2)
		match_found(card1, card2, key1)
	else:
		# No hay match
		animate_match_fail(card1, card2)
		await get_tree().create_timer(1.0).timeout
		card1.flip_back()
		card2.flip_back()
	
	flipped_cards.clear()

func animate_match_success(card1, card2):
	# Animación de éxito - las cartas brillan y crecen
	var success_color = Color.GOLD
	
	var success_tween1 = create_tween()
	var success_tween2 = create_tween()
	
	# Card 1 animation
	success_tween1.parallel().tween_property(card1, "modulate", success_color, 0.2)
	success_tween1.parallel().tween_property(card1, "scale", Vector2(1.2, 1.2), 0.2)
	success_tween1.tween_property(card1, "scale", Vector2.ONE, 0.2)
	
	# Card 2 animation
	success_tween2.parallel().tween_property(card2, "modulate", success_color, 0.2)
	success_tween2.parallel().tween_property(card2, "scale", Vector2(1.2, 1.2), 0.2)
	success_tween2.tween_property(card2, "scale", Vector2.ONE, 0.2)
	
	# Efecto de puntuación flotante
	animate_score_popup()

func animate_score_popup():
	# Crear un efecto visual de puntuación que sube
	var score_popup = Label.new()
	score_popup.text = "+50! 🎉"
	score_popup.add_theme_font_size_override("font_size", 32)
	score_popup.add_theme_color_override("font_color", Color.GOLD)
	score_popup.position = score_label.position + Vector2(100, 0)
	add_child(score_popup)
	
	var popup_tween = create_tween()
	popup_tween.parallel().tween_property(score_popup, "position", score_popup.position + Vector2(0, -50), 1.0)
	popup_tween.parallel().tween_property(score_popup, "modulate", Color.TRANSPARENT, 1.0)
	popup_tween.tween_callback(func(): score_popup.queue_free())

func animate_match_fail(card1, card2):
	# Animación de fallo - las cartas tiemblan
	var fail_tween1 = create_tween()
	var fail_tween2 = create_tween()
	
	# Efecto de temblor
	var original_pos1 = card1.position
	var original_pos2 = card2.position
	
	for i in range(3):
		fail_tween1.tween_property(card1, "position", original_pos1 + Vector2(randf_range(-5, 5), 0), 0.05)
		fail_tween2.tween_property(card2, "position", original_pos2 + Vector2(randf_range(-5, 5), 0), 0.05)
	
	fail_tween1.tween_property(card1, "position", original_pos1, 0.1)
	fail_tween2.tween_property(card2, "position", original_pos2, 0.1)

func match_found(card1, card2, cultural_key):
	matched_pairs.append(card1.card_id)
	matched_pairs.append(card2.card_id)
	
	# Calcular puntos (más puntos por menos tiempo y menos pistas)
	var time_bonus = max(0, 100 - int(time_elapsed))
	var hint_penalty = hints_used * 10
	var pair_points = max(50, 100 + time_bonus - hint_penalty)
	score += pair_points
	
	# Mostrar información cultural con animación
	show_cultural_info(cultural_key)
	
	# Verificar si el juego está completo
	if matched_pairs.size() == cards.size():
		game_complete = true
		await get_tree().create_timer(2.0).timeout
		show_game_complete()

func show_cultural_info(cultural_key):
	var data = cultural_data[cultural_key]
	var info_text_content = "[center][b]" + data.personaje + "[/b][/center]\n\n"
	info_text_content += "[b]Región:[/b] " + data.region + "\n\n"
	info_text_content += data.descripcion
	
	info_text.text = info_text_content
	
	# Animación de aparición del panel
	info_panel.visible = true
	info_panel.scale = Vector2(0.5, 0.5)
	info_panel.modulate = Color(1, 1, 1, 0)
	
	var info_tween = create_tween()
	info_tween.parallel().tween_property(info_panel, "scale", Vector2.ONE, 0.3)
	info_tween.parallel().tween_property(info_panel, "modulate", Color.WHITE, 0.3)
	
	# Auto-cerrar después de 4 segundos con animación
	await get_tree().create_timer(4.0).timeout
	if info_panel.visible:
		close_info_panel_animated()

func close_info_panel_animated():
	var close_tween = create_tween()
	close_tween.parallel().tween_property(info_panel, "scale", Vector2(0.5, 0.5), 0.2)
	close_tween.parallel().tween_property(info_panel, "modulate", Color(1, 1, 1, 0), 0.2)
	close_tween.tween_callback(func(): info_panel.visible = false)

func show_game_complete():
	var final_time_minutes = int(time_elapsed / 60)
	var final_time_seconds = int(time_elapsed) % 60
	
	final_score_label.text = "🎉 ¡FELICITACIONES! 🎉\n\n"
	final_score_label.text += "Puntuación Final: " + str(score) + "\n"
	final_score_label.text += "Tiempo: %02d:%02d\n" % [final_time_minutes, final_time_seconds]
	final_score_label.text += "✨ Pistas usadas: " + str(hints_used) + " ✨"
	
	# Animación de celebración final
	game_complete_panel.visible = true
	game_complete_panel.scale = Vector2.ZERO
	game_complete_panel.rotation = -PI/4
	
	var complete_tween = create_tween()
	complete_tween.parallel().tween_property(game_complete_panel, "scale", Vector2.ONE, 0.5)
	complete_tween.parallel().tween_property(game_complete_panel, "rotation", 0.0, 0.5)
	complete_tween.parallel().tween_property(game_complete_panel, "modulate", Color.WHITE, 0.5)
	
	# Efecto de celebración continua
	celebration_loop()

func celebration_loop():
	if not game_complete:
		return
		
	var celebration_tween = create_tween()
	celebration_tween.tween_property(game_complete_panel, "scale", Vector2(1.05, 1.05), 0.5)
	celebration_tween.tween_property(game_complete_panel, "scale", Vector2.ONE, 0.5)
	celebration_tween.tween_callback(celebration_loop)

func _on_restart_pressed():
	# Animación de reinicio
	var restart_tween = create_tween()
	restart_tween.parallel().tween_property(info_panel, "modulate", Color(1, 1, 1, 0), 0.2)
	restart_tween.parallel().tween_property(game_complete_panel, "modulate", Color(1, 1, 1, 0), 0.2)
	restart_tween.tween_callback(func(): 
		info_panel.visible = false
		game_complete_panel.visible = false
		setup_game()
	)

func _on_hint_pressed():
	if game_complete:
		return
	
	# Animación del botón de pista
	animate_button_special_effect(hint_button, Color.LIGHT_BLUE)
	
	# Encontrar una carta no emparejada y mostrar su pareja brevemente
	var unmatched_cards = []
	for card in cards:
		if not card.card_id in matched_pairs:
			unmatched_cards.append(card)
	
	if unmatched_cards.size() >= 2:
		hints_used += 1
		
		# Seleccionar una carta aleatoria no emparejada
		var random_card = unmatched_cards[randi() % unmatched_cards.size()]
		var key = random_card.card_id.replace("_personaje", "").replace("_relacionado", "")
		
		# Encontrar su pareja
		var partner_card = null
		for card in unmatched_cards:
			var card_key = card.card_id.replace("_personaje", "").replace("_relacionado", "")
			if card_key == key and card != random_card:
				partner_card = card
				break
		
		if partner_card:
			# Efecto especial de pista - bordes brillantes
			animate_hint_cards(random_card, partner_card)
			
			# Mostrar ambas cartas brevemente
			random_card.flip_card()
			partner_card.flip_card()
			
			await get_tree().create_timer(2.0).timeout
			
			random_card.flip_back()
			partner_card.flip_back()

func animate_button_special_effect(button: Button, color: Color):
	var effect_tween = create_tween()
	effect_tween.tween_property(button, "modulate", color, 0.1)
	effect_tween.tween_property(button, "modulate", Color.WHITE, 0.1)
	effect_tween.tween_property(button, "modulate", color, 0.1)
	effect_tween.tween_property(button, "modulate", Color.WHITE, 0.1)

func animate_hint_cards(card1, card2):
	# Efecto de brillo dorado para las cartas de pista
	var hint_color = Color.GOLD
	
	var hint_tween1 = create_tween()
	var hint_tween2 = create_tween()
	
	# Pulso dorado en las cartas
	for i in range(3):
		hint_tween1.tween_property(card1, "modulate", hint_color, 0.3)
		hint_tween1.tween_property(card1, "modulate", Color.WHITE, 0.3)
		hint_tween2.tween_property(card2, "modulate", hint_color, 0.3)
		hint_tween2.tween_property(card2, "modulate", Color.WHITE, 0.3)

func _on_close_info_pressed():
	close_info_panel_animated()
