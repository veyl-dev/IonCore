extends CanvasLayer

const LobbyBackdropScript = preload("res://scripts/lobby_backdrop.gd")
const Palette = preload("res://scripts/ion_palette.gd")
const IonUIThemeScript = preload("res://scripts/ion_ui_theme.gd")
const IonAudioScript = preload("res://scripts/ion_audio.gd")

var player
var shared_ui_theme: Theme
var vitals_display: VitalDisplay
var inventory_label: Label
var quest_label: Label
var quest_panel: PanelContainer
var message_label: Label
var minimap: MiniMap
var mobile_buttons: Array[Button] = []
var touch_controls: Array[Control] = []
var menu_layer: Control
var hud_root: Control
var lobby_backdrop: Control
var play_button: Button
var inventory_panel: PanelContainer
var inventory_details_label: Label
var hotbar_buttons: Array[Button] = []
var selected_hotbar_slot := 0
var selected_skin := 0

const SKIN_COLORS: Array[Color] = [
	Color("#58c9d8"), Color("#d99b65"), Color("#b88be8"),
	Color("#83c69a"), Color("#e2d9c5"), Color("#d66d76")
]
const SKIN_NAMES := ["GLACIER", "EMBER", "VIOLET", "WILDBLOOM", "ASHEN", "CRIMSON"]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
	shared_ui_theme = IonUIThemeScript.create_theme()
	_build_hud()
	_build_touch_controls()
	_build_main_menu()
	menu_layer.theme = shared_ui_theme
	hud_root.visible = false
	hud_root.process_mode = Node.PROCESS_MODE_DISABLED
	lobby_backdrop.set_process(true)
	GameState.stats_changed.connect(_refresh)
	GameState.inventory_changed.connect(_refresh)
	GameState.quest_changed.connect(_refresh)
	GameState.message_requested.connect(_show_message)
	_refresh()
	if not OS.has_feature("mobile"):
		for button in mobile_buttons:
			button.visible = false
		for control in touch_controls:
			control.visible = false
		message_label.text = "WASD move  •  Mouse look  •  E interact  •  F strike  •  Space jump  •  1–4 items  •  R resonance  •  L lantern  •  B beacon"

