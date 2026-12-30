extends Node
var lots := {}; var joueurs: Array[AudioStreamPlayer3D] = []; var i := 0; var mus: AudioStreamPlayer; var autre: AudioStreamPlayer; var morceau := ""; var reprises := {}; var fondus := {}   # ou en etait chaque air
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	for n in ["Bruitages", "Musique"]: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, n)
	for k in 14: var p := AudioStreamPlayer3D.new(); p.bus = "Bruitages"; p.unit_size = 14.0; p.max_distance = 60.0; p.attenuation_filter_cutoff_hz = 20500; add_child(p); joueurs.append(p)
	mus = _lecteur(); autre = _lecteur(); regler()
func _lecteur() -> AudioStreamPlayer: var p := AudioStreamPlayer.new(); p.bus = "Musique"; add_child(p); return p
func regler() -> void:
	AudioServer.set_bus_volume_db(1, linear_to_db(maxf(Etat.reglages.son, 0.001))); AudioServer.set_bus_volume_db(2, linear_to_db(maxf(Etat.reglages.musique, 0.001) * 0.8))
func flux(n: String) -> AudioStream:
	if not lots.has(n):
		lots[n] = null
		for x: String in ["ogg", "wav"]: if lots[n] == null and ResourceLoader.exists("res://sons/%s.%s" % [n, x]): lots[n] = load("res://sons/%s.%s" % [n, x])
	return lots[n]
func jouer(n: String, p := Vector3.ZERO, vol := 1.0, ton := 0.0) -> void:
	var f := flux(n)
	if f == null or not is_inside_tree(): return
	var j := joueurs[i % joueurs.size()]; i += 1; j.stream = f; j.global_position = p; j.volume_db = linear_to_db(vol); j.pitch_scale = ton if ton > 0.0 else randf_range(0.95, 1.06); j.play()
func musique(n: String) -> void: # l'ancien air s'efface pendant que le nouveau entre ; un air de promenade reprend ou il en etait, un combat repart du debut
	if n == morceau: return
	if mus.playing and not _combat(morceau): reprises[morceau] = [mus.get_playback_position(), Time.get_ticks_msec()]
	var vif := _combat(n); morceau = n; var f := flux("m_" + n); var v := mus; mus = autre; autre = v; _fondre(v, -50.0, 0.5 if vif else 1.8, true)
	if f == null: mus.stop(); return
	if f is AudioStreamWAV: f.loop_mode = AudioStreamWAV.LOOP_FORWARD; f.loop_begin = 0; f.loop_end = int(f.get_length() * f.mix_rate)
	elif f is AudioStreamOggVorbis: f.loop = true
	var t := 0.0
	if not vif and reprises.has(n) and Time.get_ticks_msec() - reprises[n][1] < 240000: t = fmod(reprises[n][0], maxf(f.get_length(), 0.1))
	mus.stream = f; mus.volume_db = -30.0; mus.play(t); _fondre(mus, 0.0, 0.15 if vif else 1.6, false)
func _combat(n: String) -> bool: return n == "guerre" or n.begins_with("combat") or n.begins_with("gardien")
func _fondre(p: AudioStreamPlayer, db: float, d: float, arret: bool) -> void:
	if fondus.has(p) and fondus[p].is_valid(): fondus[p].kill()
	var w := create_tween(); fondus[p] = w; w.tween_property(p, "volume_db", db, d); if arret: w.tween_callback(p.stop)
