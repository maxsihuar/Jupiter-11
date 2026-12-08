shader_type canvas_item;
render_mode blend_add; // Proyecta la estática como luz/interferencia sobre el visor

uniform float pixel_resolution = 160.0; // Tamaño del grano pixelado (bájalo para píxeles más gruesos)
uniform float velocidad_estatica = 35.0; // Rapidez del ruido blanco
uniform float intensidad_lineas : hint_range(0.0, 1.0) = 0.45; // Bandas horizontales de interferencia
uniform vec3 tinte_alucinacion : source_color = vec3(1.0, 0.35, 0.3); // Tono rojizo/ámbar de la cabina

// Función matemática para generar ruido blanco pseudoaleatorio sin necesitar textura externa
float ruido_blanco(vec2 uv) {
	return fract(sin(dot(uv, vec2(12.9898, 78.233))) * 43758.5453123);
}

void fragment() {
	// 1. Cuadrícula pixelada estilo PS1
	vec2 grid = vec2(pixel_resolution, pixel_resolution * 0.75);
	vec2 uv_pixel = floor(UV * grid) / grid;
	
	// 2. Semilla de tiempo cuantizada para que parpadee a fotogramas retro
	float t = floor(TIME * velocidad_estatica);
	float estatica = ruido_blanco(uv_pixel + vec2(t * 0.13, t * 0.71));
	
	// 3. Banda horizontal de interferencia que sube/baja por el visor
	float banda = sin(uv_pixel.y * 18.0 - TIME * 9.0) * 0.5 + 0.5;
	banda = smoothstep(0.75, 1.0, banda) * intensidad_lineas;
	
	// 4. Viñeta para que el ruido sea más fuerte en los bordes del casco y deje ver el centro
	vec2 centro = UV - 0.5;
	float vineta = smoothstep(0.15, 0.75, length(centro));
	
	// Combinar ruido blanco con el tinte de la cabina
	float valor_ruido = clamp((estatica * 0.75 + banda) * (0.4 + vineta), 0.0, 1.0);
	vec3 color_final = mix(vec3(valor_ruido), valor_ruido * tinte_alucinacion, 0.65);
	
	// Multiplica por COLOR.a para obedecer el fade-in/fade-out de tu script Sanity_bar
	COLOR = vec4(color_final, valor_ruido * COLOR.a);
}