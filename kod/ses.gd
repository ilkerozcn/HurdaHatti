extends "res://kod/durum.gd"
# =====================================================================
#  HURDA HATTI — SES
#  Ses efekti sentezi, prosedürel müzik ve ayarlar.
# =====================================================================

# ================================================================ MUSIC
func start_music() -> void:
	music_calm = AudioStreamPlayer.new()
	music_fight = AudioStreamPlayer.new()
	add_child(music_calm)
	add_child(music_fight)
	music_calm.volume_db = -80.0
	music_fight.volume_db = -80.0
	music_thread = Thread.new()
	music_thread.start(_gen_music_thread)


func _gen_music_thread() -> void:
	var a := gen_music(96.0, CALM_PROG, false)
	var b := gen_music(140.0, FIGHT_PROG, true)
	call_deferred("_music_done", a, b)


func _music_done(a: AudioStreamWAV, b: AudioStreamWAV) -> void:
	music_thread.wait_to_finish()
	music_calm.stream = a
	music_fight.stream = b
	music_calm.play()
	music_fight.play()
	music_ready = true


func upd_music(delta: float) -> void:
	if not music_ready:
		return
	var base: float = [-80.0, -22.0, -13.0][int(settings.music)]
	if muted:
		base = -80.0
	var fight := state == "battle"
	music_calm.volume_db = move_toward(music_calm.volume_db, base if not fight else -80.0, delta * 50.0)
	music_fight.volume_db = move_toward(music_fight.volume_db, base if fight else -80.0, delta * 50.0)


func midi(m: int) -> float:
	return 440.0 * pow(2.0, (m - 69) / 12.0)


func gen_music(bpm: float, prog: Array, fight: bool) -> AudioStreamWAV:
	var rate := 16000
	var step_len := int(rate * 60.0 / bpm / 4.0)
	var steps := prog.size() * 16
	var n := steps * step_len
	var data := PackedByteArray()
	data.resize(n * 2)
	var g := RandomNumberGenerator.new()
	g.seed = 1234 if fight else 77
	var mel: Array = []
	var motif: Array = []
	for i in 16:
		motif.append(g.randi_range(0, 2) if g.randf() < (0.6 if fight else 0.4) else -1)
	for st in steps:
		var sb := st % 16
		var chord: Array = prog[st / 16]
		var m: int = motif[sb]
		if st >= 64 and g.randf() < 0.3:
			m = g.randi_range(-1, 2)
		mel.append(chord[m] + 12 + (12 if fight and sb % 8 == 6 else 0) if m >= 0 else -1)
	var pb := 0.0
	var pa := 0.0
	var pl := 0.0
	var pk := 0.0
	var lead_f := 0.0
	var b_age := 9.0
	var a_age := 9.0
	var l_age := 9.0
	var k_age := 9.0
	var s_age := 9.0
	var h_age := 9.0
	var dt := 1.0 / rate
	var idx := 0
	for st in steps:
		var sb := st % 16
		var chord: Array = prog[st / 16]
		var bass_on := (sb % 2 == 0) if fight else (sb % 4 == 0 or sb == 10)
		var bass_f := midi(chord[0] - 12 if fight else chord[0] - 24)
		if fight and sb % 4 == 2:
			bass_f *= 2.0
		var arp_f := midi(chord[(sb if fight else sb / 2) % 3] + 12)
		if bass_on:
			b_age = 0.0
		if fight or sb % 2 == 0:
			a_age = 0.0
		if mel[st] >= 0:
			lead_f = midi(mel[st])
			l_age = 0.0
		if (sb % 4 == 0) if fight else (sb % 8 == 0):
			k_age = 0.0
			pk = 0.0
		if fight and sb % 8 == 4:
			s_age = 0.0
		if (sb % 2 == 1) if fight else (sb % 4 == 2):
			h_age = 0.0
		for i in step_len:
			var v := 0.0
			pb += bass_f * dt
			v += (absf(fmod(pb, 1.0) * 4.0 - 2.0) - 1.0) * 0.24 * exp(-b_age * 3.0)
			pa += arp_f * dt
			v += (1.0 if fmod(pa, 1.0) < 0.25 else -1.0) * 0.04 * exp(-a_age * 14.0)
			if lead_f > 0.0:
				pl += lead_f * dt
				if fight:
					v += (1.0 if fmod(pl, 1.0) < 0.5 else -1.0) * 0.05 * exp(-l_age * 5.0)
				else:
					v += (absf(fmod(pl, 1.0) * 4.0 - 2.0) - 1.0) * 0.12 * exp(-l_age * 2.5)
			if k_age < 0.2:
				pk += (45.0 + 110.0 * exp(-k_age * 35.0)) * dt
				v += sin(TAU * pk) * 0.42 * exp(-k_age * 14.0)
			if s_age < 0.18:
				v += (g.randf() * 2.0 - 1.0) * 0.15 * exp(-s_age * 22.0)
			if h_age < 0.05:
				v += (g.randf() * 2.0 - 1.0) * 0.05 * exp(-h_age * 90.0)
			b_age += dt
			a_age += dt
			l_age += dt
			k_age += dt
			s_age += dt
			h_age += dt
			data.encode_s16(idx * 2, int(clampf(v * 0.8, -1.0, 1.0) * 30000.0))
			idx += 1
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = rate
	s.stereo = false
	s.data = data
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_begin = 0
	s.loop_end = n
	return s


