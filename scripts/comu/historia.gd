extends Control

@onready var exit_button: Button = $ExitButton

# Estructura de las preguntas (ampliada con 5 nuevas)
var preguntas = [
	{
		"titulo": "🚌 El Viaje de María",
		"historia_incompleta": "María se levantó temprano. _____ desayunó rápidamente. Luego _____ el autobús. Finalmente _____ a la escuela.",
		"palabras_faltantes": ["Después", "tomó", "llegó"],
		"historia_completa": "María se levantó temprano. Después desayunó rápidamente. Luego tomó el autobús. Finalmente llegó a la escuela.",
		"opciones": ["Después", "tomó", "llegó", "corrió", "antes", "salió"],
		"color_tema": Color.DEEP_SKY_BLUE
	},
	{
		"titulo": "🍰 La Receta de la Abuela",
		"historia_incompleta": "_____ la abuela compró los ingredientes. Luego _____ la masa. Después horneó el pastel. _____ lo decoró con crema.",
		"palabras_faltantes": ["Primero", "preparó", "Finalmente"],
		"historia_completa": "Primero la abuela compró los ingredientes. Luego preparó la masa. Después horneó el pastel. Finalmente lo decoró con crema.",
		"opciones": ["Primero", "preparó", "Finalmente", "También", "mezcló", "Mientras"],
		"color_tema": Color.HOT_PINK
	},
	{
		"titulo": "🌧️ El Día de lluvia",
		"historia_incompleta": "Por la mañana _____ el sol. _____ comenzaron las nubes grises. Después _____ a llover fuerte.",
		"palabras_faltantes": ["brillaba", "Después", "empezó"],
		"historia_completa": "Por la mañana brillaba el sol. Después comenzaron las nubes grises. Después empezó a llover fuerte.",
		"opciones": ["brillaba", "Después", "empezó", "llovía", "Antes", "paró"],
		"color_tema": Color.CYAN
	},
	{
		"titulo": "🎂 La Fiesta de Cumpleaños",
		"historia_incompleta": "_____ decoramos la casa con globos. Luego _____ el pastel. Después llegaron los invitados. _____ cantamos feliz cumpleaños.",
		"palabras_faltantes": ["Primero", "preparamos", "Finalmente"],
		"historia_completa": "Primero decoramos la casa con globos. Luego preparamos el pastel. Después llegaron los invitados. Finalmente cantamos feliz cumpleaños.",
		"opciones": ["Primero", "preparamos", "Finalmente", "También", "compramos", "Mientras"],
		"color_tema": Color.ORANGE
	},
	{
		"titulo": "🌻 El Pequeño Jardinero",
		"historia_incompleta": "Juan _____ preparó la tierra. Luego _____ las semillas. Después las regó con agua. _____ crecieron hermosas flores.",
		"palabras_faltantes": ["primero", "plantó", "Finalmente"],
		"historia_completa": "Juan primero preparó la tierra. Luego plantó las semillas. Después las regó con agua. Finalmente crecieron hermosas flores.",
		"opciones": ["primero", "plantó", "Finalmente", "también", "cortó", "Mientras"],
		"color_tema": Color.LIME_GREEN
	},
	# 5 NUEVAS PREGUNTAS
	{
		"titulo": "🐱 El Gato Aventurero",
		"historia_incompleta": "_____ el gato salió de casa. Luego _____ por el jardín. Después encontró un ratón. _____ regresó a casa feliz.",
		"palabras_faltantes": ["Temprano", "caminó", "Finalmente"],
		"historia_completa": "Temprano el gato salió de casa. Luego caminó por el jardín. Después encontró un ratón. Finalmente regresó a casa feliz.",
		"opciones": ["Temprano", "caminó", "Finalmente", "Tarde", "corrió", "Primero"],
		"color_tema": Color.PURPLE
	},
	{
		"titulo": "📚 La Biblioteca Mágica",
		"historia_incompleta": "Ana _____ a la biblioteca. _____ eligió un libro de cuentos. Luego se sentó a leer. _____ descubrió una historia increíble.",
		"palabras_faltantes": ["llegó", "Después", "Finalmente"],
		"historia_completa": "Ana llegó a la biblioteca. Después eligió un libro de cuentos. Luego se sentó a leer. Finalmente descubrió una historia increíble.",
		"opciones": ["llegó", "Después", "Finalmente", "salió", "Antes", "También"],
		"color_tema": Color.GOLD
	},
	{
		"titulo": "🏖️ Un Día en la Playa",
		"historia_incompleta": "_____ la familia empacó las maletas. Luego _____ hacia la playa. Después construyeron castillos de arena. _____ vieron el atardecer.",
		"palabras_faltantes": ["Primero", "viajaron", "Finalmente"],
		"historia_completa": "Primero la familia empacó las maletas. Luego viajaron hacia la playa. Después construyeron castillos de arena. Finalmente vieron el atardecer.",
		"opciones": ["Primero", "viajaron", "Finalmente", "También", "corrieron", "Mientras"],
		"color_tema": Color.TURQUOISE
	},
	{
		"titulo": "🎨 El Artista Pequeño",
		"historia_incompleta": "Pedro _____ sus pinceles y colores. _____ mezcló los colores en la paleta. Luego pintó un hermoso paisaje. _____ mostró su obra a mamá.",
		"palabras_faltantes": ["preparó", "Después", "Finalmente"],
		"historia_completa": "Pedro preparó sus pinceles y colores. Después mezcló los colores en la paleta. Luego pintó un hermoso paisaje. Finalmente mostró su obra a mamá.",
		"opciones": ["preparó", "Después", "Finalmente", "guardó", "Antes", "También"],
		"color_tema": Color.MAGENTA
	},
	{
		"titulo": "🎪 El Circo Fantástico",
		"historia_incompleta": "_____ llegó el circo al pueblo. Luego _____ el espectáculo con payasos. Después aparecieron los acróbatas. _____ todos aplaudieron emocionados.",
		"palabras_faltantes": ["Ayer", "comenzó", "Finalmente"],
		"historia_completa": "Ayer llegó el circo al pueblo. Luego comenzó el espectáculo con payasos. Después aparecieron los acróbatas. Finalmente todos aplaudieron emocionados.",
		"opciones": ["Ayer", "comenzó", "Finalmente", "Hoy", "terminó", "Primero"],
		"color_tema": Color.CORAL
	}
]