func _build_hud() -> void:
	hud_root = Control.new()
	var root := hud_root
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	root.theme = shared_ui_theme
	add_child(root)

	var top_panel := PanelContainer.new()
	top_panel.position = Vector2(22, 18)
	top_panel.custom_minimum_size = Vector2(340, 108)
	top_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.015, 0.045, 0.065, 0.82), Color(0.18, 0.68, 0.76, 0.75)))
	root.add_child(top_panel)
	var stats_column := VBoxContainer.new()
	stats_column.add_theme_constant_override("separation", 5)
	top_panel.add_child(stats_column)
	vitals_display = VitalDisplay.new()
	vitals_display.custom_minimum_size = Vector2(306, 72)
	stats_column.add_child(vitals_display)
	inventory_label = _label(12, Color("#b8d2d8"))
	stats_column.add_child(inventory_label)

	quest_panel = PanelContainer.new()
	quest_panel.position = Vector2(22, 132)
	quest_panel.custom_minimum_size = Vector2(424, 54)
	quest_panel.add_theme_stylebox_override("panel", _panel_style(Palette.GLASS_DARK, Palette.GLASS_EDGE))
	root.add_child(quest_panel)
	var quest_row := HBoxContainer.new()
	quest_row.add_theme_constant_override("separation", 10)
	quest_panel.add_child(quest_row)
	var quest_icon := _label(20, Palette.AMBER)
	quest_icon.text = "✧"
	quest_row.add_child(quest_icon)
	var quest_text_column := VBoxContainer.new()
	quest_text_column.add_theme_constant_override("separation", 1)
	quest_row.add_child(quest_text_column)
	var quest_heading := _label(10, Palette.CYAN)
	quest_heading.text = "ACTIVE EXPEDITION"
	quest_text_column.add_child(quest_heading)
	quest_label = _label(13, Color("#e6f6f8"))
	quest_label.custom_minimum_size = Vector2(360, 24)
	quest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quest_text_column.add_child(quest_label)

	message_label = _label(17, Color("#ffffff"))
	message_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	message_label.position = Vector2(-240, 24)
	message_label.custom_minimum_size = Vector2(480, 42)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(message_label)

	minimap = MiniMap.new()
	minimap.player_ref = player
	minimap.anchor_left = 1.0
	minimap.anchor_right = 1.0
	minimap.anchor_top = 0.0
	minimap.anchor_bottom = 0.0
	minimap.offset_left = -174
	minimap.offset_top = 18
	minimap.offset_right = -22
	minimap.offset_bottom = 170
	root.add_child(minimap)

	var pack_button := Button.new()
	pack_button.text = "PACK"
	pack_button.anchor_left = 1.0
	pack_button.anchor_right = 1.0
	pack_button.anchor_top = 0.0
	pack_button.anchor_bottom = 0.0
	pack_button.offset_left = -190
	pack_button.offset_top = 180
	pack_button.offset_right = -112
	pack_button.offset_bottom = 220
	_style_button(pack_button, Color("#174552"))
	pack_button.pressed.connect(_toggle_inventory)
	root.add_child(pack_button)

	var pause_button := Button.new()
	pause_button.text = "PAUSE"
	pause_button.anchor_left = 1.0
	pause_button.anchor_right = 1.0
	pause_button.anchor_top = 0.0
	pause_button.anchor_bottom = 0.0
	pause_button.offset_left = -100
	pause_button.offset_top = 180
	pause_button.offset_right = -22
	pause_button.offset_bottom = 220
	_style_button(pause_button, Color("#174552"))
	pause_button.pressed.connect(open_pause_menu)
	root.add_child(pause_button)

	inventory_panel = PanelContainer.new()
	inventory_panel.anchor_left = 1.0
	inventory_panel.anchor_right = 1.0
	inventory_panel.anchor_top = 0.0
	inventory_panel.anchor_bottom = 0.0
	inventory_panel.offset_left = -260
	inventory_panel.offset_top = 230
	inventory_panel.offset_right = -22
	inventory_panel.offset_bottom = 430
	inventory_panel.visible = false
	inventory_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.012, 0.035, 0.052, 0.94), Color("#55d4e5")))
	root.add_child(inventory_panel)
	var inventory_column := VBoxContainer.new()
	inventory_column.add_theme_constant_override("separation", 6)
	inventory_panel.add_child(inventory_column)
	var inventory_title := _label(14, Color("#7edce8"))
	inventory_title.text = "FIELD PACK / INVENTORY"
	inventory_column.add_child(inventory_title)
	inventory_details_label = _label(13, Color("#d9f7fa"))
	inventory_details_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inventory_column.add_child(inventory_details_label)

	_build_hotbar(root)

