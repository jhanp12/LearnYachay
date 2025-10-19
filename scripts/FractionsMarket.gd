extends Control

@onready var customer_request_label: Label = $UI/CustomerPanel/customer_request_label
@onready var score_label: Label = $UI/ScorePanel/ScoreLabel
@onready var feedback_label: Label = $UI/FeedbackPanel/FeedbackLabel
@onready var next_customer_button: Button = $UI/NextCustomerButton

# Referencias a productos
@onready var cheese_product = $MarketStand/Products/CheeseProduct
@onready var bread_product = $MarketStand/Products/BreadProduct
@onready var pizza_product = $MarketStand/Products/PizzaProduct
@onready var cake_product = $MarketStand/Products/CakeProduct
@onready var exit_button: Button = $ExitButton
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

# Variables del juego
var current_customer = {}
var score = 0
var customers_served = 0
var max_customers = 10

# Datos de productos y fracciones posibles
var products_data = {
	"queso": {
		"fractions": ["1/4", "1/2", "3/4", "1/8", "3/8", "5/8"],
		"name": "queso",
		"color": Color.YELLOW
	},
	"pan": {
		"fractions": ["1/3", "2/3", "1/6", "1/2", "1/4"],
		"name": "pan",
		"color": Color.SANDY_BROWN
	},
	"pizza": {
		"fractions": ["1/8", "2/8", "3/8", "4/8", "1/4", "1/2"],
		"name": "pizza",
		"color": Color.ORANGE_RED
	},
	"torta": {
		"fractions": ["1/6", "2/6", "3/6", "1/3", "2/3", "1/2"],
		"name": "torta",
		"color": Color.PINK
	}
}

func _ready():
	setup_game()
	generate_customer_request()
	connect_product_signals()
	exit_button.pressed.connect(_on_exit_button_pressed)
	# Iniciar con animación normal
	animated_sprite_2d.play("Normal")
	
func setup_game():
	score = 0
	customers_served = 0
	update_score_display()
	feedback_label.text = "¡Bienvenido al Mercado de Fracciones!"
	next_customer_button.pressed.connect(_on_next_customer_pressed)
	
func _on_exit_button_pressed():
	var exit_tween = create_tween()
	exit_tween.tween_property(self, "modulate", Color.TRANSPARENT, 0.5)
	exit_tween.tween_callback(func(): get_tree().change_scene_to_file("res://scenes/matematicas/matematicas.tscn"))

func connect_product_signals():
	# Conectar señales de los productos
	cheese_product.product_selected.connect(_on_product_selected)
	bread_product.product_selected.connect(_on_product_selected)
	pizza_product.product_selected.connect(_on_product_selected)
	cake_product.product_selected.connect(_on_product_selected)

func hide_all_products():
	# Ocultar todos los productos
	cheese_product.visible = false
	bread_product.visible = false
	pizza_product.visible = false
	cake_product.visible = false

func show_requested_product(product_name: String):
	# Primero ocultar todos los productos
	hide_all_products()
	
	# Mostrar solo el producto solicitado
	match product_name:
		"queso":
			cheese_product.visible = true
		"pan":
			bread_product.visible = true
		"pizza":
			pizza_product.visible = true
		"torta":
			cake_product.visible = true

func generate_customer_request():
	if customers_served >= max_customers:
		end_game()
		return
	
	# Generar pedido aleatorio
	var product_names = products_data.keys()
	var random_product = product_names[randi() % product_names.size()]
	var product_info = products_data[random_product]
	var random_fraction = product_info.fractions[randi() % product_info.fractions.size()]
	
	current_customer = {
		"product": random_product,
		"fraction": random_fraction,
		"fraction_decimal": fraction_to_decimal(random_fraction)
	}
	
	# Mostrar solo el producto solicitado
	show_requested_product(random_product)
	
	# Mostrar pedido del cliente
	var customer_texts = [
		"¡Hola! Quiero %s de %s, por favor.",
		"Buenos días, necesito %s de %s.",
		"¿Me puedes dar %s de %s?",
		"Quisiera comprar %s de %s."
	]
	
	var customer_text = customer_texts[randi() % customer_texts.size()]
	customer_request_label.text = customer_text % [random_fraction, random_product]
	
	# Mostrar botón para siguiente cliente (inicialmente oculto)
	next_customer_button.visible = false

