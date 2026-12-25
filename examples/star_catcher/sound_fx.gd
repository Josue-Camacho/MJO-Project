class_name StarCatcherAudio
extends Node
## Lightweight procedural sound effects generator using in-memory AudioStreamWAV buffers.

const MIX_RATE := 22050
const POOL_SIZE := 6

var muted := false

var _players: Array[AudioStreamPlayer] = []
var _next_player := 0
var _streams: Dictionary = {}
var _enabled := true


func _ready() -> void:
	# Skip heavy synthesis if audio output is Dummy (e.g. headless tests)
	_enabled = AudioServer.get_driver_name() != "Dummy"
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.volume_db = -6.0
		add_child(p)
		_players.append(p)
	if _enabled:
		_build_streams()


func set_muted(value: bool) -> void:
	muted = value


func play_sfx(sfx_name: String, pitch_scale := 1.0, volume_offset_db := 0.0) -> void:
	if muted or not _enabled or not _streams.has(sfx_name):
		return
	var player := _players[_next_player]
	_next_player = (_next_player + 1) % _players.size()
	player.stream = _streams[sfx_name]
	player.pitch_scale = clampf(pitch_scale, 0.5, 2.2)
	player.volume_db = -6.0 + volume_offset_db
	player.play()


func _build_streams() -> void:
	_streams["star"] = _make_sweep(620.0, 1180.0, 0.11, 0.35, "sine")
	_streams["gold_star"] = _make_arpeggio([784.0, 1046.5, 1318.5, 1568.0], 0.055, 0.36)
	_streams["powerup"] = _make_sweep(380.0, 1040.0, 0.24, 0.32, "triangle")
	_streams["shield_break"] = _make_sweep(880.0, 210.0, 0.22, 0.38, "saw_noise")
	_streams["hit"] = _make_noise_boom(0.28, 170.0, 52.0, 0.45)
	_streams["level_up"] = _make_arpeggio([523.25, 659.25, 783.99, 1046.5], 0.07, 0.32)
	_streams["new_record"] = _make_arpeggio([587.33, 739.99, 880.0, 1174.66, 1479.98], 0.075, 0.36)
	_streams["game_over"] = _make_arpeggio([440.0, 392.0, 329.63, 246.94], 0.13, 0.34)
	_streams["click"] = _make_sweep(560.0, 740.0, 0.045, 0.22, "triangle")
	_streams["heart"] = _make_arpeggio([523.25, 783.99, 1046.5], 0.06, 0.34)
	_streams["coin"] = _make_arpeggio([987.77, 1318.51, 1975.53], 0.055, 0.34)
	_streams["buy"] = _make_arpeggio([587.33, 880.0, 1174.66, 1760.0], 0.065, 0.35)
	_streams["error"] = _make_sweep(260.0, 150.0, 0.14, 0.28, "triangle")
	_streams["explosion_8bit"] = _make_explosion_8bit(0.68, 0.52)
	_streams["laser"] = _make_sweep(980.0, 320.0, 0.085, 0.16, "triangle")
	_streams["super_laser"] = _make_sweep(1320.0, 260.0, 0.18, 0.28, "saw_noise")
	_streams["boss_warning"] = _make_arpeggio([220.0, 185.0, 220.0, 185.0], 0.11, 0.34)
	_streams["victory"] = _make_arpeggio([523.25, 659.25, 783.99, 1046.5, 1318.5], 0.09, 0.36)


func _finish_wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		var s := clampf(samples[i], -1.0, 1.0)
		var pcm := int(round(s * 32767.0))
		data.encode_s16(i * 2, pcm)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.data = data
	return wav


func _sample_wave(phase: float, kind: String) -> float:
	match kind:
		"triangle":
			return 2.0 * absf(2.0 * (phase - floorf(phase + 0.5))) - 1.0
		"saw_noise":
			var saw := 2.0 * (phase - floorf(phase + 0.5))
			return saw * 0.65 + (randf() * 2.0 - 1.0) * 0.35
		_:
			return sin(phase * TAU)


func _make_sweep(f0: float, f1: float, duration: float, amp: float, kind: String) -> AudioStreamWAV:
	var count := int(MIX_RATE * duration)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var phase := 0.0
	for i in count:
		var t := float(i) / float(maxi(count - 1, 1))
		var freq := lerpf(f0, f1, t)
		phase += freq / float(MIX_RATE)
		var env := (1.0 - t) * (1.0 - t)
		if t < 0.06:
			env *= t / 0.06
		samples[i] = _sample_wave(phase, kind) * amp * env
	return _finish_wav(samples)


func _make_arpeggio(notes: Array, note_duration: float, amp: float) -> AudioStreamWAV:
	var note_samples := int(MIX_RATE * note_duration)
	var total := note_samples * notes.size()
	var samples := PackedFloat32Array()
	samples.resize(total)
	var phase := 0.0
	for n in notes.size():
		var freq := float(notes[n])
		for j in note_samples:
			var t := float(j) / float(maxi(note_samples - 1, 1))
			phase += freq / float(MIX_RATE)
			var env := (1.0 - t * 0.72)
			if t < 0.08:
				env *= t / 0.08
			samples[n * note_samples + j] = (sin(phase * TAU) * 0.75 + sin(phase * TAU * 2.0) * 0.25) * amp * env
	return _finish_wav(samples)


func _make_noise_boom(duration: float, f0: float, f1: float, amp: float) -> AudioStreamWAV:
	var count := int(MIX_RATE * duration)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var phase := 0.0
	for i in count:
		var t := float(i) / float(maxi(count - 1, 1))
		var freq := lerpf(f0, f1, t)
		phase += freq / float(MIX_RATE)
		var env := pow(1.0 - t, 1.8)
		var tone := sin(phase * TAU) * 0.55
		var noise := (randf() * 2.0 - 1.0) * 0.45 * (1.0 - t * 0.5)
		samples[i] = (tone + noise) * amp * env
	return _finish_wav(samples)


func _make_explosion_8bit(duration: float, amp: float) -> AudioStreamWAV:
	# Authentic retro 8-bit explosion: stepped LFSR-style noise + pitch-dropping square bass, quantized.
	var count := int(MIX_RATE * duration)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var lfsr := 0x7FFF
	var noise_val := 1.0
	var noise_accum := 0.0
	var bass_phase := 0.0
	for i in count:
		var t := float(i) / float(maxi(count - 1, 1))
		# Noise clock drops from crisp crunch to deep rumble
		var noise_rate := lerpf(5800.0, 620.0, pow(t, 0.7))
		noise_accum += noise_rate / float(MIX_RATE)
		while noise_accum >= 1.0:
			noise_accum -= 1.0
			var bit := ((lfsr >> 0) ^ (lfsr >> 1)) & 1
			lfsr = (lfsr >> 1) | (bit << 14)
			noise_val = 1.0 if (lfsr & 1) == 1 else -1.0
		# Falling retro square-wave boom
		var bass_freq := lerpf(165.0, 34.0, pow(t, 0.6))
		bass_phase += bass_freq / float(MIX_RATE)
		var bass_sq := 1.0 if fmod(bass_phase, 1.0) < 0.5 else -1.0
		# Punchy decay envelope with slight micro-stutter for crunch
		var env := pow(1.0 - t, 1.45)
		if t < 0.015:
			env *= t / 0.015
		var raw := (noise_val * 0.68 + bass_sq * 0.32 * (1.0 - t * 0.4)) * env
		# 4-bit quantization (16 discrete steps) for genuine 8-bit character
		var quantized := roundf(raw * 8.0) / 8.0
		samples[i] = quantized * amp
	return _finish_wav(samples)
