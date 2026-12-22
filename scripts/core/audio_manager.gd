extends Node

## AudioManager (Autoload)
## Generates procedural SFX in memory (zero external files required) and provides
## drop-in hooks for future Burmese voice lines placed in res://assets/audio/voices/.

const SAMPLE_RATE := 22050
var _sfx_cache: Dictionary = {}
var _muted: bool = false


func _ready() -> void:
	_sfx_cache["attack"] = _make_tone(320.0, 140.0, 0.08, 0.25, "square")
	_sfx_cache["hit"] = _make_tone(180.0, 75.0, 0.07, 0.22, "saw")
	_sfx_cache["skill"] = _make_tone(520.0, 260.0, 0.16, 0.28, "sine")
	_sfx_cache["ult"] = _make_tone(220.0, 660.0, 0.34, 0.35, "saw")
	_sfx_cache["heal"] = _make_tone(440.0, 780.0, 0.22, 0.26, "sine")
	_sfx_cache["gold"] = _make_tone(880.0, 1320.0, 0.11, 0.22, "sine")
	_sfx_cache["level_up"] = _make_tone(523.0, 1046.0, 0.28, 0.30, "sine")
	_sfx_cache["turret"] = _make_tone(150.0, 60.0, 0.14, 0.24, "square")
	_sfx_cache["kill"] = _make_tone(330.0, 660.0, 0.24, 0.32, "square")
	_sfx_cache["victory"] = _make_tone(523.0, 1046.0, 0.55, 0.35, "sine")
	_sfx_cache["defeat"] = _make_tone(280.0, 110.0, 0.55, 0.35, "saw")


func set_muted(value: bool) -> void:
	_muted = value


func is_muted() -> bool:
	return _muted


func play_sfx(sfx_name: String, volume_db: float = -8.0) -> void:
	if _muted or not _sfx_cache.has(sfx_name):
		return
	var player := AudioStreamPlayer.new()
	player.stream = _sfx_cache[sfx_name]
	player.volume_db = volume_db
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()


## Attempts to play an optional Burmese voice line if the user drops an .ogg/.wav file into:
##   res://assets/audio/voices/<hero_id>_<event>.ogg (or .wav)
func play_hero_voice(hero_id: String, event_name: String) -> void:
	if _muted:
		return
	var base_path := "res://assets/audio/voices/%s_%s" % [hero_id, event_name]
	for ext in [".ogg", ".wav"]:
		var full_path := base_path + ext
		if ResourceLoader.exists(full_path):
			var stream := load(full_path)
			if stream is AudioStream:
				var player := AudioStreamPlayer.new()
				player.stream = stream
				player.volume_db = -3.0
				add_child(player)
				player.finished.connect(player.queue_free)
				player.play()
				return


func _make_tone(freq_start: float, freq_end: float, duration: float, amp: float, wave: String) -> AudioStreamWAV:
	var count := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(count * 2)
	var phase := 0.0
	for i in range(count):
		var t := float(i) / float(max(count - 1, 1))
		var freq := lerpf(freq_start, freq_end, t)
		phase += TAU * freq / float(SAMPLE_RATE)
		var s := 0.0
		match wave:
			"square":
				s = 1.0 if sin(phase) >= 0.0 else -1.0
			"saw":
				s = fmod(phase / PI, 2.0) - 1.0
			_:
				s = sin(phase)
		var env := (1.0 - t) * minf(t * 20.0, 1.0)
		var sample_i16 := int(clampf(s * amp * env, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, sample_i16)

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	return wav
