extends RefCounted
## Tiny synthesized UI/gameplay tones. No external audio files or runtime downloads.

static var _stream_cache: Dictionary = {}

static func play(parent: Node, kind: String = "tap") -> void:
	if not is_instance_valid(parent):
		return
	var player := AudioStreamPlayer.new()
	player.name = "IonCore_%s_SFX" % kind
	player.stream = _get_stream(kind)
	player.volume_db = _volume_for(kind)
	player.bus = "Master"
	parent.add_child(player)
	player.finished.connect(player.queue_free)
	player.play()

static func _get_stream(kind: String) -> AudioStreamWAV:
	if _stream_cache.has(kind):
		return _stream_cache[kind] as AudioStreamWAV
	var frequency := 520.0
	var duration := 0.075
	var amplitude := 0.16
	match kind:
		"confirm":
			frequency = 740.0
			duration = 0.16
			amplitude = 0.19
		"pickup":
			frequency = 920.0
			duration = 0.12
			amplitude = 0.16
		"quest":
			frequency = 680.0
			duration = 0.24
			amplitude = 0.2
		"strike":
			frequency = 185.0
			duration = 0.11
			amplitude = 0.22
		"hit":
			frequency = 115.0
			duration = 0.13
			amplitude = 0.22
		"step":
			frequency = 92.0
			duration = 0.065
			amplitude = 0.09
		"tap":
			frequency = 560.0
			duration = 0.055
			amplitude = 0.12
	var stream := _make_tone(frequency, duration, amplitude)
	_stream_cache[kind] = stream
	return stream

static func _volume_for(kind: String) -> float:
	match kind:
		"step": return -25.0
		"tap": return -19.0
		"strike", "hit": return -13.0
		_: return -16.0

static func _make_tone(frequency: float, duration: float, amplitude: float) -> AudioStreamWAV:
	var sample_rate := 22050
	var sample_count := maxi(1, int(float(sample_rate) * duration))
	var bytes := PackedByteArray()
	bytes.resize(sample_count * 2)
	for index in range(sample_count):
		var progress := float(index) / float(sample_count)
		var envelope := pow(1.0 - progress, 2.15)
		var fundamental := sin(TAU * frequency * duration * progress)
		var overtone := sin(TAU * frequency * 2.01 * duration * progress) * 0.12
		var sample_value := int(clampi(roundi((fundamental + overtone) * envelope * amplitude * 32767.0), -32768, 32767))
		bytes[index * 2] = sample_value & 0xff
		bytes[index * 2 + 1] = (sample_value >> 8) & 0xff
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = bytes
	return stream