func fraction_to_decimal(fraction_str: String) -> float:
	var parts = fraction_str.split("/")
	if parts.size() == 2:
		return float(parts[0]) / float(parts[1])
	return 0.0

func _on_product_selected(product_type: String, selected_fraction: String):
	# Verificar si la selección es correcta
	var is_correct = (product_type == current_customer.product and 
					 selected_fraction == current_customer.fraction)
	
	if is_correct:
		score += 10
		customers_served += 1
		feedback_label.text = "¡Excelente! Has dado la fracción correcta de %s." % current_customer.product
		feedback_label.modulate = Color.GREEN
		
		# Reproducir animación de felicidad
		animated_sprite_2d.play("Felicidad 1")
		
		# Mostrar animación de éxito
		show_success_animation()
	else:
		feedback_label.text = "Oops, necesitaba %s de %s. ¡Inténtalo de nuevo!" % [current_customer.fraction, current_customer.product]
		feedback_label.modulate = Color.RED
		
		# Mantener animación normal en respuesta incorrecta
		animated_sprite_2d.play("Normal")
		
		# Mostrar animación de error
		show_error_animation()
	
	update_score_display()
	
	# Mostrar botón para siguiente cliente después de un momento
	await get_tree().create_timer(2.0).timeout
	next_customer_button.visible = true

func show_success_animation():
	# Animación simple de éxito
	var tween = create_tween()
	tween.tween_property(feedback_label, "scale", Vector2(1.2, 1.2), 0.3)
	tween.tween_property(feedback_label, "scale", Vector2(1.0, 1.0), 0.3)

func show_error_animation():
	# Animación simple de error
	var tween = create_tween()
	tween.tween_property(feedback_label, "rotation", 0.1, 0.1)
	tween.tween_property(feedback_label, "rotation", -0.1, 0.1)
	tween.tween_property(feedback_label, "rotation", 0.0, 0.1)

func update_score_display():
	score_label.text = "Puntos: %d | Clientes: %d/%d" % [score, customers_served, max_customers]

func _on_next_customer_pressed():
	clear_all_fraction_visuals()
	animated_sprite_2d.play("Normal")
	generate_customer_request()
	feedback_label.text = ""
	feedback_label.modulate = Color.WHITE

func clear_all_fraction_visuals():
	# Limpiar visualización de fracciones en todos los productos
	if cheese_product and cheese_product.has_method("clear_fraction_visual"):
		cheese_product.clear_fraction_visual()
	if bread_product and bread_product.has_method("clear_fraction_visual"):
		bread_product.clear_fraction_visual()
	if pizza_product and pizza_product.has_method("clear_fraction_visual"):
		pizza_product.clear_fraction_visual()
	if cake_product and cake_product.has_method("clear_fraction_visual"):
		cake_product.clear_fraction_visual()

func end_game():
	# Al finalizar el juego, mostrar todos los productos nuevamente (opcional)
	show_all_products()
	
	customer_request_label.text = "¡Felicitaciones! Has completado el mercado."
	feedback_label.text = "Puntuación final: %d puntos" % score
	feedback_label.modulate = Color.GOLD
	next_customer_button.text = "Volver al Menú"
	next_customer_button.visible = true
	# Aquí puedes agregar lógica para volver al menú principal

func show_all_products():
	# Función auxiliar para mostrar todos los productos (útil para el final del juego)
	cheese_product.visible = true
	bread_product.visible = true
	pizza_product.visible = true
	cake_product.visible = true
