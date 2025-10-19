# MainMenu.gd
extends Control

# Referencias a nodos
@onready var title_label: Label = $VBoxContainer/TitleLabel
@onready var subtitle_label: Label = $VBoxContainer/SubtitleLabel
@onready var name_input: LineEdit = $VBoxContainer/NameContainer/NameInput
@onready var save_button: Button = $VBoxContainer/NameContainer/SaveButton
@onready var saved_names_list: VBoxContainer = $VBoxContainer/SavedNamesContainer/SavedNamesList
@onready var play_button: Button = $VBoxContainer/PlayButton
@onready var exit_button: Button = $ExitButton
@onready var mascot_sprite: AnimatedSprite2D = $MascotContainer/MascotSprite
@onready var audio_player: AudioStreamPlayer = $MascotContainer/audio_player
@onready var delete_dialog: AcceptDialog = $DeleteDialog

# Variables del sistema
var saved_names: Array[String] = []
var selected_name: String = ""
var confirmation_step: bool = false
var temp_name: String = ""
var name_to_delete: String = ""

# Archivos de audio
var audio_files = {
	"welcome": "res://audio/Menu/Bienvenida.ogg",
	"write_name": "res://audio/Menu/nombreE.ogg",
	"confirm_name": "res://audio/Menu/confirmar.ogg",
	"name_saved": "res://audio/Menu/Guardado.ogg",
	"select_name": "res://audio/Menu/selecionado.ogg",
	"lets_play": "res://audio/Menu/Jugar.ogg",
	"goodbye": "res://audio/Menu/Adios.ogg",
	"delete_confirm": "res://audio/Menu/Seguro.ogg",
	"name_deleted": "res://audio/Menu/Borrado.ogg"
}
func _ready():
	setup_ui()
	load_saved_names()
	update_saved_names_list()
	setup_delete_dialog()
	play_audio("welcome")
	
	# Conectar señales
	save_button.pressed.connect(_on_save_button_pressed)
	play_button.pressed.connect(_on_play_button_pressed)
	exit_button.pressed.connect(_on_exit_button_pressed)
	name_input.text_submitted.connect(_on_name_input_submitted)
	delete_dialog.confirmed.connect(_on_delete_confirmed)
	
	# Para la mascota, usaremos un área clickeable
	setup_mascot_click_area()

func setup_ui():
	# Configurar estilo inicial
	title_label.text = "¡LEARN YACHAY!"
	subtitle_label.text = "Escribe tu nombre para comenzar"
	name_input.placeholder_text = "Tu nombre aquí..."
	save_button.text = "💾 Guardar"
	play_button.text = "🎮 ¡JUGAR!"
	exit_button.text = "❌"
	
	# Estado inicial
	play_button.disabled = true
	play_button.modulate = Color.GRAY
	
	# Configurar input
	name_input.max_length = 15
	name_input.grab_focus()

func load_saved_names():
	if FileAccess.file_exists("user://saved_names.save"):
		var file = FileAccess.open("user://saved_names.save", FileAccess.READ)
		if file:
			var json_string = file.get_as_text()
			file.close()
			
			var json = JSON.new()
			var parse_result = json.parse(json_string)
			if parse_result == OK:
				var data = json.data
				if data.has("names"):
					# Convertir Array genérico a Array[String]
					var loaded_names = data["names"]
					saved_names.clear()
					for name in loaded_names:
						if name is String:
							saved_names.append(name)

func save_names_to_file():
	var file = FileAccess.open("user://saved_names.save", FileAccess.WRITE)
	if file:
		var data = {"names": saved_names}
		file.store_string(JSON.stringify(data))
		file.close()

func update_saved_names_list():
	# Limpiar lista actual
	for child in saved_names_list.get_children():
		child.queue_free()
	
	# Agregar nombres guardados
	for name in saved_names:
		var name_container = HBoxContainer.new()
		
		# Botón del nombre
		var name_button = Button.new()
		name_button.text = "👤 " + name
		name_button.add_theme_stylebox_override("normal", create_name_button_style())
		name_button.add_theme_font_size_override("font_size", 18)
		name_button.pressed.connect(_on_name_selected.bind(name))
		name_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		
		# Botón de borrar
		var delete_button = Button.new()
		delete_button.text = "🗑️"
		delete_button.add_theme_font_size_override("font_size", 16)
		delete_button.custom_minimum_size = Vector2(40, 40)
		delete_button.pressed.connect(_on_delete_button_pressed.bind(name))
		delete_button.add_theme_stylebox_override("normal", create_delete_button_style())
		delete_button.tooltip_text = "Borrar " + name
		
		name_container.add_child(name_button)
		name_container.add_child(delete_button)
		saved_names_list.add_child(name_container)

