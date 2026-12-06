extends AudioStreamPlayer3D
## Procedural low-volume ambience. Each emitter is spatial and uses no external audio files.

@export var biome_key := "shardsfall"
@export_range(20.0, 120.0, 1.0) var base_frequency := 52.0
@export_range(0.0, 0.02, 0.001) var noise_amount := 0.004

var playback: AudioStreamGeneratorPlayback
var sample_phase := 0.0
var rng := RandomNumberGenerator.new()
const MIX_RATE := 22050.0

func _ready() -> void:
	rng.randomize()
	var generator := AudioStreamGenerator.new()
	generator.mix_rate = int(MIX_RATE)
	generator.buffer_length = 0.4
	stream = generator
	volume_db = -31.0
	max_distance = 58.0
	unit_size = 14.0
	play()
	playback = get_stream_playback() as AudioStreamGeneratorPlayback

func _process(_delta: float) -> void:
	if playback == null:
		playback = get_stream_playback() as AudioStreamGeneratorPlayback
		if playback == null:
			return
	var available := playback.get_frames_available()
	for frame_index in range(available):
		sample_phase += TAU * base_frequency / MIX_RATE
		var slow_wind := sin(sample_phase * 0.18 + 0.7) * 0.012
		var tone := sin(sample_phase) * 0.008
		var overtone := sin(sample_phase * 1.47 + 1.2) * 0.0035
		var noise := rng.randf_range(-noise_amount, noise_amount)
		var sample := clampf(slow_wind + tone + overtone + noise, -0.045, 0.045)
		playback.push_frame(Vector2(sample, sample * 0.94))
