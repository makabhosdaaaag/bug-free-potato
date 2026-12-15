extends Node

const SAMPLE_RATE := 22050
var music_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer
var current_music := ""
var return_to_game := false
var music_volume := 0.55
var sfx_volume := 0.75
var sfx_streams: Dictionary = {}
var music_streams: Dictionary = {}


func _ready() -> void:
	music_volume = SaveSystem.music_volume
	sfx_volume = SaveSystem.sfx_volume
	_add_audio_bus("Music")
	_add_audio_bus("SFX")
	music_player = AudioStreamPlayer.new()
	music_player.name = "MusicPlayer"
	music_player.bus = "Music"
	add_child(music_player)
	sfx_player = AudioStreamPlayer.new()
	sfx_player.name = "SFXPlayer"
	sfx_player.bus = "SFX"
	add_child(sfx_player)
	for key in ["menu", "attack", "energy", "enemy", "boss", "victory", "defeat", "click"]:
		sfx_streams[key] = _make_tone(
			float(
				{
					"menu": 440,
					"attack": 180,
					"energy": 620,
					"enemy": 100,
					"boss": 72,
					"victory": 523,
					"defeat": 140,
					"click": 760
				}[key]
			),
			0.18 if key != "boss" else 0.42
		)
	set_music_volume(music_volume)
	set_sfx_volume(sfx_volume)
	play_music("menu")


func _add_audio_bus(bus_name: String) -> void:
	var index := AudioServer.get_bus_index(bus_name)
	if index >= 0:
		return
	AudioServer.add_bus()
	index = AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, bus_name)
	AudioServer.set_bus_send(index, "Master")


func _make_tone(frequency: float, duration: float) -> AudioStreamWAV:
	var sample_count := int(SAMPLE_RATE * duration)
	var bytes := PackedByteArray()
	bytes.resize(sample_count * 2)
	for i in range(sample_count):
		var t := float(i) / SAMPLE_RATE
		var envelope := minf(1.0, t * 36.0) * maxf(0.0, 1.0 - t / duration)
		var value := sin(TAU * frequency * t) * 0.26 + sin(TAU * frequency * 1.51 * t) * 0.08
		var sample := int(clampi(roundi(value * envelope * 32767.0), -32768, 32767))
		bytes.encode_s16(i * 2, sample)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = bytes
	return stream


func _make_music(boss: bool) -> AudioStreamWAV:
	var duration := 8.0
	var sample_count := int(SAMPLE_RATE * duration)
	var bytes := PackedByteArray()
	bytes.resize(sample_count * 2)
	var root := 55.0 if boss else 65.41
	for i in range(sample_count):
		var t := float(i) / SAMPLE_RATE
		var beat := fmod(t, 2.0)
		var pulse := 0.72 + 0.28 * sin(TAU * 0.5 * t)
		var value := (
			sin(TAU * root * t) * 0.12
			+ sin(TAU * root * 1.5 * t) * 0.07
			+ sin(TAU * root * 2.0 * t) * 0.045
		)
		value += (
			sin(TAU * root * (4.0 if boss else 3.0) * t) * 0.025 * (1.0 if beat < 0.25 else 0.25)
		)
		var sample := int(clampi(roundi(value * pulse * 32767.0), -32768, 32767))
		bytes.encode_s16(i * 2, sample)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = bytes
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = sample_count
	return stream


func play_music(track: String) -> void:
	if current_music == track and music_player.playing:
		return
	current_music = track
	var stream_key := "boss" if track == "boss" else "ambient"
	if not music_streams.has(stream_key):
		music_streams[stream_key] = _make_music(track == "boss")
	music_player.stream = music_streams[stream_key]
	music_player.play()


func play_sfx(kind: String) -> void:
	if sfx_streams.has(kind):
		sfx_player.stream = sfx_streams[kind]
		sfx_player.play()


func set_music_volume(value: float) -> void:
	music_volume = clampf(value, 0.0, 1.0)
	var index := AudioServer.get_bus_index("Music")
	if index >= 0:
		AudioServer.set_bus_volume_db(index, linear_to_db(maxf(music_volume, 0.001)))
		AudioServer.set_bus_mute(index, music_volume <= 0.001)


func set_sfx_volume(value: float) -> void:
	sfx_volume = clampf(value, 0.0, 1.0)
	var index := AudioServer.get_bus_index("SFX")
	if index >= 0:
		AudioServer.set_bus_volume_db(index, linear_to_db(maxf(sfx_volume, 0.001)))
		AudioServer.set_bus_mute(index, sfx_volume <= 0.001)
