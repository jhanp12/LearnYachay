extends Control

# Referencias a nodos
@onready var juego_panel: Control = $JuegoPanel
@onready var resultado_panel: Control = $ResultadoPanel
@onready var texto_cuento: RichTextLabel = $JuegoPanel/ContenidoScroll/ContenidoVBox/TextoCuento
@onready var preguntas_container: VBoxContainer = $JuegoPanel/ContenidoScroll/ContenidoVBox/PreguntasContainer
@onready var barra_progreso: ProgressBar = $JuegoPanel/BarraProgreso
@onready var texto_actual: Label = $JuegoPanel/InfoPanel/TextoActual
@onready var puntuacion_label: Label = $JuegoPanel/InfoPanel/puntuacion_label
@onready var boton_siguiente: Button = $JuegoPanel/BotonesControl/BotonSiguiente
@onready var boton_anterior: Button = $JuegoPanel/BotonesControl/BotonAnterior
@onready var menu_inicial: Control = $MenuInicial

# Variables del juego
var cuentos_data = []
var texto_actual_index = 0
var puntuacion_total = 0
var respuestas_usuario = {}

func _ready():
	cargar_datos_cuentos()
	configurar_ui()
	conectar_señales()

func cargar_datos_cuentos():
	# Cargar los 10 cuentos andinos con sus preguntas
	cuentos_data = CuentosData.obtener_cuentos()

func configurar_ui():
	# Configuración inicial de la interfaz
	menu_inicial.visible = true
	juego_panel.visible = false
	resultado_panel.visible = false
	
	barra_progreso.min_value = 0
	barra_progreso.max_value = cuentos_data.size()
	
	actualizar_interfaz()

func conectar_señales():
	$MenuInicial/BotonIniciar.pressed.connect(_on_iniciar_juego)
	boton_anterior.pressed.connect(_on_anterior_texto)
	boton_siguiente.pressed.connect(_on_siguiente_texto)
	$JuegoPanel/BotonesControl/BotonMenu.pressed.connect(_on_volver_menu)
	
	# Conectar señales de resultado
	$ResultadoPanel/BotonReiniciar.pressed.connect(_on_reiniciar_juego)
	$ResultadoPanel/BotonSalir.pressed.connect(_on_salir_juego)

func _on_iniciar_juego():
	menu_inicial.visible = false
	juego_panel.visible = true
	cargar_texto_actual()

func cargar_texto_actual():
	if texto_actual_index >= cuentos_data.size():
		mostrar_resultados()
		return
	
	var cuento = cuentos_data[texto_actual_index]
	texto_cuento.text = "[center][font_size=18][b]" + cuento.titulo + "[/b][/font_size][/center]\n\n" + cuento.texto
	
	# Limpiar preguntas anteriores
	for child in preguntas_container.get_children():
		child.queue_free()
	
	await get_tree().process_frame
	
	# Crear preguntas
	for i in range(cuento.preguntas.size()):
		crear_pregunta(i, cuento.preguntas[i])
	
	actualizar_interfaz()

func crear_pregunta(indice: int, pregunta_data: Dictionary):
	var pregunta_control = Control.new()
	pregunta_control.custom_minimum_size = Vector2(0, 120)
	
	var vbox = VBoxContainer.new()
	pregunta_control.add_child(vbox)
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	
	# Texto de la pregunta
	var label_pregunta = Label.new()
	label_pregunta.text = str(indice + 1) + ". " + pregunta_data.pregunta
	label_pregunta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label_pregunta.add_theme_font_size_override("font_size", 14)
	vbox.add_child(label_pregunta)
	
	# Opciones
	var opciones_container = VBoxContainer.new()
	vbox.add_child(opciones_container)
	
	for j in range(pregunta_data.opciones.size()):
		var boton = Button.new()
		boton.text = char(65 + j) + ") " + pregunta_data.opciones[j]
		boton.alignment = HORIZONTAL_ALIGNMENT_LEFT
		boton.pressed.connect(_on_respuesta_seleccionada.bind(texto_actual_index, indice, j))
		opciones_container.add_child(boton)
	
	preguntas_container.add_child(pregunta_control)

func _on_respuesta_seleccionada(texto_id: int, pregunta_id: int, opcion: int):
	# Guardar respuesta
	if not respuestas_usuario.has(texto_id):
		respuestas_usuario[texto_id] = {}
	
	respuestas_usuario[texto_id][pregunta_id] = opcion
	
	# Actualizar puntuación
	var cuento = cuentos_data[texto_id]
	if opcion == cuento.preguntas[pregunta_id].respuesta_correcta:
		# Respuesta correcta
		pass
	
	calcular_puntuacion()

func calcular_puntuacion():
	puntuacion_total = 0
	for texto_id in respuestas_usuario:
		if texto_id < cuentos_data.size():
			var cuento = cuentos_data[texto_id]
			for pregunta_id in respuestas_usuario[texto_id]:
				if pregunta_id < cuento.preguntas.size():
					if respuestas_usuario[texto_id][pregunta_id] == cuento.preguntas[pregunta_id].respuesta_correcta:
						puntuacion_total += 1
	
	puntuacion_label.text = "Puntos: " + str(puntuacion_total)

func actualizar_interfaz():
	texto_actual.text = "Cuento " + str(texto_actual_index + 1) + " de " + str(cuentos_data.size())
	barra_progreso.value = texto_actual_index
	
	boton_anterior.disabled = (texto_actual_index == 0)
	boton_siguiente.text = "Siguiente" if texto_actual_index < cuentos_data.size() - 1 else "Finalizar"

func _on_anterior_texto():
	if texto_actual_index > 0:
		texto_actual_index -= 1
		cargar_texto_actual()

func _on_siguiente_texto():
	if texto_actual_index < cuentos_data.size() - 1:
		texto_actual_index += 1
		cargar_texto_actual()
	else:
		mostrar_resultados()

func mostrar_resultados():
	juego_panel.visible = false
	resultado_panel.visible = true
	
	var total_preguntas = cuentos_data.size() * 5
	var porcentaje = (puntuacion_total * 100) / total_preguntas
	
	$ResultadoPanel/TituloResultado.text = "¡Juego Completado!"
	$ResultadoPanel/TextoResultado.text = "Has respondido correctamente " + str(puntuacion_total) + " de " + str(total_preguntas) + " preguntas."
	$ResultadoPanel/PuntuacionFinal.text = "Puntuación: " + str(porcentaje) + "%"

func _on_volver_menu():
	reiniciar_juego()
	juego_panel.visible = false
	menu_inicial.visible = true

func _on_reiniciar_juego():
	reiniciar_juego()
	resultado_panel.visible = false
	juego_panel.visible = true
	cargar_texto_actual()

func _on_salir_juego():
	get_tree().quit()

func reiniciar_juego():
	texto_actual_index = 0
	puntuacion_total = 0
	respuestas_usuario.clear()
	actualizar_interfaz()
