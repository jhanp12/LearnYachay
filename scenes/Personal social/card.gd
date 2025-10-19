extends Button

signal card_clicked(card)

# Referencias a nodos
@onready var card_back: ColorRect = $CardBack
@onready var card_image: TextureRect = $CardImage
@onready var card_label: Label = $CardLabel

# Propiedades de la carta
var card_id: String
var card_text: String
var card_type: String # "personaje" o "relacionado"
var card_texture: Texture2D
var is_flipped: bool = false
var is_matched: bool = false

# Colores para diferentes tipos
var back_color = Color(0.2, 0.3, 0.5, 1.0)  # Azul oscuro
var personaje_color = Color(0.8, 0.4, 0.2, 1.0)  # Naranja
var relacionado_color = Color(0.3, 0.6, 0.3, 1.0)  # Verde

func _ready():
	# Conectar la señal del botón (self es el botón)
	pressed.connect(_on_card_pressed)
	setup_card_appearance()

func setup_card(id: String, texture_path: String, text: String, type: String):
	card_id = id
	card_text = text
	card_type = type
	
	# Cargar textura (usar placeholder si no existe)
	if ResourceLoader.exists(texture_path):
		card_texture = load(texture_path)
	else:
		# Crear textura placeholder
		var placeholder = ImageTexture.new()
		var image = Image.create(128, 128, false, Image.FORMAT_RGB8)
		if type == "personaje":
			image.fill(personaje_color)
		else:
			image.fill(relacionado_color)
		placeholder.set_image(image)
		card_texture = placeholder
	
	setup_card_appearance()

func setup_card_appearance():
	# Configurar textura si tenemos el nodo de imagen
	if card_image and card_texture:
		card_image.texture = card_texture
	
	# Configurar texto si tenemos el label
	if card_label:
		card_label.text = card_text
	
	# Configurar color de fondo si tenemos el nodo
	if card_back:
		card_back.color = back_color
		card_back.visible = true
	
	# Inicialmente ocultar elementos del frente
	if card_image:
		card_image.visible = false
	if card_label:
		card_label.visible = false
	
	# Configurar el botón (self)
	flat = false
	add_theme_color_override("font_color", Color.WHITE)
	
	# Configurar tamaño
	custom_minimum_size = Vector2(100, 140)

func _on_card_pressed():
	if not is_matched and not is_flipped:
		card_clicked.emit(self)

func flip_card():
	if is_flipped:
		return
	
	is_flipped = true
	
	# Animación de volteo
	var tween = create_tween()
	tween.set_parallel(true)
	
	# Escalar a 0 en X (efecto de volteo)
	tween.tween_property(self, "scale:x", 0.0, 0.15)
	
	# Cuando llegue a la mitad, cambiar la imagen
	tween.tween_callback(show_front).set_delay(0.15)
	
	# Escalar de vuelta a 1
	tween.tween_property(self, "scale:x", 1.0, 0.15).set_delay(0.15)

func flip_back():
	if not is_flipped:
		return
	
	is_flipped = false
	
	# Animación de volteo hacia atrás
	var tween = create_tween()
	tween.set_parallel(true)
	
	# Escalar a 0 en X
	tween.tween_property(self, "scale:x", 0.0, 0.15)
	
	# Cambiar a reverso
	tween.tween_callback(show_back).set_delay(0.15)
	
	# Escalar de vuelta a 1
	tween.tween_property(self, "scale:x", 1.0, 0.15).set_delay(0.15)

func show_front():
	if card_back:
		card_back.visible = false
	if card_image:
		card_image.visible = true
	if card_label:
		card_label.visible = true
	
	# Cambiar color del botón según el tipo
	if card_type == "personaje":
		add_theme_color_override("font_color", personaje_color)
	else:
		add_theme_color_override("font_color", relacionado_color)

func show_back():
	if card_back:
		card_back.visible = true
	if card_image:
		card_image.visible = false
	if card_label:
		card_label.visible = false
	add_theme_color_override("font_color", Color.WHITE)

func set_matched():
	is_matched = true
	# Efecto visual para cartas emparejadas
	var tween = create_tween()
	tween.set_loops()
	tween.tween_property(self, "modulate", Color(1.2, 1.2, 1.2, 1.0), 0.5)
	tween.tween_property(self, "modulate", Color.WHITE, 0.5)
