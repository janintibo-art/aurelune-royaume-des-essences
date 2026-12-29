// lumiere d'anime : ombre nette et bleutee, bord eclaire
void light() {
	float d = dot(NORMAL, LIGHT) * 0.5 + 0.5;
	if (LIGHT_IS_DIRECTIONAL) {
		float o = min(d, mix(0.25, 1.0, ATTENUATION));
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * (smoothstep(seuil - doux, seuil + doux, o) * 0.86 + smoothstep(0.72, 0.95, o) * 0.14);
		float r = 1.0 - max(dot(NORMAL, VIEW), 0.0);
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * smoothstep(0.62, 0.72, r) * smoothstep(0.45, 0.8, o) * bord;
	} else DIFFUSE_LIGHT += LIGHT_COLOR / PI * (ATTENUATION * smoothstep(0.15, 0.75, d) * 0.7 + smoothstep(0.10, 0.16, ATTENUATION * d) * 0.25);
}
