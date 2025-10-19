extends Control
class_name Product

# Script para productos con visualización circular de fracciones

signal product_selected(product_type: String, fraction: String)

@export var product_type: String = "queso"
@export var product_texture: Texture2D  # Para asignar la imagen del producto

# Fracciones disponibles para este producto
var available_fractions = []
var product_color: Color = Color.YELLOW

# Nodos que se crearán dinámicamente
var product_label: Label
var fraction_buttons_container: HBoxContainer
var product_image_display: Control
var full_product_image: TextureRect
var fraction_overlay: Control

func _ready():
	setup_product()
	create_ui()
	create_fraction_buttons()

func setup_product():
	# Configurar según el tipo de producto
	match product_type:
		"queso":
			available_fractions = ["1/4", "1/2", "3/4", "1/8", "3/8", "5/8"]
			product_color = Color.YELLOW
		"pan":
			available_fractions = ["1/3", "2/3", "1/6", "1/2", "1/4"]
			product_color = Color.SANDY_BROWN
		"pizza":
			available_fractions = ["1/8", "2/8", "3/8", "4/8", "1/4", "1/2"]
			product_color = Color.ORANGE_RED
		"torta":
			available_fractions = ["1/6", "2/6", "3/6", "1/3", "2/3", "1/2"]
			product_color = Color.PINK

func create_ui():
	# Crear la interfaz dinámicamente
	var vbox = VBoxContainer.new()
	add_child(vbox)
	
	# Contenedor para la imagen del producto con overlay de fracción
	product_image_display = Control.new()
	product_image_display.custom_minimum_size = Vector2(120, 120)
	vbox.add_child(product_image_display)
	
	# Imagen completa del producto
	full_product_image = TextureRect.new()
	full_product_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	full_product_image.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	full_product_image.texture = product_texture if product_texture else create_default_texture()
	full_product_image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	product_image_display.add_child(full_product_image)
	
	# Overlay para mostrar la fracción seleccionada
	fraction_overlay = Control.new()
	fraction_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	product_image_display.add_child(fraction_overlay)
	
	# Etiqueta del producto
	product_label = Label.new()
	product_label.text = product_type.to_upper()
	product_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	product_label.add_theme_font_size_override("font_size", 16)
	vbox.add_child(product_label)
	
	# Contenedor para botones de fracciones
	fraction_buttons_container = HBoxContainer.new()
	fraction_buttons_container.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(fraction_buttons_container)
	
	# Establecer tamaño mínimo del producto
	custom_minimum_size = Vector2(140, 220)

func create_default_texture() -> ImageTexture:
	# Crear una textura circular por defecto
	var size = 100
	var image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	var center = Vector2(size/2, size/2)
	var radius = size/2 - 5
	
	# Llenar con transparencia
	image.fill(Color(0, 0, 0, 0))
	
	# Dibujar círculo
	for x in range(size):
		for y in range(size):
			var distance = Vector2(x, y).distance_to(center)
			if distance <= radius:
				image.set_pixel(x, y, product_color)
			elif distance <= radius + 2:  # Borde
				image.set_pixel(x, y, Color.BLACK)
	
	var texture = ImageTexture.new()
	texture.set_image(image)
	return texture

func create_fraction_buttons():
	# Limpiar botones existentes si los hay
	for child in fraction_buttons_container.get_children():
		child.queue_free()
	
	await get_tree().process_frame
	
	# Crear botones para cada fracción disponible
	for fraction in available_fractions:
		var button = Button.new()
		button.text = fraction
		button.custom_minimum_size = Vector2(45, 30)
		
		# Estilo simple del botón
		var style_normal = StyleBoxFlat.new()
		style_normal.bg_color = Color.DIM_GRAY
		style_normal.border_color = product_color
		style_normal.set_border_width_all(2)
		style_normal.set_corner_radius_all(5)
		
		var style_hover = StyleBoxFlat.new()
		style_hover.bg_color = product_color.lightened(0.3)
		style_hover.border_color = product_color
		style_hover.set_border_width_all(2)
		style_hover.set_corner_radius_all(5)
		
		button.add_theme_stylebox_override("normal", style_normal)
		button.add_theme_stylebox_override("hover", style_hover)
		button.add_theme_stylebox_override("pressed", style_hover)
		
		# Conectar señal del botón
		button.pressed.connect(_on_fraction_button_pressed.bind(fraction))
		
		fraction_buttons_container.add_child(button)
		
		# Añadir separación entre botones
		if fraction != available_fractions[-1]:  # Si no es el último botón
			var separator = Control.new()
			separator.custom_minimum_size = Vector2(5, 1)
			fraction_buttons_container.add_child(separator)

