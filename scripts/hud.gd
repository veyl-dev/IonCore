extends CanvasLayer
var player
var stats_label: Label
var inventory_label: Label
var message_label: Label\nvar quest_label: Label
var joystick: Control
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
	inventory_label.position = Vector2(20, 108)
	inventory_label.add_theme_font_size_override("font_size", 17)
	inventory_label.add_theme_color_override("font_color", Color(0.9, 0.92, 0.94))
	root.add_child(inventory_label)
	message_label = Label.new()
	message_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	message_label.position = Vector2(-220, 72)
	message_label.custom_minimum_size = Vector2(440, 36)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.add_theme_font_size_override("font_size", 19)
	root.add_child(message_label)
	_make_button(root, "USE / HARVEST", Vector2(-170, -145), Vector2(150, 58), func(): if is_instance_valid(player): player.interact())
	_make_button(root, "STRIKE", Vector2(-170, -78), Vector2(150, 54), func(): if is_instance_valid(player): player.attack())
	_make_button(root, "JUMP", Vector2(-335, -80), Vector2(110, 54), func(): if is_instance_valid(player) and player.is_on_floor(): player.velocity.y = 5.2)
	_make_button(root, "EAT", Vector2(20, -78), Vector2(90, 48), func(): GameState.consume_berry())
	_make_button(root, "CRAFT MEAL", Vector2(20, -135), Vector2(130, 48), func(): GameState.craft_field_meal())\n\t_make_button(root, "FLINT EDGE", Vector2(20, -192), Vector2(130, 48), func(): GameState.craft_flint_edge())\n\t_make_button(root, "RESONANCE", Vector2(-170, -210), Vector2(150, 48), func(): GameState.trigger_resonance())\n\t_make_button(root, "LANTERN", Vector2(-170, -265), Vector2(150, 48), func(): if is_instance_valid(player): player.toggle_lantern())
	joystick = TouchJoystick.new()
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
	look_area.offset_left = -320
	look_area.offset_right = -20
	look_area.offset_top = 90
	look_area.offset_bottom = 390
	look_area.dragged.connect(_on_look_drag)
	root.add_child(look_area)
	GameState.stats_changed.connect(_refresh)
	GameState.inventory_changed.connect(_refresh)
	GameState.message_requested.connect(_show_message)
	_refresh()
	if not OS.has_feature("mobile"):
		joystick.visible = false
		look_area.visible = false
		for action_button in mobile_buttons:
			action_button.visible = false
		message_label.text = "WASD move  •  Mouse look  •  E harvest  •  F strike  •  Space jump"

func _make_button(parent: Control, text_value: String, offset: Vector2, dimensions: Vector2, callback: Callable) -> void:
	var button := Button.new()
	button.text = text_value
	button.size = dimensions
	button.position = Vector2(get_viewport().get_visible_rect().size.x + offset.x, get_viewport().get_visible_rect().size.y + offset.y)
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = offset.x
	button.offset_top = offset.y
	button.offset_right = offset.x + dimensions.x
	button.offset_bottom = offset.y + dimensions.y
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", _button_style(Color(0.07, 0.2, 0.27, 0.88)))
	button.add_theme_stylebox_override("pressed", _button_style(Color(0.1, 0.55, 0.62, 0.95)))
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
	for key in GameState.inventory.keys():
		var amount := int(GameState.inventory[key])
		if amount > 0:
			parts.append("%s: %d" % [key, amount])
	inventory_label.text = "PACK  •  " + PackedStringArray(parts).join("   |   ")\n\tquest_label.text = "EXPEDITION  •  " + GameState.quest_objective()

func _show_message(text_value: String) -> void:
	message_label.text = text_value
	get_tree().create_timer(2.8).timeout.connect(func(): if is_instance_valid(message_label) and message_label.text == text_value: message_label.text = "")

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