func create_name_button_style():
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.3, 0.7, 1.0, 0.8)
	style.corner_radius_top_left = 10
	style.corner_radius_top_right = 10
	style.corner_radius_bottom_left = 10
	style.corner_radius_bottom_right = 10
	style.border_width_left = 3
	style.border_width_right = 3
	style.border_width_top = 3
	style.border_width_bottom = 3
	style.border_color = Color(0.2, 0.5, 0.8)
	return style

func create_delete_button_style():
	var style = StyleBoxFlat.new()
	style.bg_color = Color(1.0, 0.3, 0.3, 0.8)  # Rojo suave
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.8, 0.2, 0.2)
	return style

func setup_delete_dialog():
	# Configurar el diálogo de confirmación
	delete_dialog.title = "⚠️ Confirmar borrado"
	delete_dialog.dialog_text = ""
	delete_dialog.get_ok_button().text = "✅ Sí, borrar"
	delete_dialog.add_cancel_button("❌ Cancelar")
	delete_dialog.size = Vector2(400, 200)
	
	# Centrar el diálogo
	delete_dialog.popup_window = true

func _on_save_button_pressed():
	var input_text = name_input.text.strip_edges()
	
	if input_text.is_empty():
		play_audio("write_name")
		animate_shake(name_input)
		return
	
	if not confirmation_step:
		# Primer paso: guardar nombre temporal
		temp_name = input_text
		confirmation_step = true
		subtitle_label.text = "Escribe tu nombre otra vez para confirmar"
		name_input.text = ""
		name_input.placeholder_text = "Confirma tu nombre..."
		save_button.text = "✅ Confirmar"
		play_audio("confirm_name")
		animate_bounce(save_button)
	else:
		# Segundo paso: confirmar nombre
		if input_text == temp_name:
			# Nombres coinciden
			if temp_name not in saved_names:
				saved_names.append(temp_name)
				save_names_to_file()
				update_saved_names_list()
			
			selected_name = temp_name
			reset_name_input()
			enable_play_button()
			play_audio("name_saved")
			animate_success()
		else:
			# Nombres no coinciden
			animate_shake(name_input)
			name_input.text = ""
			subtitle_label.text = "Los nombres no coinciden. Inténtalo de nuevo"
			play_audio("write_name")

func _on_name_input_submitted(text: String):
	_on_save_button_pressed()

func _on_name_selected(name: String):
	selected_name = name
	reset_name_input()
	enable_play_button()
	play_audio("select_name")
	animate_bounce(play_button)
	
	# Resaltar nombre seleccionado
	for container in saved_names_list.get_children():
		var name_button = container.get_child(0)  # Primer hijo es el botón del nombre
		if name_button.text.contains(name):
			name_button.modulate = Color.YELLOW
		else:
			name_button.modulate = Color.WHITE

func _on_delete_button_pressed(name: String):
	name_to_delete = name
	delete_dialog.dialog_text = "¿Estás seguro de que quieres borrar el nombre '" + name + "'?\n\n⚠️ También se borrará todo su progreso en el juego."
	delete_dialog.popup_centered()
	play_audio("delete_confirm")

func _on_delete_confirmed():
	if name_to_delete.is_empty():
		return
	
	# Borrar el nombre de la lista
	var index = saved_names.find(name_to_delete)
	if index != -1:
		saved_names.remove_at(index)
		save_names_to_file()
	
	# Borrar archivo de progreso del jugador
	var progress_file_path = "user://progress_" + name_to_delete + ".save"
	if FileAccess.file_exists(progress_file_path):
		var dir = DirAccess.open("user://")
		if dir:
			dir.remove("progress_" + name_to_delete + ".save")
	
	# Si el nombre borrado era el seleccionado, deseleccionar
	if selected_name == name_to_delete:
		selected_name = ""
		play_button.disabled = true
		play_button.modulate = Color.GRAY
		subtitle_label.text = "Escribe tu nombre para comenzar"
	
	# Actualizar la lista visual
	update_saved_names_list()
	play_audio("name_deleted")
	animate_shake(saved_names_list)
	
	# Limpiar variable temporal
	name_to_delete = ""