func show_fraction_visual(fraction_str: String):
	# Limpiar overlay anterior
	for child in fraction_overlay.get_children():
		child.queue_free()
	
	await get_tree().process_frame
	
	# Parsear la fracción
	var parts = fraction_str.split("/")
	if parts.size() != 2:
		return
		
	var numerator = int(parts[0])
	var denominator = int(parts[1])
	
	# Crear visualización circular
	create_circular_fraction_visual(numerator, denominator)

func create_circular_fraction_visual(numerator: int, denominator: int):
	# Crear un Control personalizado para dibujar la fracción circular
	var circular_visual = CircularFractionVisual.new()
	circular_visual.setup(numerator, denominator, product_color)
	circular_visual.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fraction_overlay.add_child(circular_visual)

func _on_fraction_button_pressed(fraction: String):
	# Mostrar visualización de la fracción
	show_fraction_visual(fraction)
	
	# Emitir señal con el tipo de producto y fracción seleccionada
	product_selected.emit(product_type, fraction)
	
	# Animación visual de selección
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.05, 1.05), 0.1)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.1)

# Función para limpiar la visualización (útil para resetear)
func clear_fraction_visual():
	for child in fraction_overlay.get_children():
		child.queue_free()

# Clase personalizada para dibujar fracciones circulares
class CircularFractionVisual extends Control:
	var numerator: int
	var denominator: int
	var color: Color
	
	func setup(num: int, den: int, prod_color: Color):
		numerator = num
		denominator = den
		color = prod_color
	
	func _draw():
		var center = size / 2
		var radius = min(size.x, size.y) / 2 - 10
		
		# Dibujar círculo base (fondo gris semi-transparente)
		draw_circle(center, radius, Color(0.7, 0.7, 0.7, 0.4))
		
		# Dibujar borde del círculo
		draw_arc(center, radius, 0, TAU, 64, Color.BLACK, 3.0)
		
		# Calcular el ángulo por cada sector
		var angle_per_sector = TAU / denominator
		
		# Dibujar sectores seleccionados (numerador)
		for i in range(numerator):
			var start_angle = i * angle_per_sector - PI/2  # Empezar desde arriba
			var end_angle = (i + 1) * angle_per_sector - PI/2
			
			# Dibujar sector seleccionado
			draw_sector_filled(center, radius, start_angle, end_angle, Color(0, 0.8, 0, 0.6))
		
		# Dibujar líneas divisorias para todos los sectores
		for i in range(denominator):
			var angle = i * angle_per_sector - PI/2
			var start_point = center
			var end_point = center + Vector2(cos(angle), sin(angle)) * radius
			draw_line(start_point, end_point, Color.BLACK, 2.0)
	
	func draw_sector_filled(center: Vector2, radius: float, start_angle: float, end_angle: float, sector_color: Color):
		# Dibujar un sector circular relleno
		var points = PackedVector2Array()
		points.append(center)  # Centro del círculo
		
		# Crear puntos del arco
		var segments = 32
		var angle_step = (end_angle - start_angle) / segments
		
		for i in range(segments + 1):
			var angle = start_angle + i * angle_step
			var point = center + Vector2(cos(angle), sin(angle)) * radius
			points.append(point)
		
		# Dibujar el polígono relleno
		if points.size() > 2:
			draw_colored_polygon(points, sector_color)