func _build_touch_controls() -> void:
	var root := get_child(0) as Control
	# Primary thumb arc: interact, strike, and jump.
	_add_button(root, "◎", Vector2(-176, -184), Vector2(58, 58), func(): _player_action("interact"), "INTERACT")
	_add_button(root, "⚔", Vector2(-108, -136), Vector2(66, 66), func(): _player_action("attack"), "STRIKE")
	_add_button(root, "↑", Vector2(-54, -70), Vector2(58, 58), func(): _jump(), "JUMP")

	# Utility ring sits just inside the main action arc.
	_add_button(root, "✧", Vector2(-258, -190), Vector2(48, 48), func(): GameState.trigger_resonance(), "RESONANCE PULSE")
	_add_button(root, "◈", Vector2(-316, -140), Vector2(48, 48), func(): _player_action("beacon"), "FIELD BEACON")
	_add_button(root, "☼", Vector2(-258, -88), Vector2(48, 48), func(): _player_action("lantern"), "ION LANTERN")

	# Quick-use and crafting buttons form a compact lower arc above the hotbar.
	_add_button(root, "✚", Vector2(-370, -76), Vector2(44, 44), func(): GameState.consume_field_meal(), "USE FIELD MEAL")
	_add_button(root, "●", Vector2(-420, -76), Vector2(44, 44), func(): GameState.consume_berry(), "EAT GLOWBERRY")
	_add_button(root, "⚒", Vector2(-370, -128), Vector2(44, 44), func(): GameState.craft_field_meal(), "CRAFT FIELD MEAL")
	_add_button(root, "◇", Vector2(-420, -128), Vector2(44, 44), func(): GameState.craft_flint_edge(), "CRAFT FLINT EDGE")

	var joystick := TouchJoystick.new()
	joystick.anchor_left = 0.0
	joystick.anchor_right = 0.0
	joystick.anchor_top = 1.0
	joystick.anchor_bottom = 1.0
	joystick.offset_left = 26
	joystick.offset_top = -194
	joystick.offset_right = 210
	joystick.offset_bottom = -10
	root.add_child(joystick)
	touch_controls.append(joystick)
	joystick.moved.connect(_on_joystick)

	var look_area := TouchLook.new()
	look_area.anchor_left = 0.45
	look_area.anchor_right = 1.0
	look_area.anchor_top = 0.25
	look_area.anchor_bottom = 1.0
	look_area.offset_left = 0
	look_area.offset_right = -165
	look_area.offset_top = 0
	look_area.offset_bottom = -205
	look_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(look_area)
	touch_controls.append(look_area)
	look_area.dragged.connect(_on_look_drag)

func _build_main_menu() -> void:
	menu_layer = Control.new()
	menu_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(menu_layer)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.008, 0.025, 0.04, 0.78)
	menu_layer.add_child(shade)

	lobby_backdrop = Control.new()
	lobby_backdrop.set_script(LobbyBackdropScript)
	lobby_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lobby_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_layer.add_child(lobby_backdrop)

	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var compact_layout := viewport_size.x < 980.0 or viewport_size.y > viewport_size.x
	var panel_width := minf(430.0, viewport_size.x - 28.0)
	var left := PanelContainer.new()
	left.anchor_left = 0.5 if compact_layout else 0.07
	left.anchor_right = 0.5 if compact_layout else 0.07
	left.anchor_top = 0.05 if compact_layout else 0.12
	left.anchor_bottom = 0.95 if compact_layout else 0.88
	left.offset_left = -panel_width * 0.5 if compact_layout else 0.0
	left.offset_right = panel_width * 0.5 if compact_layout else 430.0
	left.add_theme_stylebox_override("panel", _panel_style(Color(0.012, 0.035, 0.052, 0.94), Color(0.18, 0.72, 0.82, 0.85)))
	menu_layer.add_child(left)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 9 if compact_layout else 14)
	left.add_child(content)

	var eyebrow := _label(13, Color("#7edce8"))
	eyebrow.text = "A SURVIVAL FRONTIER"
	content.add_child(eyebrow)
	var title := _label(42 if compact_layout else 48, Color("#e7fbff"))
	title.text = "IONCORE"
	content.add_child(title)
	var subtitle := _label(15, Color("#b3cbd2"))
	subtitle.text = "THE SHARDSFALL EXPEDITION"
	content.add_child(subtitle)
	var rule := HSeparator.new()
	content.add_child(rule)
	var intro := _label(14, Color("#c4d9df"))
	intro.text = "A lost frontier. An awakening beneath the earth.\nSurvive, explore, and uncover what the shards remember."
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(intro)

	var preview := CharacterPreview.new()
	preview.custom_minimum_size = Vector2(0, 96 if compact_layout else 126)
	preview.skin_color = SKIN_COLORS[GameState.player_skin_index]
	content.add_child(preview)

	var skin_title := _label(13, Color("#7edce8"))
	skin_title.text = "CHARACTER APPEARANCE"
	content.add_child(skin_title)
	var skin_name := _label(13, Color("#d9f7fa"))
	skin_name.text = SKIN_NAMES[GameState.player_skin_index]
	var skin_row := HBoxContainer.new()
	skin_row.add_theme_constant_override("separation", 8)
	content.add_child(skin_row)
	for i in range(SKIN_COLORS.size()):
		var swatch := Button.new()
		swatch.custom_minimum_size = Vector2(36, 34) if compact_layout else Vector2(43, 38)
		swatch.text = "●"
		swatch.add_theme_color_override("font_color", SKIN_COLORS[i])
		swatch.add_theme_font_size_override("font_size", 24)
		var swatch_border := SKIN_COLORS[i] if i == GameState.player_skin_index else Color("#315c66")
		swatch.add_theme_stylebox_override("normal", _panel_style(Color(0.025, 0.075, 0.09, 1), swatch_border))
		swatch.tooltip_text = SKIN_NAMES[i] + " appearance"
		swatch.pressed.connect(func(): _select_skin(i, preview, skin_name))
		skin_row.add_child(swatch)
	content.add_child(skin_name)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(spacer)
	play_button = Button.new()
	play_button.text = "▶    ENTER THE FRONTIER"
	play_button.custom_minimum_size = Vector2(0, 52 if compact_layout else 58)
	_style_button(play_button, Color("#126a79"))
	play_button.pressed.connect(_start_game)
	content.add_child(play_button)
	var footer := _label(11, Color("#7899a4"))
	footer.text = "MOBILE + PC  •  EXPLORATION BUILD"
	content.add_child(footer)

