shader_type canvas_item;

// Parámetros configurables desde el inspector
uniform float speed : hint_range(-5.0, 5.0) = 1.0;
uniform float speed_layer_2 : hint_range(-5.0, 5.0) = 0.5;
uniform bool enable_parallax = false;
uniform sampler2D background_texture;
uniform bool use_background_layer = false;
uniform float background_speed : hint_range(-5.0, 5.0) = 0.2;

void vertex() {
	// Vertex shader básico
}

void fragment() {
	// Obtener coordenadas UV base
	vec2 base_uv = UV;
	
	// Scroll principal
	vec2 scrolled_uv = base_uv;
	scrolled_uv.x += TIME * speed;
	
	// Aplicar wrapping para repetir la textura
	scrolled_uv.x = fract(scrolled_uv.x);
	
	// Color base de la textura principal
	vec4 main_color = texture(TEXTURE, scrolled_uv);
	
	if (use_background_layer && enable_parallax) {
		// Capa de fondo con parallax
		vec2 bg_uv = base_uv;
		bg_uv.x += TIME * background_speed;
		bg_uv.x = fract(bg_uv.x);
		
		vec4 bg_color = texture(background_texture, bg_uv);
		
		// Mezclar capas (puedes ajustar el blend mode)
		main_color = mix(bg_color, main_color, main_color.a);
	}
	
	// Aplicar color final
	COLOR = main_color;
}

//void light() {
//	// Procesamiento de luz personalizado si es necesario
//}