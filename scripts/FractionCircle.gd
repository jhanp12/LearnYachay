extends Control

var circle_radius = 100
var numerator = 1
var denominator = 4
var filled_color = Color(0.3, 0.7, 0.9, 0.8)  # Azul semi-transparente
var empty_color = Color(0.9, 0.9, 0.9, 0.6)   # Gris claro
var border_color = Color(0.2, 0.2, 0.2, 1.0)  # Negro para bordes
var center_position: Vector2

func _ready():
	custom_minimum_size = Vector2(circle_radius * 2 + 20, circle_radius * 2 + 20)
	center_position = Vector2(circle_radius + 10, circle_radius + 10)
	
	# Animación de entrada
	animate_entrance()

func animate_entrance():
	scale = Vector2(0.1, 0.1)
	rotation = PI
	
	var tween = create_tween()
	tween.set_parallel(true)
	
	# Escala suave con rebote
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	# Rotación suave
	tween.tween_property(self, "rotation", 0.0, 0.5).set_ease(Tween.EASE_OUT)
	
	# Efecto de brillo al aparecer
	modulate = Color.TRANSPARENT
	tween.tween_property(self, "modulate", Color.WHITE, 0.4)

func setup_fraction(num: int, den: int):
	numerator = num
	denominator = den
	queue_redraw()
	
	# Animación de llenado progresivo
	animate_fill()

func animate_fill():
	# Crear efecto de llenado gradual de los segmentos
	var original_num = numerator
	numerator = 0
	
	var tween = create_tween()
	
	for i in range(original_num):
		tween.tween_callback(func(): 
			numerator += 1
			queue_redraw()
		).set_delay(i * 0.3)
		tween.tween_interval(0.1)

func _draw():
	# Dibujar círculo base (fondo)
	draw_circle(center_position, circle_radius, Color.WHITE)
	draw_arc(center_position, circle_radius, 0, TAU, 64, border_color, 3)
	
	# Calcular ángulo por segmento
	var angle_per_segment = TAU / denominator
	
	# Dibujar cada segmento
	for i in range(denominator):
		var start_angle = i * angle_per_segment - PI/2  # Empezar desde arriba
		var end_angle = (i + 1) * angle_per_segment - PI/2
		
		# Determinar color del segmento
		var segment_color = empty_color if i >= numerator else filled_color
		
		# Dibujar segmento
		draw_circle_segment(center_position, circle_radius, start_angle, end_angle, segment_color)
		
		# Dibujar líneas separadoras
		draw_separator_line(center_position, circle_radius, start_angle)
	
	# Dibujar borde exterior final
	draw_arc(center_position, circle_radius, 0, TAU, 64, border_color, 4)
	
	# Dibujar punto central
	draw_circle(center_position, 3, border_color)

func draw_circle_segment(center: Vector2, radius: float, start_angle: float, end_angle: float, color: Color):
	# Crear polígono para el segmento
	var points = PackedVector2Array()
	points.append(center)  # Punto central
	
	# Añadir puntos del arco
	var segments = 32
	var angle_step = (end_angle - start_angle) / segments
	
	for i in range(segments + 1):
		var angle = start_angle + i * angle_step
		var point = center + Vector2(cos(angle), sin(angle)) * radius
		points.append(point)
	
	# Dibujar el polígono relleno
	draw_colored_polygon(points, color)
	
	# Dibujar borde del segmento
	draw_polyline(points, border_color, 2)

func draw_separator_line(center: Vector2, radius: float, angle: float):
	var start_point = center
	var end_point = center + Vector2(cos(angle), sin(angle)) * radius
	draw_line(start_point, end_point, border_color, 2)

# Añadir efectos visuales adicionales
func add_sparkle_effect():
	# Efecto de brillos para hacer más atractivo
	var sparkle_count = 5
	
	for i in range(sparkle_count):
		var sparkle_pos = center_position + Vector2(
			randf_range(-circle_radius * 0.8, circle_radius * 0.8),
			randf_range(-circle_radius * 0.8, circle_radius * 0.8)
		)
		
		# Verificar si está dentro del círculo
		if sparkle_pos.distance_to(center_position) <= circle_radius * 0.9:
			draw_sparkle(sparkle_pos)

func draw_sparkle(pos: Vector2):
	var sparkle_size = randf_range(3, 8)
	var sparkle_color = Color.YELLOW
	sparkle_color.a = randf_range(0.6, 1.0)
	
	# Dibujar estrella simple
	var points = PackedVector2Array()
	for i in range(8):
		var angle = i * PI / 4
		var radius = sparkle_size if i % 2 == 0 else sparkle_size * 0.4
		points.append(pos + Vector2(cos(angle), sin(angle)) * radius)
	
	draw_colored_polygon(points, sparkle_color)

# Función para destacar segmentos específicos (opcional)
func highlight_segments(segments_to_highlight: Array):
	# Crear efecto de parpadeo en segmentos específicos
	var tween = create_tween()
	tween.set_loops(3)
	
	for segment in segments_to_highlight:
		tween.tween_callback(func(): 
			# Cambiar temporalmente el color del segmento
			queue_redraw()
		)
		tween.tween_interval(0.5)

# Animación de éxito cuando se responde correctamente
func animate_success():
	var tween = create_tween()
	tween.set_parallel(true)
	
	# Efecto de brillo dorado
	tween.tween_property(self, "modulate", Color.GOLD, 0.3)
	tween.tween_property(self, "modulate", Color.WHITE, 0.3).set_delay(0.3)
	
	# Rotación de celebración
	tween.tween_property(self, "rotation", rotation + PI * 2, 0.8).set_ease(Tween.EASE_OUT)
	
	# Escala de celebración
	tween.tween_property(self, "scale", Vector2(1.2, 1.2), 0.2)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.2).set_delay(0.2)

# Animación de error
func animate_error():
	var tween = create_tween()
	tween.set_parallel(true)
	
	# Efecto rojizo
	tween.tween_property(self, "modulate", Color.LIGHT_CORAL, 0.2)
	tween.tween_property(self, "modulate", Color.WHITE, 0.2).set_delay(0.2)
	
	# Temblor
	var original_pos = position
	for i in range(6):
		tween.tween_property(self, "position", original_pos + Vector2(randf_range(-5, 5), randf_range(-5, 5)), 0.05)
	tween.tween_property(self, "position", original_pos, 0.1)