func _build_hotbar(root: Control) -> void:
	var bar := HBoxContainer.new()
	bar.anchor_left = 0.5
	bar.anchor_right = 0.5
	bar.anchor_top = 1.0
	bar.anchor_bottom = 1.0
	bar.offset_left = -158
	bar.offset_top = -72
	bar.offset_right = 158
	bar.offset_bottom = -10
	bar.add_theme_constant_override("separation", 7)
	root.add_child(bar)
	var actions: Array[Callable] = [
		func(): GameState.consume_berry(),
		func(): GameState.craft_field_meal(),
		func(): GameState.craft_flint_edge(),
		func(): GameState.consume_field_meal()
	]
	var icons := ["✦", "⚒", "⚔", "✚"]
	var labels := ["GLOWBERRY", "CRAFT MEAL", "FLINT EDGE", "FIELD MEAL"]
	var rarities := [Color("#a987ff"), Color("#ffb45f"), Color("#55e8f2"), Color("#63d9b4")]
	for i in range(4):
		var slot := HotbarSlot.new()
		slot.slot_index = i
		slot.icon_text = icons[i]
		slot.tooltip_text = labels[i]
		slot.rarity_color = rarities[i]
		slot.custom_minimum_size = Vector2(72, 60)
		slot.text = ""
		slot.focus_mode = Control.FOCUS_NONE
		slot.add_theme_stylebox_override("normal", _panel_style(Color(0.012, 0.04, 0.06, 0.9), rarities[i]))
		slot.add_theme_stylebox_override("hover", _panel_style(Color(0.035, 0.09, 0.12, 0.96), rarities[i].lightened(0.2)))
		slot.add_theme_stylebox_override("pressed", _panel_style(Color(0.04, 0.12, 0.15, 0.98), rarities[i]))
		slot.pressed.connect(func():
			select_hotbar_slot(i)
			IonAudioScript.play(self, "tap")
			actions[i].call()
		)
		bar.add_child(slot)
		hotbar_buttons.append(slot)

func select_hotbar_slot(index: int) -> void:
	selected_hotbar_slot = clampi(index, 0, 3)
	_refresh()

func _toggle_inventory() -> void:
	if is_instance_valid(inventory_panel):
		inventory_panel.visible = not inventory_panel.visible

