global uniform vec4 heros;
uniform sampler2D bruits : repeat_enable, filter_linear_mipmap;
vec3 couleur_herbe(vec3 p) {
	float a = texture(bruits, p.xz * 0.012).r; float b = texture(bruits, p.xz * 0.035).g;
	vec3 c = mix(vec3(0.16, 0.47, 0.09), vec3(0.40, 0.68, 0.10), smoothstep(0.35, 0.62, a)); c = mix(c, vec3(0.10, 0.40, 0.17), smoothstep(0.60, 0.75, b) * 0.45);
	vec3 s = mix(vec3(0.07, 0.34, 0.22), vec3(0.22, 0.55, 0.24), smoothstep(0.35, 0.62, a)); s = mix(s, vec3(0.12, 0.40, 0.36), smoothstep(0.58, 0.74, b) * 0.6); // mousse de Sylve
	vec3 o = mix(vec3(0.42, 0.29, 0.085), vec3(0.66, 0.45, 0.13), smoothstep(0.35, 0.62, a)); o = mix(o, vec3(0.36, 0.37, 0.12), smoothstep(0.56, 0.74, b) * 0.6); // les herbes de la steppe
	c = mix(c, o, smoothstep(196.0, 214.0, p.x + (b - 0.5) * 10.0) * step(p.x, 298.5)); return mix(c, s, smoothstep(-40.0, -62.0, p.x + (b - 0.5) * 14.0));
}
