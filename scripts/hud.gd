extends CanvasLayer

var player
var stats_label: Label
var inventory_label: Label
var quest_label: Label
var message_label: Label
var mobile_buttons: Array[Button] = []

func _ready() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	stats_label = Label.new()
	stats_label.position = Vector2(20, 18)
	stats_label.add_theme_font_size_override("font_size", 22)
	stats_label.add_theme_color_override("font_color", Color(0.78, 0.95, 1.0))
	root.add_child(stats_label)

	inventory_label = Label.new()
	inventory_label.position = Vector2(20, 82)
	inventory_label.custom_minimum_size = Vector2(600, 42)
	inventory_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inventory_label.add_theme_font_size_override("font_size", 16)
	inventory_label.add_theme_color_override("font_color", Color(0.9, 0.92, 0.94))
	root.add_child(inventory_label)

	quest_label = Label.new()
	quest_label.position = Vector2(20, 132)
	quest_label.custom_minimum_size = Vector2(570, 62)
	quest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quest_label.add_theme_font_size_override("font_size", 16)
	quest_label.add_theme_color_override("font_color", Color(0.95, 0.78, 0.46))
	root.add_child(quest_label)

	message_label = Label.new()
	message_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	message_label.position = Vector2(-260, 68)
	message_label.custom_minimum_size = Vector2(520, 48)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message_label.add_theme_font_size_override("font_size", 18)
	message_label.add_theme_color_override("font_color", Color.WHITE)
	root.add_child(message_label)

	_add_button(root, "USE / HARVEST", Vector2(-170, -220), Vector2(150, 52), func(): _player_action("interact"))
	_add_button(root, "STRIKE", Vector2(-170, -160), Vector2(150, 52), func(): _player_action("attack"))
	_add_button(root, "JUMP", Vector2(-170, -100), Vector2(150, 52), func(): _jump())
	_add_button(root, "EAT BERRY", Vector2(-330, -100), Vector2(140, 46), func(): GameState.consume_berry())
	_add_button(root, "USE MEAL", Vector2(-330, -424), Vector2(140, 46), func(): GameState.consume_field_meal())
	_add_button(root, "CRAFT MEAL", Vector2(-330, -154), Vector2(140, 46), func(): GameState.craft_field_meal())
	_add_button(root, "FLINT EDGE", Vector2(-330, -208), Vector2(140, 46), func(): GameState.craft_flint_edge())
	_add_button(root, "RESONANCE", Vector2(-330, -262), Vector2(140, 46), func(): GameState.trigger_resonance())
	_add_button(root, "LANTERN", Vector2(-330, -316), Vector2(140, 46), func(): _player_action("lantern"))
	_add_button(root, "BEACON", Vector2(-330, -370), Vector2(140, 46), func(): _player_action("beacon"))

	var joystick := TouchJoystick.new()
	joystick.anchor_left = 0.0
	joystick.anchor_right = 0.0
	joystick.anchor_top = 1.0
	joystick.anchor_bottom = 1.0
	joystick.offset_left = 30
	joystick.offset_top = -205
	joystick.offset_right = 220
	joystick.offset_bottom = -15
	root.add_child(joystick)
	joystick.moved.connect(_on_joystick)

	var look_area := TouchLook.new()
	look_area.anchor_left = 1.0
	look_area.anchor_right = 1.0
	look_area.anchor_top = 0.0
	look_area.anchor_bottom = 0.0
	look_area.offset_left = -330
	look_area.offset_right = -15
	look_area.offset_top = 80
	look_area.offset_bottom = 310
	root.add_child(look_area)
	look_area.dragged.connect(_on_look_drag)

	GameState.stats_changed.connect(_refresh)
	GameState.inventory_changed.connect(_refresh)
	GameState.quest_changed.connect(_refresh)
	GameState.message_requested.connect(_show_message)
	_refresh()

	if not OS.has_feature("mobile"):
		joystick.visible = false
		look_area.visible = false
		for button in mobile_buttons:
			button.visible = false
		message_label.text = "WASD move • Mouse look • E interact • F strike • Space jump • 1 eat • 2 meal • 3 Flint Edge • 4 use meal • R Resonance • L lantern • B beacon"