func apply_settings() -> void:
	var vols := [-80.0, -16.0, -7.0]
	for pl in players:
		pl.volume_db = vols[int(settings.sfx)]
	if not autotest and shot_dir == "":
		var want := DisplayServer.WINDOW_MODE_FULLSCREEN if settings.full else DisplayServer.WINDOW_MODE_WINDOWED
		var cur := DisplayServer.window_get_mode()
		var is_full := cur == DisplayServer.WINDOW_MODE_FULLSCREEN or cur == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
		if settings.full != is_full:
			if Engine.is_embedded_in_editor():
				if settings.full:
					show_banner("Editör içinde tam ekran olmaz. Oyunu ayrı pencerede çalıştır.", C_RED)
			else:
				DisplayServer.window_set_mode(want)
	for k in settings:
		save_data["set_" + k] = settings[k]
	write_save()


# ================================================================ SOUND
func build_sfx() -> void:
	var spec := {
		"click": [[880.0], 0.05, "sq", 0.18, 1.0],
		"tick": [[1400.0], 0.02, "sq", 0.08, 1.0],
		"stop": [[220.0], 0.08, "sq", 0.25, 0.6],
		"coin": [[988.0, 1319.0], 0.14, "sq", 0.2, 1.0],
		"win": [[523.0, 659.0, 784.0, 1047.0], 0.36, "sq", 0.2, 1.0],
		"level": [[523.0, 659.0, 784.0, 1047.0, 1319.0, 1568.0], 0.55, "tri", 0.4, 1.0],
		"shot": [[3000.0], 0.05, "noise", 0.12, 0.3],
		"zap": [[6000.0], 0.12, "noise", 0.16, 1.0],
		"hit": [[1500.0], 0.04, "noise", 0.14, 0.5],
		"boom": [[900.0], 0.4, "noise", 0.4, 0.15],
		"hurt": [[160.0], 0.16, "sq", 0.25, 0.6],
		"bad": [[330.0, 220.0], 0.22, "sq", 0.2, 1.0],
		"wave": [[392.0, 523.0, 659.0], 0.4, "tri", 0.4, 1.0],
		"melt": [[200.0], 0.25, "sq", 0.2, 4.0],
		"heal": [[660.0, 880.0], 0.12, "tri", 0.18, 1.0],
		"lose": [[392.0, 330.0, 262.0, 196.0], 0.9, "tri", 0.4, 1.0],
		"lever": [[200.0, 140.0], 0.2, "sq", 0.22, 0.7],
		"brand": [[659.0, 831.0, 988.0, 1319.0], 0.5, "tri", 0.32, 1.0],   # marka hattı akoru
		"skill": [[440.0, 660.0, 990.0], 0.28, "sq", 0.22, 1.25],
	}
	for k in spec:
		var s: Array = spec[k]
		sounds[k] = gen_sound(s[0], s[1], s[2], s[3], s[4])
	for i in 14:
		var pl := AudioStreamPlayer.new()
		pl.volume_db = -8.0
		add_child(pl)
		players.append(pl)


func gen_sound(freqs: Array, dur: float, typ: String, vol: float, slide: float) -> AudioStreamWAV:
	var rate := 22050
	var n := int(rate * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	var phase := 0.0
	var hold := 0.0
	var g := RandomNumberGenerator.new()
	g.seed = 99
	var hold_n := 0
	for i in n:
		var tt := float(i) / n
		var seg := mini(int(tt * freqs.size()), freqs.size() - 1)
		var f: float = freqs[seg] * lerpf(1.0, slide, tt)
		phase += f / rate
		var v := 0.0
		match typ:
			"sq":
				v = 1.0 if fmod(phase, 1.0) < 0.5 else -1.0
			"tri":
				v = absf(fmod(phase, 1.0) * 4.0 - 2.0) - 1.0
			"noise":
				hold_n -= 1
				if hold_n <= 0:
					hold = g.randf() * 2.0 - 1.0
					hold_n = maxi(1, int(rate / maxf(f, 1.0)))
				v = hold
		var env := minf(1.0, i / (rate * 0.004)) * pow(1.0 - tt, 2.0)
		data.encode_s16(i * 2, int(clampf(v * env * vol, -1.0, 1.0) * 32000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = rate
	s.stereo = false
	s.data = data
	return s


func sfx(k: String) -> void:
	if muted or int(settings.sfx) == 0 or not sounds.has(k):
		return
	if sound_cd.get(k, 0.0) > 0.0:
		return
	sound_cd[k] = 0.05 if k in ["shot", "hit", "zap", "heal"] else 0.02
	var pl: AudioStreamPlayer = players[player_i]
	player_i = (player_i + 1) % players.size()
	pl.stream = sounds[k]
	pl.play()
