extends MeshInstance3D
## Subtle wind motion for tree crowns. No physics or extra draw calls.

@export_range(0.0, 0.12, 0.005) var sway_strength := 0.035
@export_range(0.1, 3.0, 0.05) var sway_speed := 0.82

var _clock := 0.0
var _rest_rotation := Vector3.ZERO
var _phase := 0.0

func _ready() -> void:
	_rest_rotation = rotation
	_phase = global_position.x * 0.13 + global_position.z * 0.09

func _process(delta: float) -> void:
	_clock += delta * sway_speed
	rotation.z = _rest_rotation.z + sin(_clock + _phase) * sway_strength
	rotation.x = _rest_rotation.x + cos(_clock * 0.78 + _phase) * sway_strength * 0.42
