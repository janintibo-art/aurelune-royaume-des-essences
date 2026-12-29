class_name Ambiance extends Node3D
# Ciel, soleil, brume : la lumiere du royaume
var env: Environment; var soleil: DirectionalLight3D
func _init() -> void:
	var we := WorldEnvironment.new(); env = Environment.new(); we.environment = env; add_child(we); var quest := Etat.finesse < 2
	var sh: Shader = load("res://shaders/ciel_dome.gdshader" if quest else "res://shaders/ciel.gdshader"); var m := ShaderMaterial.new(); ciel = m; m.shader = sh; m.set_shader_parameter("nuages", load("res://images/nuages.png")); m.set_shader_parameter("bruits", load("res://images/bruits.png"))
	if quest:
		env.background_mode = Environment.BG_COLOR; env.background_color = Color("#bfe6ff"); var d := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 350; s.height = 700; s.radial_segments = 32; s.rings = 16; d.mesh = s; d.material_override = m; d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; d.custom_aabb = AABB(Vector3.ONE * -9999, Vector3.ONE * 19998); add_child(d)
	else: var sk := Sky.new(); sk.sky_material = m; sk.radiance_size = Sky.RADIANCE_SIZE_64; sk.process_mode = Sky.PROCESS_MODE_QUALITY; env.sky = sk; env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color("#a9b9f2"); env.ambient_light_energy = 0.74; env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.fog_enabled = true; env.fog_mode = Environment.FOG_MODE_DEPTH; env.fog_light_color = Color("#a8d8f6"); env.fog_depth_begin = 30; env.fog_depth_end = 170; env.fog_density = 0.55; env.fog_sky_affect = 0.0; env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	if not quest: env.glow_enabled = true; env.glow_intensity = 0.5; env.glow_bloom = 0.04; env.glow_hdr_threshold = 1.05; env.adjustment_enabled = true; env.adjustment_saturation = 1.10; env.adjustment_contrast = 1.03
	soleil = DirectionalLight3D.new(); soleil.basis = Basis.looking_at(-Vector3(0.45, 0.72, 0.60)); soleil.light_color = Color("#fff0d2"); soleil.light_energy = 1.12; soleil.shadow_enabled = true; soleil.directional_shadow_max_distance = 26.0 if quest else 60.0; soleil.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL if quest else DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS; soleil.shadow_blur = 0.6; soleil.shadow_normal_bias = 1.2; add_child(soleil); _quest = quest
# ---------------- une lumiere par region : ambiante, brume, debut, fin, soleil, force
const P := {"lune": ["#9d9cf0", 0.66, "#3b3472", 26.0, 165.0, "#fff4e0", 1.22, 0.62], "val": ["#a9b9f2", 0.74, "#a8d8f6", 30.0, 170.0, "#fff0d2", 1.12, 0.55], "sylve": ["#9fc4e0", 0.72, "#8fd8cc", 16.0, 120.0, "#fff2c4", 1.05, 0.72], "atelier": ["#6f6ab0", 0.62, "#2a2350", 12.0, 60.0, "#8fa0ff", 0.0, 0.3], "racines": ["#8f9ad8", 0.95, "#1d3f4a", 14.0, 62.0, "#bfe8ff", 0.55, 0.85], "mines": ["#93a2e4", 0.92, "#1b2350", 13.0, 60.0, "#cfe0ff", 0.50, 0.85], "fourneau": ["#a69ad8", 0.92, "#2a2044", 14.0, 66.0, "#ffe0c8", 0.55, 0.85], "bazar": ["#b8a8e0", 0.78, "#f0cfa0", 28.0, 150.0, "#ffe2b0", 1.18, 0.55], "reserve": ["#a894d8", 0.96, "#241a38", 14.0, 62.0, "#ffd8a8", 0.55, 0.85], "felure": ["#a6a2e6", 0.98, "#1f1a40", 16.0, 74.0, "#e6e2ff", 0.60, 0.8], "encre": ["#a8a8b8", 0.92, "#5c5a68", 6.0, 44.0, "#d8d8e4", 0.55, 0.9], "encre_dedans": ["#a8a8b8", 0.95, "#22212c", 8.0, 46.0, "#d8d8e4", 0.45, 0.9], "avant": ["#c8b0d8", 0.86, "#ffd9a0", 22.0, 130.0, "#ffd48a", 1.25, 0.62], "avant_mines": ["#e0b8a8", 1.10, "#7a4a3a", 14.0, 70.0, "#ffdca0", 0.75, 0.75]}
var ciel: ShaderMaterial; var _quest := false; var ici := "val"; var vu: Array = []
func profil(id: String, vite := false) -> void:
	RenderingServer.global_shader_parameter_set("gris", 1.0 if id.begins_with("encre") else 0.0)
	if id == ici and vu.is_empty(): return
	ciel.set_shader_parameter("lune", 1.0 if id == "lune" else 0.0)
	var q: Array = P[id]; var k := 1.0 if vite else 0.03; ici = id; env.ambient_light_color = env.ambient_light_color.lerp(Color(q[0]), k); env.ambient_light_energy = lerpf(env.ambient_light_energy, q[1], k); env.fog_light_color = env.fog_light_color.lerp(Color(q[2]), k); env.fog_depth_begin = lerpf(env.fog_depth_begin, q[3], k); env.fog_depth_end = lerpf(env.fog_depth_end, q[4], k); env.fog_density = lerpf(env.fog_density, q[7], k); soleil.light_color = soleil.light_color.lerp(Color(q[5]), k); soleil.light_energy = lerpf(soleil.light_energy, q[6], k); vu = [] if absf(soleil.light_energy - q[6]) < 0.005 and absf(env.fog_depth_end - q[4]) < 0.5 else [id]
	var ferme := id in ["racines", "atelier", "mines", "fourneau", "avant_mines", "reserve", "felure", "encre_dedans"]; if ferme != dedans or ferme or id == "lune" or not vu.is_empty(): dedans = ferme; _ferme()
var dedans := false
func _ferme() -> void: # sous l'ecorce, plus de ciel
	for n in get_children(): if n is MeshInstance3D: n.visible = not dedans
	env.background_color = Color(P[ici][2] if ici != "atelier" else "#1d3f4a") if dedans else Color("#bfe6ff" if ici != "lune" else "#2a2352"); if not _quest: env.background_mode = Environment.BG_COLOR if dedans else Environment.BG_SKY