var pregunta_actual = 0
var respuestas_usuario = []
var puntaje = 0
var opciones_usadas = []
var botones_opciones = []
var botones_respuestas = []
var tweens_activos = []

@onready var label_titulo: Label = $VBox/LabelTitulo
@onready var label_historia: Label = $VBox/LabelHistoria
@onready var container_opciones: GridContainer = $VBox/ScrollContainer/container_opciones
@onready var container_respuestas: HBoxContainer = $VBox/container_respuestas
@onready var label_feedback: Label = $VBox/LabelFeedback
@onready var btn_verificar: Button = $VBox/BtnVerificar
@onready var btn_siguiente: Button = $VBox/BtnSiguiente
@onready var label_puntaje: Button = $VBox/LabelPuntaje
@onready var btn_reiniciar: Button = $VBox/btn_reiniciar

func _ready():
	# Conectar señales
	btn_siguiente.pressed.connect(_on_siguiente_pressed)
	btn_verificar.pressed.connect(_on_verificar_pressed)
	exit_button.pressed.connect(_on_exit_button_pressed)
	# Crear botón reiniciar si no existe
	if not btn_reiniciar:
		btn_reiniciar = Button.new()
		btn_reiniciar.text = "🔄 Reiniciar Juego"
		$VBox.add_child(btn_reiniciar)
	
	btn_reiniciar.pressed.connect(_on_reiniciar_pressed)
	
	btn_siguiente.visible = false
	btn_reiniciar.visible = false
	
	# Configurar estilos iniciales
	configurar_estilos_iniciales()
	cargar_pregunta()
	