func _add_button(parent: Control, title: String, offset: Vector2, dimensions: Vector2, callback: Callable) -> void:
	var button := Button.new()
	button.text = title
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = offset.x
	button.offset_top = offset.y
	button.offset_right = offset.x + dimensions.x
	button.offset_bottom = offset.y + dimensions.y
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", _button_style(Color(0.07, 0.2, 0.27, 0.9)))
	button.add_theme_stylebox_override("pressed", _button_style(Color(0.1, 0.55, 0.62, 0.96)))
	button.pressed.connect(callback)
	parent.add_child(button)
	mobile_buttons.append(button)

func _button_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 12
	style.corner_radius_top_right = 12
	style.corner_radius_bottom_left = 12
	style.corner_radius_bottom_right = 12
	style.border_width_left = 1
	style.border_width_right = 1
	style.border_width_top = 1
	style.border_width_bottom = 1
	style.border_color = Color(0.25, 0.8, 0.9, 0.9)
	return style

func _refresh() -> void:
	if not is_instance_valid(stats_label):
		return
	stats_label.text = "IONCORE  |  HP %d   HUNGER %d   THIRST %d" % [int(GameState.health), int(GameState.hunger), int(GameState.thirst)]
	var parts: Array[String] = []
	for key in GameState.inventory:
		var amount := int(GameState.inventory[key])
		if amount > 0:
			parts.append("%s: %d" % [key, amount])
	inventory_label.text = "PACK  •  " + PackedStringArray(parts).join("   |   ")
	quest_label.text = "EXPEDITION  •  " + GameState.quest_objective()

func _show_message(text_value: String) -> void:
	message_label.text = text_value
	get_tree().create_timer(2.8).timeout.connect(func():
		if is_instance_valid(message_label) and message_label.text == text_value:
			message_label.text = ""
	)

func _player_action(action: String) -> void:
	if not is_instance_valid(player):
		return
	match action:
		"interact": player.interact()
		"attack": player.attack()
		"lantern": player.toggle_lantern()
		"beacon": player.place_beacon()

func _jump() -> void:
	if is_instance_valid(player) and player.is_on_floor():
		player.velocity.y = 5.2

func _on_joystick(value: Vector2) -> void:
	if is_instance_valid(player):
		player.touch_move = value

func _on_look_drag(delta_pixels: Vector2) -> void:
	if is_instance_valid(player):
		player.apply_look(delta_pixels)

class TouchJoystick:
	extends Control
	signal moved(value: Vector2)
	var finger := -1
	var vector := Vector2.ZERO

	func _draw() -> void:
		draw_circle(size / 2.0, 82.0, Color(0.03, 0.12, 0.17, 0.42))
		draw_arc(size / 2.0, 82.0, 0, TAU, 48, Color(0.25, 0.8, 0.9, 0.8), 3.0)
		draw_circle(size / 2.0 + vector * 48.0, 34.0, Color(0.2, 0.72, 0.82, 0.8))

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventScreenTouch:
			if event.pressed and finger == -1:
				finger = event.index
				_update_vector(event.position)
			elif not event.pressed and event.index == finger:
				finger = -1
				vector = Vector2.ZERO
				moved.emit(Vector2.ZERO)
				queue_redraw()
		elif event is InputEventScreenDrag and event.index == finger:
			_update_vector(event.position)

	func _update_vector(point: Vector2) -> void:
		vector = ((point - size / 2.0) / 65.0).limit_length(1.0)
		moved.emit(Vector2(vector.x, vector.y))
		queue_redraw()

class TouchLook:
	extends Control
	signal dragged(delta_pixels: Vector2)
	var finger := -1

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventScreenTouch:
			if event.pressed and finger == -1:
				finger = event.index
			elif not event.pressed and event.index == finger:
				finger = -1
		elif event is InputEventScreenDrag and event.index == finger:
			dragged.emit(event.relative)
