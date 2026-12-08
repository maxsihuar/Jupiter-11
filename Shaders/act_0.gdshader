shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

group_uniforms ChromaKey;
uniform float umbral : hint_range(0.0, 1.0) = 0.15;
uniform float suavizado : hint_range(0.0, 1.0) = 0.25;
uniform float despill : hint_range(0.0, 2.0) = 1.0;

group_uniforms Iluminacion_Dinamica;
// Color base cuando estás en total oscuridad (para que el casco nunca desaparezca del todo)
uniform vec4 luz_minima_casco : source_color = vec4(0.22, 0.20, 0.22, 1.0);
// Qué tanto absorbe el casco el color de las luces de la escena (0.0 = fijo, 1.0 = muy reactivo)
uniform float sensibilidad_luz : hint_range(0.0, 2.5) = 1.1;
// Multiplicador general de brillo
uniform float brillo_base : hint_range(0.0, 2.0) = 0.85;
uniform float sombra_bordes_casco : hint_range(0.0, 2.0) = 0.35;

group_uniforms Estilo_Lethal_Company;
uniform float resolucion_vertical : hint_range(120.0, 1080.0) = 420.0;
uniform float niveles_color : hint_range(4.0, 64.0) = 28.0;
uniform float intensidad_vineta : hint_range(0.0, 1.0) = 0.35;

void fragment() {
	vec2 tamanio_pantalla = 1.0 / SCREEN_PIXEL_SIZE;
	float aspecto = tamanio_pantalla.x / tamanio_pantalla.y;
	vec2 rejilla = vec2(resolucion_vertical * aspecto, resolucion_vertical);
	
	vec2 uv_pixel = floor(UV * rejilla) / rejilla;
	vec2 screen_uv_pixel = floor(SCREEN_UV * rejilla) / rejilla;

	// 1. Leer textura del casco y aplicar Chroma Key
	vec4 tex_casco = texture(TEXTURE, uv_pixel);
	float max_rb = max(tex_casco.r, tex_casco.b);
	float exceso_verde = tex_casco.g - max_rb;
	float alpha_casco = 1.0 - smoothstep(umbral, umbral + suavizado, exceso_verde);

	vec3 color_casco = tex_casco.rgb;
	if (exceso_verde > 0.0) {
		color_casco.g = mix(tex_casco.g, max_rb, clamp(despill, 0.0, 1.0));
	}

	// 2. Muestrear la luz promedio del escenario 3D (5 puntos clave del visor)
	vec3 luz_escena = texture(screen_texture, vec2(0.5, 0.5)).rgb;
	luz_escena += texture(screen_texture, vec2(0.3, 0.35)).rgb;
	luz_escena += texture(screen_texture, vec2(0.7, 0.35)).rgb;
	luz_escena += texture(screen_texture, vec2(0.3, 0.65)).rgb;
	luz_escena += texture(screen_texture, vec2(0.7, 0.65)).rgb;
	luz_escena /= 5.0;

	// 3. Calcular iluminación final del casco (luz mínima + rebote de la escena)
	vec3 iluminacion_rebote = max(luz_minima_casco.rgb, luz_escena * sensibilidad_luz);
	vec2 centro = UV - 0.5;
	float sombra_interior = clamp(1.0 - dot(centro, centro) * sombra_bordes_casco, 0.2, 1.0);
	
	color_casco *= iluminacion_rebote * brillo_base * sombra_interior;

	// 4. Leer mundo 3D y mezclar
	vec3 color_mundo = texture(screen_texture, screen_uv_pixel).rgb;
	vec3 color_final = mix(color_mundo, color_casco, tex_casco.a * alpha_casco);

	// 5. Posterización y viñeta
	color_final = floor(color_final * niveles_color + 0.5) / niveles_color;
	float vineta = 1.0 - dot(centro, centro) * intensidad_vineta * 2.0;
	color_final *= clamp(vineta, 0.0, 1.0);

	COLOR = vec4(color_final, 1.0);
}