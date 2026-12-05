extends Node
signal stats_changed
signal inventory_changed
signal message_requested(text: String)

var inventory: Dictionary = {"Driftwood": 0, "Basalt Shard": 0, "Ion Shard": 0, "Glowberry": 2}
var hunger: float = 100.0
var thirst: float = 100.0
var health: float = 100.0
var elapsed: float = 0.0
var save_path := "user://ioncore_save.cfg"

func _ready() -> void:
	load_game()
	set_process(true)

func _process(delta: float) -> void:
	elapsed += delta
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

func take_damage(amount: float) -> void:
	health = maxf(0.0, health - amount)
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
	if int(inventory.get("Glowberry", 0)) < 2 or int(inventory.get("Driftwood", 0)) < 1:
		message_requested.emit("Need 2 Glowberries and 1 Driftwood.")
		return false
	inventory["Glowberry"] -= 2
	inventory["Driftwood"] -= 1
	add_item("Field Meal")
	message_requested.emit("Field Meal crafted.")
	return true

func save_game() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("player", "inventory", inventory)
	cfg.set_value("player", "hunger", hunger)
	cfg.set_value("player", "thirst", thirst)
	cfg.set_value("player", "health", health)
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

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		save_game()
