shader_type canvas_item;
render_mode unshaded;

uniform vec4 luz : source_color = vec4(1.0, 0.72, 0.44, 1.0);
uniform float impacto : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 bordes = abs(UV - vec2(0.5)) * 2.0;
	float esquina = smoothstep(0.46, 1.28, length(bordes));
	float resplandor = 1.0 - smoothstep(0.05, 0.76, distance(UV, vec2(0.22, 0.0)));
	vec3 sombra = mix(vec3(0.09, 0.08, 0.16), vec3(0.71, 0.16, 0.18), impacto);
	float opacidad_sombra = esquina * (0.19 + impacto * 0.32);
	float opacidad_luz = resplandor * 0.12 * (1.0 - impacto);
	float opacidad = opacidad_sombra + opacidad_luz;
	vec3 color = (sombra * opacidad_sombra + luz.rgb * opacidad_luz) / max(0.001, opacidad);
	COLOR = vec4(color, opacidad);
}
