extends Node3D
## Loads deterministic terrain tiles around the player. Unloading is handled by the next streaming milestone.

const ChunkScript = preload("res://scripts/world_chunk.gd")

var target: Node3D
var generator
var chunk_size := 24.0
var load_radius := 2
var unload_radius := 3
var resolution := 8
var update_timer := 0.0
var last_center := Vector2i(2147483647, 2147483647)
var loaded_chunks: Dictionary = {}

func setup(player_target: Node3D, world_generator) -> void:
	target = player_target
	generator = world_generator
	resolution = 6 if OS.has_feature("mobile") else 10
	_refresh_chunks()

func _process(delta: float) -> void:
	if not is_instance_valid(target):
		return
	update_timer -= delta
	if update_timer > 0.0:
		return
	update_timer = 0.45
	var center := Vector2i(floori(target.global_position.x / chunk_size), floori(target.global_position.z / chunk_size))
	if center != last_center:
		_refresh_chunks()

func _refresh_chunks() -> void:
	if not is_instance_valid(target) or generator == null:
		return
	var center := Vector2i(floori(target.global_position.x / chunk_size), floori(target.global_position.z / chunk_size))
	last_center = center
	for offset_x in range(-load_radius, load_radius + 1):
		for offset_z in range(-load_radius, load_radius + 1):
			var coord := Vector2i(center.x + offset_x, center.y + offset_z)
			if _inside_handcrafted_start(coord):
				continue
			var key := "%d:%d" % [coord.x, coord.y]
			if loaded_chunks.has(key):
				continue
			var chunk: Node3D = ChunkScript.new()
			chunk.call("build_chunk", coord, chunk_size, resolution, generator)
			add_child(chunk)
			loaded_chunks[key] = chunk

	# Hysteresis prevents chunks flickering at the load boundary.
	var keys_to_unload: Array[String] = []
	for key_variant in loaded_chunks.keys():
		var key := String(key_variant)
		var chunk_node := loaded_chunks[key] as Node3D
		if not is_instance_valid(chunk_node):
			keys_to_unload.append(key)
			continue
		var chunk_coord: Vector2i = chunk_node.get_meta("chunk_coord", Vector2i.ZERO)
		var distance_x := absi(chunk_coord.x - center.x)
		var distance_z := absi(chunk_coord.y - center.y)
		if distance_x > unload_radius or distance_z > unload_radius:
			chunk_node.queue_free()
			keys_to_unload.append(key)
	for key in keys_to_unload:
		loaded_chunks.erase(key)

func _inside_handcrafted_start(coord: Vector2i) -> bool:
	var center_x := (float(coord.x) + 0.5) * chunk_size
	var center_z := (float(coord.y) + 0.5) * chunk_size
	return absf(center_x) < 50.0 and absf(center_z) < 50.0
