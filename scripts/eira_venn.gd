extends StaticBody3D

const IonAudioScript = preload("res://scripts/ion_audio.gd")

func _ready() -> void:
	add_to_group("npc")
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	var collision := CollisionShape3D.new()
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)

	var body := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.42
	mesh.height = 1.8
	body.mesh = mesh
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.72, 0.55, 0.34)
	body_mat.roughness = 0.82
	body.material_override = body_mat
	body.position.y = 0.9
	add_child(body)

	var hood := MeshInstance3D.new()
	var hood_mesh := SphereMesh.new()
	hood_mesh.radius = 0.48
	hood_mesh.height = 0.65
	hood.mesh = hood_mesh
	var hood_mat := StandardMaterial3D.new()
	hood_mat.albedo_color = Color(0.12, 0.24, 0.3)
	hood.material_override = hood_mat
	hood.position.y = 1.62
	add_child(hood)

	var name_tag := Label3D.new()
	name_tag.text = "EIRA VENN  •  EXPEDITION GUIDE"
	name_tag.font_size = 36
	name_tag.pixel_size = 0.008
	name_tag.position.y = 2.35
	name_tag.modulate = Color(0.65, 0.92, 1.0)
	add_child(name_tag)

func interact() -> void:
	match GameState.quest_stage:
		0:
			GameState.advance_quest(1)
			IonAudioScript.play(self, "quest")
			GameState.message_requested.emit("Eira: The Shardsfall has changed. Help me gather supplies for the first expedition.")
		1:
			var first_expedition_cost := {"Driftwood": 5, "Basalt Shard": 3, "Ion Shard": 2}
			if not GameState.has_items(first_expedition_cost):
				GameState.message_requested.emit("Eira: I still need 5 Driftwood, 3 Basalt Shards, and 2 Ion Shards.")
				return
			GameState.spend_items(first_expedition_cost)
			GameState.add_item("Ion Lantern", 1)
			GameState.add_item("Glowberry", 3)
			GameState.advance_quest(2)
			IonAudioScript.play(self, "quest")
			GameState.message_requested.emit("Eira: Excellent. Take this Ion Lantern. Now survey the Cinderfold deposits.")
		2:
			var survey_cost := {"Mireglass": 2, "Cinder Ore": 2, "Auralith Bloom": 2}
			if not GameState.has_items(survey_cost):
				GameState.message_requested.emit("Eira: Bring me 2 Mireglass from Murkglass Fen, plus 2 Cinder Ore and 2 Auralith Bloom from Cinderfold.")
				return
			GameState.spend_items(survey_cost)
			GameState.add_item("Ion Shard", 4)
			GameState.add_item("Glowberry", 5)
			GameState.advance_quest(3)
			IonAudioScript.play(self, "quest")
			GameState.message_requested.emit("Eira: Survey complete. The frontier is open to you. Stay alert.")
		_:
			GameState.message_requested.emit("Eira: The frontier still holds secrets. Keep exploring, and trust your Resonance.")