func _on_exit_button_pressed():
	var exit_tween = create_tween()
	exit_tween.tween_property(self, "modulate", Color.TRANSPARENT, 0.5)
	exit_tween.tween_callback(func(): get_tree().change_scene_to_file("res://scenes/Comu/comunicacion.tscn"))

func configurar_estilos_iniciales():
	# Estilo para el título principal
	if label_titulo:
		label_titulo.add_theme_font_size_override("font_size", 24)
	
	# Estilo para botones principales
	btn_verificar.add_theme_font_size_override("font_size", 16)
	btn_siguiente.add_theme_font_size_override("font_size", 16)
	btn_reiniciar.add_theme_font_size_override("font_size", 16)

func cargar_pregunta():
	if pregunta_actual >= preguntas.size():
		mostrar_resultado_final()
		return
	
	var pregunta = preguntas[pregunta_actual]
	
	# Reiniciar variables de la pregunta
	respuestas_usuario.clear()
	opciones_usadas.clear()
	limpiar_tweens()
	botones_opciones.clear()
	botones_respuestas.clear()
	
	# Inicializar array de respuestas con valores vacíos
	for i in range(pregunta.palabras_faltantes.size()):
		respuestas_usuario.append("")
	
	# Actualizar interfaz con animación
	actualizar_interfaz_con_animacion(pregunta)
	
	# Limpiar contenedores
	await limpiar_contenedor(container_opciones)
	await limpiar_contenedor(container_respuestas)
	
	# Crear botones de opciones
	crear_botones_opciones(pregunta.opciones, pregunta.color_tema)
	
	# Crear espacios para respuestas
	crear_espacios_respuestas(pregunta.palabras_faltantes.size(), pregunta.color_tema)
	
	# Configurar visibilidad de botones
	btn_verificar.visible = true
	btn_siguiente.visible = false
	btn_reiniciar.visible = false
	
	# Animar entrada de elementos
	animar_entrada_elementos()

func actualizar_interfaz_con_animacion(pregunta):
	# Animación de cambio de título
	var tween_titulo = create_tween()
	tween_titulo.set_parallel(true)
	tweens_activos.append(tween_titulo)
	
	label_titulo.modulate = Color.TRANSPARENT
	label_titulo.scale = Vector2(0.5, 0.5)
	label_titulo.text = pregunta.titulo
	
	tween_titulo.tween_property(label_titulo, "modulate", pregunta.color_tema, 0.5)
	tween_titulo.tween_property(label_titulo, "scale", Vector2(1.0, 1.0), 0.5).set_trans(Tween.TRANS_BACK)
	
	# Actualizar otros elementos
	label_historia.text = pregunta.historia_incompleta
	label_feedback.text = ""
	label_puntaje.text = "🎯 Pregunta %d de %d - Puntaje: %d ⭐" % [pregunta_actual + 1, preguntas.size(), puntaje]
	
	# Animar historia
	var tween_historia = create_tween()
	tweens_activos.append(tween_historia)
	label_historia.modulate = Color.TRANSPARENT
	tween_historia.tween_property(label_historia, "modulate", Color.WHITE, 0.3).set_delay(0.2)

func limpiar_contenedor(contenedor: Container):
	for child in contenedor.get_children():
		# Animación de salida
		var tween_salida = create_tween()
		tween_salida.tween_property(child, "modulate", Color.TRANSPARENT, 0.2)
		tween_salida.tween_property(child, "scale", Vector2(0.1, 0.1), 0.2)
		await tween_salida.finished
		child.queue_free()
	
	# Esperar un frame para que se liberen los nodos
	await get_tree().process_frame

