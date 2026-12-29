class_name Flaque extends Node3D
# Une flaque qui colle : le caramel de Haru (amie) brule et ralentit les creatures ; la glu des gluaux ralentit Haru.
var jeu; var amie := false; var r := 3.0; var duree := 5.0; var t := 0.0; var bat := 0.0; var m: MeshInstance3D
static func nombre(j: Node) -> int: return j.get_tree().get_nodes_in_group("flaques").size()
func _ready() -> void:
	add_to_group("flaques"); process_mode = PROCESS_MODE_PAUSABLE; m = MeshInstance3D.new(); var d := CylinderMesh.new(); d.top_radius = 1.0; d.bottom_radius = 1.0; d.height = 0.04; d.radial_segments = 28; d.rings = 1; m.mesh = d; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var k := StandardMaterial3D.new(); k.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; k.albedo_color = Color(0.92, 0.42, 0.08, 0.78) if amie else Color(0.66, 0.80, 0.16, 0.72); k.roughness = 0.12; k.emission_enabled = amie; k.emission = Color(0.8, 0.25, 0.02); m.material_override = k; add_child(m); m.scale = Vector3(0.05, 1, 0.05)
func _physics_process(dt: float) -> void:
	t += dt; bat -= dt; var e := r * minf(1.0, t * 4.0) * clampf((duree - t) * 2.0, 0.02, 1.0); m.scale = Vector3(e * (1.0 + 0.02 * sin(t * 5.0)), 1.0, e * (1.0 + 0.02 * cos(t * 4.3)))
	if t >= duree or not jeu.joue: queue_free(); return
	if amie:
		var coup := bat <= 0.0; if coup: bat = 0.5; Fx.gerbe(jeu, global_position + Vector3(randf_range(-1, 1), 0.1, randf_range(-1, 1)) * r * 0.5, Color("#ffb84a"), 4, 2.0, 0.07, 0.5, 2.0)
		for o in jeu.vivants(): if o is Ennemi and Vector2(o.global_position.x - global_position.x, o.global_position.z - global_position.z).length() < e + o.large and absf(o.global_position.y - global_position.y) < 1.5: o.englue = 0.3; if coup: o._blesser(Etat.force() * 0.22, Color("#ff9a3a"))
	else:
		var h: Heros = jeu.heros; var d := h.global_position - global_position; if Vector2(d.x, d.z).length() < e and absf(d.y) < 0.5: h.englue = 0.2
