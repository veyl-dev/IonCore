extends Control
## Original vector-painted IonCore frontier art with slow cinematic parallax drift.

var drift_clock := 0.0

func _process(delta: float) -> void:
	drift_clock += delta
	queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y
	var scale_value := minf(w / 1280.0, h / 720.0)
	var horizon := h * 0.72
	var far_drift := sin(drift_clock * 0.13) * w * 0.012
	var near_drift := sin(drift_clock * 0.19 + 0.7) * w * 0.021
	var moon_center := Vector2(w * 0.79 + far_drift, h * 0.27 + sin(drift_clock * 0.16) * h * 0.008)

	# Layered moon halo and soft aurora curtains.
	draw_circle(moon_center, 92.0 * scale_value, Color(0.16, 0.72, 0.82, 0.08))
	draw_arc(moon_center, 108.0 * scale_value, 0.0, TAU, 80, Color(0.36, 0.84, 0.91, 0.26), 2.0)
	draw_arc(moon_center, 126.0 * scale_value, 0.0, TAU, 80, Color(0.36, 0.84, 0.91, 0.12), 1.0)
	for band in range(3):
		var aurora_points := PackedVector2Array()
		for step in range(25):
			var t := float(step) / 24.0
			var px := w * (0.42 + t * 0.58) + far_drift * float(band + 1) * 0.25
			var py := h * (0.43 + float(band) * 0.035) + sin(t * 9.0 + drift_clock * 0.22 + float(band)) * h * 0.012
			aurora_points.append(Vector2(px, py))
		draw_polyline(aurora_points, Color(0.22, 0.78, 0.82, 0.045 - float(band) * 0.008), 9.0 * scale_value, true)

	var stars := [
		Vector2(0.55, 0.14), Vector2(0.66, 0.11), Vector2(0.91, 0.16),
		Vector2(0.94, 0.36), Vector2(0.61, 0.39), Vector2(0.73, 0.48),
		Vector2(0.87, 0.52), Vector2(0.56, 0.31), Vector2(0.97, 0.25)
	]
	for index in range(stars.size()):
		var star: Vector2 = stars[index]
		var point := Vector2(star.x * w + far_drift * (0.2 + star.y), star.y * h)
		var twinkle := 0.58 + 0.32 * (0.5 + 0.5 * sin(drift_clock * 1.3 + float(index)))
		draw_circle(point, 1.8 * scale_value, Color(0.72, 0.94, 0.96, twinkle))

	# Distant mountain ridge and nearer broken basalt shelf move at different speeds.
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.38 + far_drift, horizon), Vector2(w * 0.58 + far_drift, h * 0.42),
		Vector2(w * 0.72 + far_drift, h * 0.63), Vector2(w * 0.86 + far_drift, h * 0.39),
		Vector2(w + far_drift, h * 0.67), Vector2(w + far_drift, h), Vector2(w * 0.38 + far_drift, h)
	]), Color(0.025, 0.11, 0.15, 0.88))
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.48 + near_drift, h), Vector2(w * 0.68 + near_drift, h * 0.66),
		Vector2(w * 0.82 + near_drift, h * 0.78), Vector2(w * 0.94 + near_drift, h * 0.6),
		Vector2(w + near_drift, h * 0.72), Vector2(w + near_drift, h)
	]), Color(0.035, 0.16, 0.19, 0.9))

	# Ancient arch with a breathing shard core.
	var ruin_color := Color(0.18, 0.31, 0.34, 0.78)
	draw_rect(Rect2(w * 0.69 + near_drift, h * 0.55, 18.0 * scale_value, h * 0.25), ruin_color)
	draw_rect(Rect2(w * 0.87 + near_drift, h * 0.51, 18.0 * scale_value, h * 0.29), ruin_color)
	draw_rect(Rect2(w * 0.69 + near_drift, h * 0.54, w * 0.19, 14.0 * scale_value), Color(0.23, 0.39, 0.41, 0.82))
	draw_line(Vector2(w * 0.72 + near_drift, h * 0.56), Vector2(w * 0.72 + near_drift, h * 0.78), Color(0.47, 0.68, 0.68, 0.32), 2.0)
	draw_circle(Vector2(w * 0.79 + near_drift, h * 0.68), 24.0 * scale_value, Color(0.06, 0.72, 0.86, 0.16))
	draw_circle(Vector2(w * 0.79 + near_drift, h * 0.68), 8.0 * scale_value * (1.0 + sin(drift_clock * 1.4) * 0.08), Color(0.28, 0.9, 1.0, 0.82))

	# Foreground Auralith shard cluster pulses independently from the distant moon.
	var crystal_pulse := 1.0 + sin(drift_clock * 1.25) * 0.045
	_draw_shard(Vector2(w * 0.92 + near_drift, h * 0.78), crystal_pulse * scale_value, Color(0.16, 0.69, 0.78, 0.86))
	_draw_shard(Vector2(w * 0.96 + near_drift, h * 0.82), 0.68 * scale_value, Color(0.28, 0.84, 0.88, 0.72))
	_draw_shard(Vector2(w * 0.88 + near_drift, h * 0.84), 0.52 * scale_value, Color(0.11, 0.48, 0.61, 0.78))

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