func crear_botones_opciones(opciones: Array, color_tema: Color):
	for i in range(opciones.size()):
		var btn = Button.new()
		btn.text = opciones[i]
		btn.custom_minimum_size = Vector2(120, 50)
		btn.add_theme_font_size_override("font_size", 14)
		
		# Aplicar estilo colorido
		btn.modulate = color_tema.lightened(0.3)
		btn.scale = Vector2(0.1, 0.1)
		btn.modulate.a = 0.0
		
		btn.pressed.connect(_on_opcion_pressed.bind(opciones[i], i))
		container_opciones.add_child(btn)
		botones_opciones.append(btn)
		
		# Animación de entrada con delay
		var tween_entrada = create_tween()
		tweens_activos.append(tween_entrada)
		tween_entrada.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.4).set_delay(i * 0.1).set_trans(Tween.TRANS_BACK)
		tween_entrada.tween_property(btn, "modulate:a", 1.0, 0.3).set_delay(i * 0.1)

func crear_espacios_respuestas(cantidad: int, color_tema: Color):
	for i in range(cantidad):
		var btn_respuesta = Button.new()
		btn_respuesta.text = "🎯 Espacio %d" % (i + 1)
		btn_respuesta.custom_minimum_size = Vector2(150, 55)
		btn_respuesta.add_theme_font_size_override("font_size", 14)
		btn_respuesta.pressed.connect(_on_respuesta_pressed.bind(i))
		
		# Estilo inicial
		btn_respuesta.modulate = Color.LIGHT_GRAY.lerp(color_tema, 0.3)
		btn_respuesta.scale = Vector2(0.1, 0.1)
		btn_respuesta.modulate.a = 0.0
		
		container_respuestas.add_child(btn_respuesta)
		botones_respuestas.append(btn_respuesta)
		
		# Animación de entrada
		var tween_entrada = create_tween()
		tweens_activos.append(tween_entrada)
		tween_entrada.tween_property(btn_respuesta, "scale", Vector2(1.0, 1.0), 0.4).set_delay(i * 0.15).set_trans(Tween.TRANS_ELASTIC)
		tween_entrada.tween_property(btn_respuesta, "modulate:a", 1.0, 0.3).set_delay(i * 0.15)

func animar_entrada_elementos():
	# Animar botones principales
	var elementos = [btn_verificar, label_puntaje]
	for i in range(elementos.size()):
		var elemento = elementos[i]
		elemento.modulate.a = 0.0
		elemento.scale = Vector2(0.8, 0.8)
		
		var tween = create_tween()
		tweens_activos.append(tween)
		tween.set_parallel(true)
		tween.tween_property(elemento, "modulate:a", 1.0, 0.3).set_delay(0.5 + i * 0.1)
		tween.tween_property(elemento, "scale", Vector2(1.0, 1.0), 0.3).set_delay(0.5 + i * 0.1).set_trans(Tween.TRANS_BACK)

func _on_opcion_pressed(opcion: String, indice_boton: int):
	# Verificar si ya se usó esta opción
	if indice_boton in opciones_usadas:
		# Animación de "no disponible"
		animar_shake(botones_opciones[indice_boton])
		return
	
	# Buscar el primer espacio vacío
	var indice_vacio = -1
	for i in range(respuestas_usuario.size()):
		if respuestas_usuario[i] == "":
			indice_vacio = i
			break
	
	# Si hay espacio disponible, agregar la respuesta
	if indice_vacio != -1:
		respuestas_usuario[indice_vacio] = opcion
		opciones_usadas.append(indice_boton)
		
		# Animación de éxito al seleccionar
		animar_seleccion_exitosa(botones_opciones[indice_boton], botones_respuestas[indice_vacio])
		actualizar_interfaz()
		print("Palabra '%s' agregada en posición %d" % [opcion, indice_vacio])
	else:
		# Animación de "espacios llenos"
		for btn in botones_respuestas:
			animar_shake(btn)

