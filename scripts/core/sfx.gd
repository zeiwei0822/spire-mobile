extends Node
## Autoload "Sfx": tiny procedurally generated sound effects (no audio assets needed).

const RATE := 22050
var streams: Dictionary = {}
var players: Array[AudioStreamPlayer] = []
var muted: bool = false
var sfx_level := 8    # 0..10
var music_level := 8  # 0..10
var _next: int = 0
var music_player: AudioStreamPlayer
var tracks: Dictionary = {}
var current_track := ""
const MRATE := 11025

func _ready() -> void:
	for i in 4:
		var p := AudioStreamPlayer.new()
		p.volume_db = -8.0
		add_child(p)
		players.append(p)
	music_player = AudioStreamPlayer.new()
	music_player.volume_db = -17.0
	add_child(music_player)
	streams["card"] = _tone(500.0, 700.0, 0.07, 0.5, 0.0)
	streams["hit"] = _tone(180.0, 60.0, 0.14, 0.9, 0.55)
	streams["block"] = _tone(900.0, 500.0, 0.10, 0.5, 0.25)
	streams["heal"] = _seq([[520.0, 0.07], [660.0, 0.07], [780.0, 0.10]])
	streams["click"] = _tone(700.0, 700.0, 0.03, 0.4, 0.0)
	streams["buy"] = _seq([[880.0, 0.05], [1175.0, 0.09]])
	streams["win"] = _seq([[523.0, 0.12], [659.0, 0.12], [784.0, 0.12], [1047.0, 0.30]])
	streams["lose"] = _seq([[392.0, 0.20], [330.0, 0.20], [262.0, 0.20], [196.0, 0.45]])

## Background music: "calm" (menus/map) or "battle". Tracks are synthesized on first use.
func music(track: String) -> void:
	current_track = track
	if muted or track == "":
		music_player.stop()
		return
	if not tracks.has(track):
		tracks[track] = _make_track(track)
	if music_player.stream != tracks[track] or not music_player.playing:
		music_player.stream = tracks[track]
		music_player.play()

## Apply sfx_level / music_level (0..10) to the players.
func apply_levels() -> void:
	for p in players:
		p.volume_db = _db(-8.0, sfx_level)
	music_player.volume_db = _db(-17.0, music_level)

func _db(base: float, level: int) -> float:
	if level <= 0:
		return -80.0
	return base + 20.0 * log(float(level) / 8.0) / log(10.0)

func set_muted(m: bool) -> void:
	muted = m
	music(current_track)

func _make_track(kind: String) -> AudioStreamWAV:
	var battle := kind == "battle"
	var bpm := 132.0 if battle else 84.0
	var chords: Array = [[57, 60, 64], [53, 57, 60], [48, 52, 55], [55, 59, 62]] if not battle else [[50, 53, 57], [46, 50, 53], [48, 52, 55], [45, 49, 52]]
	var beat := 60.0 / bpm
	var bar := beat * 4.0
	var n := int(MRATE * bar * chords.size())
	var buf := PackedFloat32Array()
	buf.resize(n)
	var steps_per_bar := 16 if battle else 8
	var step_len := bar / steps_per_bar
	for ci in chords.size():
		var ch: Array = chords[ci]
		var t0 := ci * bar
		# sustained pad (root, fifth up an octave) for the whole bar
		for note in [ch[0] - 12, ch[2]]:
			_add_note(buf, t0, bar, _midi(note), 0.10, 0.25, 0.25)
		for s in steps_per_bar:
			var nt: int = ch[s % 3] + (12 if (s % 6) >= 3 else 0) + 12
			_add_note(buf, t0 + s * step_len, step_len * (1.4 if not battle else 1.0), _midi(nt), 0.16 if not battle else 0.12, 0.02, 0.85)
			if battle and s % 2 == 0:
				_add_note(buf, t0 + s * step_len, step_len * 1.8, _midi(ch[0] - 12), 0.22, 0.02, 0.8)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		data.encode_s16(i * 2, int(clampf(buf[i], -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = MRATE
	w.data = data
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_begin = 0
	w.loop_end = n
	return w

func _midi(m: int) -> float:
	return 440.0 * pow(2.0, (m - 69) / 12.0)

## Add a soft note (sine + octave harmonic) to the float buffer; `attack` is the fraction of the note spent fading in.
func _add_note(buf: PackedFloat32Array, start: float, dur: float, freq: float, vol: float, attack: float, decay: float) -> void:
	var i0 := int(start * MRATE)
	var cnt := int(dur * MRATE)
	for k in cnt:
		var idx := i0 + k
		if idx >= buf.size():
			idx -= buf.size()  # wrap so the loop is seamless
		var t := float(k) / cnt
		var env := minf(t / maxf(attack, 0.001), 1.0) * pow(1.0 - t, 1.0 + decay * 2.0)
		var ph := TAU * freq * float(k) / MRATE
		buf[idx] += (sin(ph) + 0.35 * sin(ph * 2.0)) * vol * env

func play(id: String) -> void:
	if muted or not streams.has(id):
		return
	var p := players[_next]
	_next = (_next + 1) % players.size()
	p.stream = streams[id]
	p.play()

func _samples(f0: float, f1: float, dur: float, vol: float, noise: float) -> PackedByteArray:
	var n := int(RATE * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	var phase := 0.0
	for i in n:
		var t := float(i) / n
		phase += TAU * lerpf(f0, f1, t) / RATE
		var s := sin(phase) * (1.0 - noise) + randf_range(-1.0, 1.0) * noise
		s *= vol * pow(1.0 - t, 2.0)
		data.encode_s16(i * 2, int(clampf(s, -1.0, 1.0) * 32767.0))
	return data

func _wav(data: PackedByteArray) -> AudioStreamWAV:
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.data = data
	return w

func _tone(f0: float, f1: float, dur: float, vol: float, noise: float) -> AudioStreamWAV:
	return _wav(_samples(f0, f1, dur, vol, noise))

func _seq(notes: Array) -> AudioStreamWAV:
	var data := PackedByteArray()
	for n in notes:
		data.append_array(_samples(float(n[0]), float(n[0]), float(n[1]), 0.5, 0.0))
	return _wav(data)
