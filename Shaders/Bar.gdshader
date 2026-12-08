shader_type canvas_item;
render_mode blend_add; // Hace que brille sobre el cristal del visor

// Baja este valor (ej. 96.0 o 128.0) para hacer los píxeles más gruesos estilo PSX
uniform float pixel_resolution = 128.0;
uniform float glass_opacity : hint_range(0.1, 1.0) = 0.85;

void fragment() {
	// Pixela la barra para igualar la resolución retro del 3D
	vec2 grid = vec2(pixel_resolution);
	vec2 snapped_uv = floor(UV * grid) / grid;
	
	vec4 tex = texture(TEXTURE, snapped_uv);
	
	// Líneas horizontales de pantalla CRT
	float scanline = mod(floor(UV.y * pixel_resolution), 2.0) == 0.0 ? 1.0 : 0.75;
	
	COLOR = vec4(tex.rgb * scanline, tex.a * glass_opacity);
}