func _on_respuesta_pressed(indice: int):
	# Verificar que el índice sea válido y que haya una respuesta
	if indice >= 0 and indice < respuestas_usuario.size() and respuestas_usuario[indice] != "":
		var palabra_removida = respuestas_usuario[indice]
		respuestas_usuario[indice] = ""
		
		# Animación de remoción
		animar_remocion(botones_respuestas[indice])
		
		# Liberar la opción para que se pueda usar de nuevo
		var pregunta = preguntas[pregunta_actual]
		for i in range(pregunta.opciones.size()):
			if pregunta.opciones[i] == palabra_removida and i in opciones_usadas:
				opciones_usadas.erase(i)
				# Animar el botón que se libera
				animar_liberacion(botones_opciones[i])
				break
		
		actualizar_interfaz()
		print("Palabra '%s' removida de posición %d" % [palabra_removida, indice])

func animar_seleccion_exitosa(btn_origen: Button, btn_destino: Button):
	# Animación en el botón origen
	var tween_origen = create_tween()
	tweens_activos.append(tween_origen)
	tween_origen.set_parallel(true)
	tween_origen.tween_property(btn_origen, "scale", Vector2(1.2, 1.2), 0.1)
	tween_origen.tween_property(btn_origen, "scale", Vector2(0.9, 0.9), 0.1).set_delay(0.1)
	
	# Animación en el botón destino
	var tween_destino = create_tween()
	tweens_activos.append(tween_destino)
	tween_destino.set_parallel(true)
	tween_destino.tween_property(btn_destino, "scale", Vector2(1.3, 1.3), 0.15).set_delay(0.1)
	tween_destino.tween_property(btn_destino, "scale", Vector2(1.0, 1.0), 0.15).set_delay(0.25).set_trans(Tween.TRANS_BACK)

func animar_remocion(btn: Button):
	var tween = create_tween()
	tweens_activos.append(tween)
	tween.set_parallel(true)
	tween.tween_property(btn, "scale", Vector2(0.8, 0.8), 0.1)
	tween.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.2).set_delay(0.1).set_trans(Tween.TRANS_BACK)

func animar_liberacion(btn: Button):
	var tween = create_tween()
	tweens_activos.append(tween)
	tween.set_parallel(true)
	tween.tween_property(btn, "scale", Vector2(1.1, 1.1), 0.15)
	tween.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.15).set_delay(0.15).set_trans(Tween.TRANS_BACK)

func animar_shake(btn: Button):
	var posicion_original = btn.position
	var tween = create_tween()
	tweens_activos.append(tween)
	
	for i in range(3):
		tween.tween_property(btn, "position", posicion_original + Vector2(5, 0), 0.05)
		tween.tween_property(btn, "position", posicion_original + Vector2(-5, 0), 0.05)
	tween.tween_property(btn, "position", posicion_original, 0.05)

func actualizar_interfaz():
	var pregunta = preguntas[pregunta_actual]
	
	# Actualizar botones de respuestas con animaciones suaves
	for i in range(botones_respuestas.size()):
		if i < respuestas_usuario.size():
			if respuestas_usuario[i] != "":
				botones_respuestas[i].text = "✨ " + respuestas_usuario[i]
				var tween = create_tween()
				tweens_activos.append(tween)
				tween.tween_property(botones_respuestas[i], "modulate", pregunta.color_tema.lightened(0.2), 0.3)
			else:
				botones_respuestas[i].text = "🎯 Espacio %d" % (i + 1)
				var tween = create_tween()
				tweens_activos.append(tween)
				tween.tween_property(botones_respuestas[i], "modulate", Color.LIGHT_GRAY.lerp(pregunta.color_tema, 0.3), 0.3)
	
	# Actualizar botones de opciones (deshabilitar los usados)
	for i in range(botones_opciones.size()):
		if i in opciones_usadas:
			var tween = create_tween()
			tweens_activos.append(tween)
			tween.tween_property(botones_opciones[i], "modulate", Color.GRAY.darkened(0.3), 0.2)
			botones_opciones[i].disabled = true
		else:
			var tween = create_tween()
			tweens_activos.append(tween)
			tween.tween_property(botones_opciones[i], "modulate", pregunta.color_tema.lightened(0.3), 0.2)
			botones_opciones[i].disabled = false

