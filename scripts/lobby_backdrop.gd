extends Control
## Original vector-painted IonCore frontier art for the title lobby.

func _draw() -> void:
	var w := size.x
	var h := size.y
	var scale_value := minf(w / 1280.0, h / 720.0)
	var horizon := h * 0.72

	# Distant moon and atmospheric rings.
	draw_circle(Vector2(w * 0.79, h * 0.27), 92.0 * scale_value, Color(0.16, 0.72, 0.82, 0.08))
	draw_arc(Vector2(w * 0.79, h * 0.27), 108.0 * scale_value, 0.0, TAU, 80, Color(0.36, 0.84, 0.91, 0.26), 2.0)
	draw_arc(Vector2(w * 0.79, h * 0.27), 126.0 * scale_value, 0.0, TAU, 80, Color(0.36, 0.84, 0.91, 0.12), 1.0)

	# Star points.
	var stars := [
		Vector2(0.55, 0.14), Vector2(0.66, 0.11), Vector2(0.91, 0.16),
		Vector2(0.94, 0.36), Vector2(0.61, 0.39), Vector2(0.73, 0.48),
		Vector2(0.87, 0.52), Vector2(0.56, 0.31), Vector2(0.97, 0.25)
	]
	for star in stars:
		var point := Vector2(star.x * w, star.y * h)
		draw_circle(point, 1.8 * scale_value, Color(0.72, 0.94, 0.96, 0.72))

	# Layered mountain silhouettes.
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.38, horizon), Vector2(w * 0.58, h * 0.42),
		Vector2(w * 0.72, h * 0.63), Vector2(w * 0.86, h * 0.39),
		Vector2(w, h * 0.67), Vector2(w, h), Vector2(w * 0.38, h)
	]), Color(0.025, 0.11, 0.15, 0.88))
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.48, h), Vector2(w * 0.68, h * 0.66),
		Vector2(w * 0.82, h * 0.78), Vector2(w * 0.94, h * 0.6),
		Vector2(w, h * 0.72), Vector2(w, h)
	]), Color(0.035, 0.16, 0.19, 0.9))

	# Ancient broken arch and its glowing core.
	var ruin_color := Color(0.18, 0.31, 0.34, 0.78)
	draw_rect(Rect2(w * 0.69, h * 0.55, 18.0 * scale_value, h * 0.25), ruin_color)
	draw_rect(Rect2(w * 0.87, h * 0.51, 18.0 * scale_value, h * 0.29), ruin_color)
	draw_rect(Rect2(w * 0.69, h * 0.54, w * 0.19, 14.0 * scale_value), Color(0.23, 0.39, 0.41, 0.82))
	draw_line(Vector2(w * 0.72, h * 0.56), Vector2(w * 0.72, h * 0.78), Color(0.47, 0.68, 0.68, 0.32), 2.0)
	draw_circle(Vector2(w * 0.79, h * 0.68), 24.0 * scale_value, Color(0.06, 0.72, 0.86, 0.16))
	draw_circle(Vector2(w * 0.79, h * 0.68), 8.0 * scale_value, Color(0.28, 0.9, 1.0, 0.82))

	# Foreground Auralith shard cluster.
	_draw_shard(Vector2(w * 0.92, h * 0.78), 1.0 * scale_value, Color(0.16, 0.69, 0.78, 0.86))
	_draw_shard(Vector2(w * 0.96, h * 0.82), 0.68 * scale_value, Color(0.28, 0.84, 0.88, 0.72))
	_draw_shard(Vector2(w * 0.88, h * 0.84), 0.52 * scale_value, Color(0.11, 0.48, 0.61, 0.78))

	draw_line(Vector2(w * 0.48, horizon), Vector2(w, horizon), Color(0.22, 0.68, 0.72, 0.18), 1.0)
	draw_string(ThemeDB.fallback_font, Vector2(w * 0.63, h * 0.9), "THE SHARDSFALL FRONTIER", HORIZONTAL_ALIGNMENT_LEFT, -1, int(13 * scale_value), Color(0.55, 0.82, 0.85, 0.7))
	draw_string(ThemeDB.fallback_font, Vector2(w * 0.63, h * 0.93), "AN EXPEDITION INTO THE UNKNOWN", HORIZONTAL_ALIGNMENT_LEFT, -1, int(10 * scale_value), Color(0.43, 0.66, 0.7, 0.62))

func _draw_shard(center: Vector2, scale_value: float, tint: Color) -> void:
	var points := PackedVector2Array([
		center + Vector2(0, -48 * scale_value),
		center + Vector2(18 * scale_value, -4 * scale_value),
		center + Vector2(8 * scale_value, 42 * scale_value),
		center + Vector2(-13 * scale_value, 18 * scale_value),
		center + Vector2(-17 * scale_value, -12 * scale_value)
	])
	draw_colored_polygon(points, tint)
	draw_line(points[0], points[2], Color(0.72, 0.98, 1.0, 0.55), 1.5 * scale_value)

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()