func open_pause_menu() -> void:
	if not is_instance_valid(menu_layer) or menu_layer.visible:
		return
	get_tree().paused = true
	IonAudioScript.play(self, "tap")
	if is_instance_valid(hud_root):
		hud_root.visible = false
		hud_root.process_mode = Node.PROCESS_MODE_DISABLED
	if is_instance_valid(lobby_backdrop):
		lobby_backdrop.set_process(true)
	menu_layer.visible = true
	menu_layer.modulate.a = 0.0
	var menu_tween := create_tween()
	menu_tween.tween_property(menu_layer, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if is_instance_valid(player):
		player.set_physics_process(false)
		player.set_process_unhandled_input(false)
	if is_instance_valid(play_button):
		play_button.text = "▶    RESUME EXPEDITION"
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
func _select_skin(index: int, preview: Control, name_label: Label) -> void:
	IonAudioScript.play(self, "tap")
	GameState.player_skin_index = index
	GameState.save_game()
	if preview is CharacterPreview:
		preview.skin_color = SKIN_COLORS[index]
		preview.queue_redraw()
	name_label.text = SKIN_NAMES[index]

func _start_game() -> void:
	IonAudioScript.play(self, "confirm")
	get_tree().paused = false
	if is_instance_valid(hud_root):
		hud_root.process_mode = Node.PROCESS_MODE_INHERIT
		hud_root.visible = true
		hud_root.modulate.a = 0.0
	if is_instance_valid(lobby_backdrop):
		lobby_backdrop.set_process(false)
		var hud_tween := create_tween()
		hud_tween.tween_property(hud_root, "modulate:a", 1.0, 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if is_instance_valid(menu_layer):
		menu_layer.visible = true
		var menu_tween := create_tween()
		menu_tween.tween_property(menu_layer, "modulate:a", 0.0, 0.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		menu_tween.finished.connect(func(): menu_layer.visible = false)
	if is_instance_valid(play_button):
		play_button.text = "▶    RESUME EXPEDITION"
	if is_instance_valid(player):
		player.set_physics_process(true)
		player.set_process_unhandled_input(true)
		player.camera.current = true
	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _label(font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label

func _panel_style(color: Color, border: Color) -> StyleBoxFlat:
	return IonUIThemeScript.panel_style(color, border)

func _style_button(button: Button, color: Color) -> void:
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_color_override("font_color", Color("#f1fdff"))
	button.add_theme_stylebox_override("normal", _panel_style(color, Color("#55d4e5")))
	button.add_theme_stylebox_override("hover", _panel_style(color.lightened(0.16), Color("#b1f5ff")))
	button.add_theme_stylebox_override("pressed", _panel_style(color.darkened(0.18), Color("#55d4e5")))

func _add_button(parent: Control, glyph: String, offset: Vector2, dimensions: Vector2, callback: Callable, tooltip_text: String = "") -> void:
	var button := Button.new()
	button.text = glyph
	button.tooltip_text = tooltip_text
	button.focus_mode = Control.FOCUS_NONE
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = offset.x
	button.offset_top = offset.y
	button.offset_right = offset.x + dimensions.x
	button.offset_bottom = offset.y + dimensions.y
	button.pivot_offset = dimensions * 0.5
	button.add_theme_font_size_override("font_size", 22 if dimensions.x >= 56.0 else 18)
	button.add_theme_color_override("font_color", Color("#e9fdff"))
	button.add_theme_stylebox_override("normal", _icon_button_style(Color("#0b2635"), Color("#4bcbdc"), dimensions.x * 0.5))
	button.add_theme_stylebox_override("hover", _icon_button_style(Color("#17495b"), Color("#a1f7ff"), dimensions.x * 0.5))
	button.add_theme_stylebox_override("pressed", _icon_button_style(Color("#1b6070"), Color("#d0fbff"), dimensions.x * 0.5))
	button.pressed.connect(func():
		_press_feedback(button)
		IonAudioScript.play(self, "tap")
		callback.call()
	)
	parent.add_child(button)
	mobile_buttons.append(button)

func _icon_button_style(fill_color: Color, edge_color: Color, corner_radius: float) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(fill_color.r, fill_color.g, fill_color.b, 0.88)
	style.border_color = edge_color
	style.set_border_width_all(1)
	style.set_corner_radius_all(int(corner_radius))
	style.content_margin_left = 2
	style.content_margin_right = 2
	style.content_margin_top = 2
	style.content_margin_bottom = 2
	return style

func _press_feedback(button: Button) -> void:
	if not is_instance_valid(button):
		return
	button.scale = Vector2(0.88, 0.88)
	var tween := button.create_tween()
	tween.tween_property(button, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _refresh() -> void:
	if not is_instance_valid(vitals_display):
		return
	vitals_display.set_values(GameState.health, GameState.hunger, GameState.thirst)
	var parts: Array[String] = []
	for key in GameState.inventory:
		var amount := int(GameState.inventory[key])
		if amount > 0:
			parts.append("%s %d" % [key, amount])
	inventory_label.text = "PACK  /  " + "   ·   ".join(PackedStringArray(parts))
	if is_instance_valid(inventory_details_label):
		inventory_details_label.text = "\n".join(PackedStringArray(parts)) if not parts.is_empty() else "Your pack is empty."
	if hotbar_buttons.size() >= 4:
		var counts := [
			"x%d" % int(GameState.inventory.get("Glowberry", 0)),
			"CRAFT",
			"READY" if GameState.flint_edge_unlocked else "LOCKED",
			"x%d" % int(GameState.inventory.get("Field Meal", 0))
		]
		for index in range(4):
			var slot := hotbar_buttons[index] as HotbarSlot
			if slot != null:
				slot.count_text = counts[index]
				slot.selected = index == selected_hotbar_slot
				slot.queue_redraw()
	quest_label.text = "CURRENT EXPEDITION   /   " + GameState.quest_objective()
	if is_instance_valid(minimap):
		minimap.queue_redraw()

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

class HotbarSlot:
	extends Button
	var slot_index := 0
	var icon_text := "◆"
	var count_text := ""
	var rarity_color := Color("#55e8f2")
	var selected := false

	func _draw() -> void:
		if selected:
			draw_rect(Rect2(Vector2(1.5, 1.5), size - Vector2(3.0, 3.0)), rarity_color, false, 2.4, true)
			draw_rect(Rect2(Vector2(4.0, 4.0), size - Vector2(8.0, 8.0)), Color(rarity_color.r, rarity_color.g, rarity_color.b, 0.16), false, 1.0, true)
		draw_string(ThemeDB.fallback_font, Vector2(8, 14), str(slot_index + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#9dbbc4"))
		draw_string(ThemeDB.fallback_font, Vector2(size.x * 0.5 - 10.0, size.y * 0.5 + 8.0), icon_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 23, rarity_color)
		draw_string(ThemeDB.fallback_font, Vector2(size.x - 7.0, size.y - 7.0), count_text, HORIZONTAL_ALIGNMENT_RIGHT, -1, 9, Color("#e5f8fa"))

	func _notification(what: int) -> void:
		if what == NOTIFICATION_RESIZED:
			queue_redraw()

class VitalDisplay:
	extends Control
	var current_values := Vector3(100.0, 100.0, 100.0)
	var target_values := Vector3(100.0, 100.0, 100.0)
	var row_labels := ["HEALTH", "NUTRITION", "HYDRATION"]
	var row_icons := ["♥", "✦", "◆"]
	var row_colors := [Color("#f17d9a"), Color("#ffb45f"), Color("#55e8f2")]

	func set_values(health: float, food: float, water: float) -> void:
		target_values = Vector3(clampf(health, 0.0, 100.0), clampf(food, 0.0, 100.0), clampf(water, 0.0, 100.0))
		queue_redraw()

	func _process(delta: float) -> void:
		var previous := current_values
		current_values = current_values.lerp(target_values, 1.0 - exp(-delta * 7.0))
		if previous.distance_to(current_values) > 0.08:
			queue_redraw()

	func _draw() -> void:
		var values := [current_values.x, current_values.y, current_values.z]
		var segment_count := 12
		var left := 104.0
		var right_margin := 34.0
		var gap := 3.0
		var segment_width := maxf(5.0, (size.x - left - right_margin - gap * float(segment_count - 1)) / float(segment_count))
		for row in range(3):
			var y := 4.0 + float(row) * 22.0
			var tint: Color = row_colors[row]
			draw_string(ThemeDB.fallback_font, Vector2(12, y + 14), row_icons[row], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, tint)
			draw_string(ThemeDB.fallback_font, Vector2(34, y + 13), row_labels[row], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#b8d4dc"))
			var filled := int(roundf(float(values[row]) / 100.0 * float(segment_count)))
			for segment in range(segment_count):
				var x := left + float(segment) * (segment_width + gap)
				var segment_color := tint if segment < filled else Color(0.07, 0.15, 0.2, 0.92)
				draw_rect(Rect2(Vector2(x, y + 4.0), Vector2(segment_width, 8.0)), segment_color, true)
				if segment < filled:
					draw_rect(Rect2(Vector2(x, y + 4.0), Vector2(segment_width, 1.0)), tint.lightened(0.34), true)
			draw_string(ThemeDB.fallback_font, Vector2(size.x - 30, y + 13), "%d" % int(roundf(float(values[row]))), HORIZONTAL_ALIGNMENT_RIGHT, 26, 10, Color("#e5f8fa"))

	func _notification(what: int) -> void:
		if what == NOTIFICATION_RESIZED:
			queue_redraw()

class CharacterPreview:
	extends Control
	var skin_color := Color("#58c9d8")
	func _draw() -> void:
		var center := Vector2(size.x * 0.5, size.y * 0.57)
		draw_circle(center + Vector2(0, 9), 62, Color(0.08, 0.35, 0.43, 0.22))
		# Backpack and shoulder mantle.
		draw_rect(Rect2(center + Vector2(-39, 2), Vector2(78, 67)), Color("#253e4a"), true)
		draw_colored_polygon(PackedVector2Array([center + Vector2(-39, -4), center + Vector2(-18, -16), center + Vector2(18, -16), center + Vector2(39, -4), center + Vector2(29, 19), center + Vector2(-29, 19)]), Color("#47717a"))
		# Head, hair, and face.
		draw_circle(center + Vector2(0, -42), 25, Color("#c99b79"))
		draw_arc(center + Vector2(0, -43), 25, PI, TAU, 36, Color("#e7fbff"), 2)
		draw_colored_polygon(PackedVector2Array([center + Vector2(-24, -48), center + Vector2(-15, -69), center + Vector2(11, -71), center + Vector2(25, -51), center + Vector2(10, -57), center + Vector2(-7, -54)]), Color("#263b49"))
		draw_line(center + Vector2(-12, -40), center + Vector2(-5, -40), Color("#142b38"), 3)
		draw_line(center + Vector2(5, -40), center + Vector2(12, -40), Color("#142b38"), 3)
		draw_line(center + Vector2(-4, -29), center + Vector2(4, -29), Color("#805a4b"), 2)
		# Tunic, belt, gloves, and boots.
		draw_rect(Rect2(center + Vector2(-28, -15), Vector2(56, 68)), skin_color, true)
		draw_rect(Rect2(center + Vector2(-30, 13), Vector2(60, 9)), Color("#d3b77b"), true)
		draw_circle(center + Vector2(0, 17), 5, Color("#e9faff"))
		draw_rect(Rect2(center + Vector2(-28, 52), Vector2(24, 34)), Color("#263b49"), true)
		draw_rect(Rect2(center + Vector2(4, 52), Vector2(24, 34)), Color("#263b49"), true)
		draw_rect(Rect2(center + Vector2(-31, 78), Vector2(29, 10)), Color("#172b36"), true)
		draw_rect(Rect2(center + Vector2(2, 78), Vector2(29, 10)), Color("#172b36"), true)
		draw_string(ThemeDB.fallback_font, Vector2(70, 18), "EXPEDITIONER", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#a9d4dc"))
	func _notification(what: int) -> void:
		if what == NOTIFICATION_RESIZED:
			queue_redraw()

class MiniMap:
	extends Control
	var player_ref
	var map_radius := 50.0
	var redraw_timer := 0.0
	var rotation_clock := 0.0

	func _process(delta: float) -> void:
		redraw_timer -= delta
		rotation_clock = fposmod(rotation_clock + delta * 0.24, TAU)
		if redraw_timer <= 0.0:
			redraw_timer = 0.08
			queue_redraw()

	func _draw() -> void:
		var center := size * 0.5
		var radius := minf(size.x, size.y) * 0.47
		draw_circle(center, radius + 3.0, Color(0.08, 0.42, 0.52, 0.12))
		draw_circle(center, radius, Color(0.012, 0.035, 0.06, 0.92))
		draw_arc(center, radius, 0.0, TAU, 72, Palette.GLASS_EDGE, 2.0)
		draw_arc(center, radius * 0.78, 0.0, TAU, 64, Color(0.34, 0.7, 0.78, 0.24), 1.0)
		draw_arc(center, radius * 0.52, 0.0, TAU, 56, Color(0.34, 0.7, 0.78, 0.18), 1.0)
		draw_arc(center, radius * 0.24, 0.0, TAU, 48, Color(0.34, 0.7, 0.78, 0.16), 1.0)
		draw_arc(center, radius * 0.9, rotation_clock, rotation_clock + PI * 1.28, 48, Color("#65e7ee"), 2.0)
		var sweep_end := center + Vector2(cos(rotation_clock), sin(rotation_clock)) * radius * 0.88
		draw_line(center, sweep_end, Color(0.32, 0.84, 0.9, 0.12), 1.0)
		for index in range(8):
			var angle := float(index) * TAU / 8.0
			var inner := center + Vector2(cos(angle), sin(angle)) * radius * 0.84
			var outer := center + Vector2(cos(angle), sin(angle)) * radius * 0.94
			draw_line(inner, outer, Color(0.48, 0.76, 0.82, 0.24), 1.0)

		if not is_instance_valid(player_ref):
			return
		var heading: float = float(player_ref.rotation.y)
		var world_points := [
			[Vector3(-5, 0, 4), Palette.AMBER],
			[Vector3(-31, 0, -29), Palette.CYAN],
			[Vector3(29, 0, -27), Palette.MOSS_GLOW],
			[Vector3(35, 0, 0), Palette.CRYSTAL_AMBER]
		]
		for entry in world_points:
			var delta: Vector3 = entry[0] - player_ref.global_position
			var local := Vector2(delta.x, delta.z).rotated(heading) / map_radius * radius
			if local.length() < radius * 0.92:
				var marker_position := center + local
				draw_circle(marker_position, 6.0, Color(entry[1].r, entry[1].g, entry[1].b, 0.18))
				draw_circle(marker_position, 3.1, entry[1])
				draw_circle(marker_position, 1.2, Color("#f2fdff"))

		# The player marker remains fixed at center while the map rotates beneath it.
		draw_circle(center, 9.0, Color(0.08, 0.72, 0.84, 0.18))
		draw_colored_polygon(PackedVector2Array([center + Vector2(0, -10), center + Vector2(7, 7), center, center + Vector2(-7, 7)]), Color("#e9fdff"))
		draw_circle(center, 2.0, Palette.CYAN)

		draw_string(ThemeDB.fallback_font, Vector2(size.x * 0.5 - 4, 14), "N", HORIZONTAL_ALIGNMENT_CENTER, -1, 10, Color("#e7fbff"))
		draw_string(ThemeDB.fallback_font, Vector2(8, 14), "ION RADAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#a9dce4"))
		draw_string(ThemeDB.fallback_font, Vector2(8, size.y - 6), "RANGE 50M", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#f1d39a"))

class TouchJoystick:
	extends Control
	signal moved(value: Vector2)
	var finger := -1
	var vector := Vector2.ZERO
	func _draw() -> void:
		draw_circle(size / 2.0, 78.0, Color(0.015, 0.055, 0.07, 0.48))
		draw_arc(size / 2.0, 78.0, 0, TAU, 48, Color(0.25, 0.8, 0.9, 0.72), 2.5)
		draw_circle(size / 2.0 + vector * 43.0, 29.0, Color(0.2, 0.72, 0.82, 0.82))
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