func _on_verificar_pressed():
	var pregunta = preguntas[pregunta_actual]
	var correcto = true
	var respuestas_completas = true
	
	# Verificar si todas las posiciones están llenas
	for respuesta in respuestas_usuario:
		if respuesta == "":
			respuestas_completas = false
			break
	
	if not respuestas_completas:
		label_feedback.text = "⚠️ ¡Completa todas las palabras antes de verificar!"
		label_feedback.modulate = Color.ORANGE
		# Animar feedback
		animar_feedback_entrada()
		# Shake en botones vacíos
		for i in range(botones_respuestas.size()):
			if respuestas_usuario[i] == "":
				animar_shake(botones_respuestas[i])
		return
	
	# Verificar si todas las respuestas son correctas con animaciones
	for i in range(respuestas_usuario.size()):
		await get_tree().create_timer(0.3 * i).timeout  # Delay entre verificaciones
		
		if respuestas_usuario[i] != pregunta.palabras_faltantes[i]:
			correcto = false
			# Animación de respuesta incorrecta
			animar_respuesta_incorrecta(botones_respuestas[i])
		else:
			# Animación de respuesta correcta
			animar_respuesta_correcta(botones_respuestas[i])
	
	# Esperar a que terminen las animaciones de verificación
	await get_tree().create_timer(0.5).timeout
	
	if correcto:
		puntaje += 1
		label_feedback.text = "🎉 ¡Correcto! ¡Fantástico! 🌟\n\n📖 Historia completa:\n" + pregunta.historia_completa
		label_feedback.modulate = Color.GREEN
		animar_exito_total()
	else:
		label_feedback.text = "😅 Algunas respuestas necesitan corrección\n\n📖 La historia correcta es:\n" + pregunta.historia_completa
		label_feedback.modulate = Color.RED
	
	animar_feedback_entrada()
	
	# Deshabilitar todas las opciones
	for btn in botones_opciones:
		btn.disabled = true
	
	for btn in botones_respuestas:
		btn.disabled = true
	
	# Animar transición de botones
	animar_transicion_botones()

func animar_respuesta_correcta(btn: Button):
	var tween = create_tween()
	tweens_activos.append(tween)
	tween.set_parallel(true)
	tween.tween_property(btn, "modulate", Color.GREEN.lightened(0.2), 0.3)
	tween.tween_property(btn, "scale", Vector2(1.2, 1.2), 0.2)
	tween.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.2).set_delay(0.2).set_trans(Tween.TRANS_BACK)

func animar_respuesta_incorrecta(btn: Button):
	var tween = create_tween()
	tweens_activos.append(tween)
	tween.set_parallel(true)
	tween.tween_property(btn, "modulate", Color.RED.lightened(0.2), 0.3)
	animar_shake(btn)

func animar_exito_total():
	# Animación de celebración
	for btn in botones_respuestas:
		var tween = create_tween()
		tweens_activos.append(tween)
		tween.set_parallel(true)
		tween.tween_property(btn, "scale", Vector2(1.3, 1.3), 0.2)
		tween.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.3).set_delay(0.2).set_trans(Tween.TRANS_ELASTIC)
		
		# Efecto de brillo
		tween.tween_method(func(val): btn.modulate = Color.WHITE.lerp(Color.YELLOW, val), 0.0, 1.0, 0.4)
		tween.tween_method(func(val): btn.modulate = Color.YELLOW.lerp(Color.GREEN.lightened(0.2), val), 0.0, 1.0, 0.4).set_delay(0.4)

func animar_feedback_entrada():
	label_feedback.modulate.a = 0.0
	label_feedback.scale = Vector2(0.8, 0.8)
	
	var tween = create_tween()
	tweens_activos.append(tween)
	tween.set_parallel(true)
	tween.tween_property(label_feedback, "modulate:a", 1.0, 0.4)
	tween.tween_property(label_feedback, "scale", Vector2(1.0, 1.0), 0.4).set_trans(Tween.TRANS_BACK)

