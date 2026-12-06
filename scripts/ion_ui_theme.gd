extends RefCounted
## Shared built-in type system and glass panel/button tokens. No external font assets required.

const Palette = preload("res://scripts/ion_palette.gd")

static func create_theme() -> Theme:
	var theme := Theme.new()
	theme.default_font = ThemeDB.fallback_font
	theme.default_font_size = 14
	theme.set_color("font_color", "Label", Palette.TEXT_PRIMARY)
	theme.set_color("font_color", "Button", Palette.TEXT_PRIMARY)
	theme.set_color("font_hover_color", "Button", Palette.CYAN_BRIGHT)
	theme.set_color("font_pressed_color", "Button", Palette.TEXT_PRIMARY)
	theme.set_color("font_disabled_color", "Button", Palette.TEXT_MUTED)
	theme.set_font_size("font_size", "Button", 14)
	theme.set_font_size("font_size", "Label", 14)
	theme.set_constant("separation", "HBoxContainer", 8)
	theme.set_constant("separation", "VBoxContainer", 7)
	theme.set_stylebox("normal", "Button", _button_style(Color("#0d3040"), Palette.GLASS_EDGE))
	theme.set_stylebox("hover", "Button", _button_style(Color("#17495b"), Palette.CYAN_BRIGHT))
	theme.set_stylebox("pressed", "Button", _button_style(Color("#1b6070"), Palette.CYAN))
	return theme

static func panel_style(fill: Color = Palette.GLASS_DARK, edge: Color = Palette.GLASS_EDGE) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(1)
	style.set_corner_radius_all(14)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	return style

static func _button_style(fill: Color, edge: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(fill.r, fill.g, fill.b, 0.92)
	style.border_color = edge
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style
