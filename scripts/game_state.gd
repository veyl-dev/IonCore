extends Node
signal stats_changed
signal inventory_changed
signal message_requested(text: String)
signal quest_changed

var inventory: Dictionary = {"Driftwood": 0, "Basalt Shard": 0, "Ion Shard": 0, "Glowberry": 2}
var hunger: float = 100.0
var thirst: float = 100.0
var health: float = 100.0
var flint_edge_unlocked := false
var player_skin_index := 0
var quest_stage := 0
var placed_beacons: Array[Vector3] = []
var player_position := Vector3(0, 1, 7)
var player_yaw := 0.0
var elapsed: float = 0.0
var autosave_elapsed: float = 0.0
var save_path := "user://ioncore_save.cfg"

func _ready() -> void:
	load_game()
	set_process(true)

func _process(delta: float) -> void:
	elapsed += delta
	autosave_elapsed += delta
	if autosave_elapsed >= 60.0:
		autosave_elapsed = 0.0
		save_game()
	if elapsed >= 12.0:
		elapsed = 0.0
		hunger = maxf(0.0, hunger - 0.8)
		thirst = maxf(0.0, thirst - 1.2)
		if hunger <= 0.0 or thirst <= 0.0:
			health = maxf(0.0, health - 2.0)
		stats_changed.emit()

func add_item(item: String, amount: int = 1) -> void:
	inventory[item] = int(inventory.get(item, 0)) + amount
	inventory_changed.emit()

func has_items(cost: Dictionary) -> bool:
	for item in cost:
		if int(inventory.get(item, 0)) < int(cost[item]):
			return false
	return true

func spend_items(cost: Dictionary) -> void:
	for item in cost:
		inventory[item] = int(inventory.get(item, 0)) - int(cost[item])
	inventory_changed.emit()

func take_damage(amount: float) -> void:
	health = maxf(0.0, health - amount)
	var player_node := get_tree().get_first_node_in_group("player")
	if player_node != null and player_node.has_method("on_damage_feedback"):
		player_node.on_damage_feedback(amount)
	if health <= 0.0:
		health = 65.0
		hunger = maxf(25.0, hunger - 15.0)
		thirst = maxf(25.0, thirst - 15.0)
		message_requested.emit("You collapsed, then slowly recovered your strength.")
	stats_changed.emit()

func consume_berry() -> bool:
	if int(inventory.get("Glowberry", 0)) <= 0:
		message_requested.emit("No Glowberries left.")
		return false
	inventory["Glowberry"] -= 1
	hunger = minf(100.0, hunger + 18.0)
	thirst = minf(100.0, thirst + 5.0)
	inventory_changed.emit()
	stats_changed.emit()
	message_requested.emit("You ate a Glowberry.")
	return true

func craft_field_meal() -> bool:
	var cost := {"Glowberry": 2, "Driftwood": 1}
	if not has_items(cost):
		message_requested.emit("Need 2 Glowberries and 1 Driftwood.")
		return false
	spend_items(cost)
	add_item("Field Meal")
	message_requested.emit("Field Meal crafted.")
	return true

func consume_field_meal() -> bool:
	if int(inventory.get("Field Meal", 0)) <= 0:
		message_requested.emit("No Field Meals in your pack.")
		return false
	inventory["Field Meal"] -= 1
	hunger = minf(100.0, hunger + 42.0)
	thirst = minf(100.0, thirst + 18.0)
	health = minf(100.0, health + 8.0)
	inventory_changed.emit()
	stats_changed.emit()
	message_requested.emit("Field Meal consumed. You feel restored.")
	return true

func craft_flint_edge() -> bool:
	if flint_edge_unlocked:
		message_requested.emit("Flint Edge is already crafted.")
		return false
	var cost := {"Driftwood": 3, "Basalt Shard": 4}
	if not has_items(cost):
		message_requested.emit("Flint Edge needs 3 Driftwood and 4 Basalt Shards.")
		return false
	spend_items(cost)
	flint_edge_unlocked = true
	save_game()
	message_requested.emit("Flint Edge crafted. Your strikes are stronger.")
	stats_changed.emit()
	return true

func quest_objective() -> String:
	match quest_stage:
		0: return "Find Eira Venn near the Shardsfall beacon."
		1: return "First Expedition: bring 5 Driftwood, 3 Basalt Shards, and 2 Ion Shards to Eira."
		2: return "Frontier Survey: bring 2 Mireglass, 2 Cinder Ore, and 2 Auralith Bloom to Eira."
		_: return "Expedition complete. The frontier is yours to explore."

func advance_quest(next_stage: int) -> void:
	quest_stage = clampi(next_stage, 0, 3)
	quest_changed.emit()
	save_game()

func trigger_resonance() -> bool:
	if int(inventory.get("Ion Shard", 0)) < 1:
		message_requested.emit("Resonance needs 1 Ion Shard.")
		return false
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		return false
	spend_items({"Ion Shard": 1})
	var revealed := 0
	for node in get_tree().get_nodes_in_group("harvestable"):
		if node is Node3D and node.global_position.distance_to(player.global_position) <= 24.0:
			if node.is_in_group("rare_resource") and node.has_method("reveal"):
				node.reveal()
				revealed += 1
	message_requested.emit("Resonance pulse: %d rare deposits detected nearby." % revealed)
	return true

func register_beacon(position: Vector3) -> void:
	placed_beacons.append(position)
	save_game()

func unregister_beacon(position: Vector3) -> void:
	for i in range(placed_beacons.size() - 1, -1, -1):
		if placed_beacons[i].distance_to(position) < 0.2:
			placed_beacons.remove_at(i)
			break
	save_game()

func save_game() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("player", "inventory", inventory)
	cfg.set_value("player", "hunger", hunger)
	cfg.set_value("player", "thirst", thirst)
	cfg.set_value("player", "health", health)
	cfg.set_value("player", "flint_edge_unlocked", flint_edge_unlocked)
	cfg.set_value("player", "quest_stage", quest_stage)
	cfg.set_value("player", "skin_index", player_skin_index)
	cfg.set_value("world", "placed_beacons", placed_beacons)
	var player_node := get_tree().get_first_node_in_group("player") as Node3D
	if player_node != null:
		cfg.set_value("player", "position", player_node.global_position)
		cfg.set_value("player", "rotation_y", player_node.rotation.y)
	var err := cfg.save(save_path)
	if err != OK:
		push_warning("IonCore save failed: %s" % error_string(err))

func load_game() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(save_path) != OK:
		return
	inventory = cfg.get_value("player", "inventory", inventory)
	hunger = float(cfg.get_value("player", "hunger", 100.0))
	thirst = float(cfg.get_value("player", "thirst", 100.0))
	health = float(cfg.get_value("player", "health", 100.0))
	flint_edge_unlocked = bool(cfg.get_value("player", "flint_edge_unlocked", false))
	quest_stage = int(cfg.get_value("player", "quest_stage", 0))
	player_skin_index = clampi(int(cfg.get_value("player", "skin_index", 0)), 0, 5)
	player_position = cfg.get_value("player", "position", player_position)
	player_yaw = float(cfg.get_value("player", "rotation_y", player_yaw))
	if player_position.y < -5.0 or player_position.y > 20.0 or absf(player_position.x) > 48.0 or absf(player_position.z) > 48.0:
		player_position = Vector3(0, 1, 7)
	placed_beacons.clear()
	for position in cfg.get_value("world", "placed_beacons", []):
		if position is Vector3:
			placed_beacons.append(position)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		save_game()