func reset_name_input():
	confirmation_step = false
	temp_name = ""
	name_input.text = ""
	name_input.placeholder_text = "Tu nombre aquí..."
	subtitle_label.text = "¡Hola " + selected_name + "! Presiona JUGAR para comenzar"
	save_button.text = "💾 Guardar"

func enable_play_button():
	play_button.disabled = false
	play_button.modulate = Color.WHITE
	animate_pulse(play_button)

func _on_play_button_pressed():
	if selected_name.is_empty():
		return
	
	play_audio("lets_play")
	save_current_player()
	
	# Transición al juego
	var tween = create_tween()
	tween.tween_property(self, "modulate", Color.TRANSPARENT, 0.5)
	await tween.finished
	
	# Cambiar a la escena del juego
	get_tree().change_scene_to_file("res://scenes/GameScene.tscn")

func _on_exit_button_pressed():
	play_audio("goodbye")
	await get_tree().create_timer(1.0).timeout
	get_tree().quit()

func save_current_player():
	var file = FileAccess.open("user://current_player.save", FileAccess.WRITE)
	if file:
		var data = {"current_player": selected_name}
		file.store_string(JSON.stringify(data))
		file.close()

# Funciones de audio
func play_audio(audio_key: String):
	if audio_files.has(audio_key):
		var audio_path = audio_files[audio_key]
		if FileAccess.file_exists(audio_path):
			var audio_stream = load(audio_path)
			audio_player.stream = audio_stream
			audio_player.play()

func setup_mascot_click_area():
	# Crear un botón transparente sobre la mascota
	var mascot_button = Button.new()
	var mascot_container = mascot_sprite.get_parent()
	mascot_container.add_child(mascot_button)
	
	# Configurar el botón transparente
	mascot_button.flat = true
	mascot_button.custom_minimum_size = Vector2(200, 300)
	mascot_button.position = Vector2(0, 0)
	mascot_button.mouse_filter = Control.MOUSE_FILTER_PASS
	
	# Hacer el botón completamente transparente
	var transparent_style = StyleBoxEmpty.new()
	mascot_button.add_theme_stylebox_override("normal", transparent_style)
	mascot_button.add_theme_stylebox_override("hover", transparent_style)
	mascot_button.add_theme_stylebox_override("pressed", transparent_style)
	mascot_button.add_theme_stylebox_override("focus", transparent_style)
	
	# Conectar la señal
	mascot_button.pressed.connect(_on_mascot_clicked)

func _on_mascot_clicked():
	play_audio("welcome")
	animate_mascot()

# Funciones de animación
func animate_shake(node: Node):
	var original_pos = node.position
	var tween = create_tween()
	tween.set_loops(3)
	tween.tween_property(node, "position", original_pos + Vector2(10, 0), 0.05)
	tween.tween_property(node, "position", original_pos - Vector2(10, 0), 0.05)
	tween.tween_callback(func(): node.position = original_pos)

func animate_bounce(node: Node):
	var tween = create_tween()
	tween.tween_property(node, "scale", Vector2(1.2, 1.2), 0.1)
	tween.tween_property(node, "scale", Vector2(1.0, 1.0), 0.1)

func animate_pulse(node: Node):
	var tween = create_tween()
	tween.set_loops()
	tween.tween_property(node, "scale", Vector2(1.1, 1.1), 0.8)
	tween.tween_property(node, "scale", Vector2(1.0, 1.0), 0.8)

func animate_success():
	var tween = create_tween()
	tween.parallel().tween_property(subtitle_label, "modulate", Color.GREEN, 0.3)
	tween.parallel().tween_property(subtitle_label, "scale", Vector2(1.1, 1.1), 0.3)
	await tween.finished
	tween = create_tween()
	tween.parallel().tween_property(subtitle_label, "modulate", Color.WHITE, 0.3)
	tween.parallel().tween_property(subtitle_label, "scale", Vector2(1.0, 1.0), 0.3)

func animate_mascot():
	var tween = create_tween()
	tween.tween_property(mascot_sprite, "rotation", deg_to_rad(10), 0.2)
	tween.tween_property(mascot_sprite, "rotation", deg_to_rad(-10), 0.2)
	tween.tween_property(mascot_sprite, "rotation", 0, 0.2)
