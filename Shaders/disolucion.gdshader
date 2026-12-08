
shader_type canvas_item;

uniform float progreso : hint_range(0.0, 1.0) = 0.0;
uniform float tamano_pixel : hint_range(4.0, 64.0) = 16.0;

float aleatorio(vec2 celda) {
	return fract(sin(dot(celda, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 pantalla = 1.0 / SCREEN_PIXEL_SIZE;
	vec2 celda = floor(SCREEN_UV * pantalla / tamano_pixel);

	float valor = aleatorio(celda);
	float opacidad = step(valor, progreso);

	if (progreso <= 0.0) {
		opacidad = 0.0;
	}

	COLOR = vec4(0.0, 0.0, 0.0, opacidad);
}