func animar_transicion_botones():
	var tween = create_tween()
	tweens_activos.append(tween)
	tween.set_parallel(true)
	
	tween.tween_property(btn_verificar, "modulate", Color.TRANSPARENT, 0.3)
	tween.tween_property(btn_verificar, "scale", Vector2(0.1, 0.1), 0.3)
	
	btn_siguiente.modulate = Color.TRANSPARENT
	btn_siguiente.scale = Vector2(0.5, 0.5)
	btn_siguiente.visible = true
	
	tween.tween_property(btn_siguiente, "modulate", Color.WHITE, 0.4).set_delay(0.3)
	tween.tween_property(btn_siguiente, "scale", Vector2(1.0, 1.0), 0.4).set_delay(0.3).set_trans(Tween.TRANS_BACK)
	
	await tween.finished
	btn_verificar.visible = false

func _on_siguiente_pressed():
	# Animación de salida
	var tween_salida = create_tween()
	tween_salida.set_parallel(true)
	tweens_activos.append(tween_salida)
	
	# Animar salida de todos los elementos
	for btn in botones_opciones + botones_respuestas:
		tween_salida.tween_property(btn, "modulate", Color.TRANSPARENT, 0.3)
		tween_salida.tween_property(btn, "scale", Vector2(0.1, 0.1), 0.3)
	
	tween_salida.tween_property(label_feedback, "modulate", Color.TRANSPARENT, 0.2)
	tween_salida.tween_property(btn_siguiente, "modulate", Color.TRANSPARENT, 0.2)
	
	await tween_salida.finished
	
	# Rehabilitar botones para la siguiente pregunta
	for btn in botones_opciones:
		if btn and is_instance_valid(btn):
			btn.disabled = false
	
	for btn in botones_respuestas:
		if btn and is_instance_valid(btn):
			btn.disabled = false
	
	pregunta_actual += 1
	cargar_pregunta()

func _on_reiniciar_pressed():
	# Animación de reinicio
	var tween_reinicio = create_tween()
	tween_reinicio.set_parallel(true)
	tweens_activos.append(tween_reinicio)
	
	# Animar todos los elementos hacia el centro y desaparecer
	var elementos = [label_titulo, label_historia, label_feedback, label_puntaje]
	for elemento in elementos:
		tween_reinicio.tween_property(elemento, "modulate", Color.TRANSPARENT, 0.4)
		tween_reinicio.tween_property(elemento, "scale", Vector2(0.1, 0.1), 0.4)
	
	await tween_reinicio.finished
	
	# Reiniciar todas las variables
	pregunta_actual = 0
	puntaje = 0
	respuestas_usuario.clear()
	opciones_usadas.clear()
	limpiar_tweens()
	botones_opciones.clear()
	botones_respuestas.clear()
	
	# Mostrar elementos del juego
	container_opciones.visible = true
	container_respuestas.visible = true
	label_historia.visible = true
	
	# Restaurar escalas y opacidades
	for elemento in elementos:
		elemento.scale = Vector2(1.0, 1.0)
		elemento.modulate = Color.WHITE
	
	cargar_pregunta()

func mostrar_resultado_final():
	# Limpiar tweens antes del resultado final
	limpiar_tweens()
	
	# Animación de entrada del resultado final
	var tween_final = create_tween()
	tween_final.set_parallel(true)
	tweens_activos.append(tween_final)
	
	# Ocultar elementos del juego con animación
	container_opciones.visible = false
	container_respuestas.visible = false
	btn_verificar.visible = false
	btn_siguiente.visible = false
	
	# Configurar resultado
	label_titulo.text = "🎊 ¡Juego Completado! 🎊"
	label_historia.text = ""
	
	var porcentaje = float(puntaje) / float(preguntas.size()) * 100.0
	var mensaje_final = ""
	var color_resultado = Color.BLUE
	
	if puntaje == preguntas.size():
		mensaje_final = "🌟 ¡Perfecto! ¡Eres un maestro de las historias! 🏆"
		color_resultado = Color.GOLD
	elif porcentaje >= 80:
		mensaje_final = "👏 ¡Excelente trabajo! Dominas bien las secuencias narrativas 🎯"
		color_resultado = Color.GREEN
	elif porcentaje >= 60:
		mensaje_final = "📚 ¡Buen trabajo! Sigue practicando para mejorar 💪"
		color_resultado = Color.CYAN
	else:
		mensaje_final = "💪 ¡Sigue practicando, puedes mejorar! 🚀"
		color_resultado = Color.PURPLE
	
	label_feedback.text = "🏁 Puntaje final: %d/%d (%.1f%%)\n\n%s" % [puntaje, preguntas.size(), porcentaje, mensaje_final]
	label_feedback.modulate = color_resultado
	label_puntaje.text = "🎮 ¡Gracias por jugar! ✨"
	
	# Animaciones del resultado final
	label_titulo.modulate = Color.TRANSPARENT
	label_titulo.scale = Vector2(0.1, 0.1)
	label_feedback.modulate.a = 0.0
	label_feedback.scale = Vector2(0.5, 0.5)
	label_puntaje.modulate = Color.TRANSPARENT
	btn_reiniciar.modulate = Color.TRANSPARENT
	btn_reiniciar.scale = Vector2(0.5, 0.5)
	
	# Animar entrada del título
	tween_final.tween_property(label_titulo, "modulate", Color.SEA_GREEN, 0.6)
	tween_final.tween_property(label_titulo, "scale", Vector2(1.2, 1.2), 0.6).set_trans(Tween.TRANS_ELASTIC)
	
	# Animar feedback con delay
	tween_final.tween_property(label_feedback, "modulate:a", 1.0, 0.5).set_delay(0.3)
	tween_final.tween_property(label_feedback, "scale", Vector2(1.0, 1.0), 0.5).set_delay(0.3).set_trans(Tween.TRANS_BACK)
	
	# Animar elementos finales
	tween_final.tween_property(label_puntaje, "modulate", Color.WHITE, 0.4).set_delay(0.6)
	tween_final.tween_property(btn_reiniciar, "modulate", Color.WHITE, 0.4).set_delay(0.8)
	tween_final.tween_property(btn_reiniciar, "scale", Vector2(1.0, 1.0), 0.4).set_delay(0.8).set_trans(Tween.TRANS_BACK)
	
	btn_reiniciar.visible = true
	
	# Efecto de brillo continuo en el título
	await tween_final.finished
	crear_efecto_brillo_continuo()

func crear_efecto_brillo_continuo():
	var tween_brillo = create_tween()
	tween_brillo.set_loops()
	tweens_activos.append(tween_brillo)
	
	tween_brillo.tween_method(
		func(val): 
			if label_titulo and is_instance_valid(label_titulo):
				label_titulo.modulate = Color.WHITE.lerp(Color.YELLOW, val),
		0.0, 1.0, 1.5
	)
	tween_brillo.tween_method(
		func(val): 
			if label_titulo and is_instance_valid(label_titulo):
				label_titulo.modulate = Color.YELLOW.lerp(Color.CYAN, val),
		0.0, 1.0, 1.5
	)
	tween_brillo.tween_method(
		func(val): 
			if label_titulo and is_instance_valid(label_titulo):
				label_titulo.modulate = Color.CYAN.lerp(Color.WHITE, val),
		0.0, 1.0, 1.5
	)

func limpiar_tweens():
	# Limpiar todos los tweens activos para evitar conflictos
	for tween in tweens_activos:
		if tween and is_instance_valid(tween):
			tween.kill()
	tweens_activos.clear()

func _exit_tree():
	# Asegurar limpieza al salir
	limpiar_tweens()
