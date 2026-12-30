extends Control

const RIM := Color("536374")
const DARK := Color("101923")
const GOLD := Color("ffb32e")

var kmh := 0.0
var attitude := Vector3.ZERO
var power := 0.0


func instruments(speed: float, angles: Vector3, throttle: float) -> void:
	kmh = speed * 3.6
	attitude = angles
	power = throttle
	queue_redraw()


func _draw() -> void:
	var scale_factor := size.y / 648.0
	var half := size.x / (2 * scale_factor)
	draw_set_transform(Vector2(size.x / 2, size.y), 0, Vector2.ONE * scale_factor)
	for side in [-1, 1]:
		var start := Vector2(side * half * 0.72, -650)
		var finish := Vector2(side * half, -45)
		draw_line(start, finish, DARK, 22, true)
		draw_line(start, finish, RIM, 10, true)
	var panel := PackedVector2Array([
		Vector2(-half, 0), Vector2(-half, -105), Vector2(-235, -127),
		Vector2(-170, -183), Vector2(170, -183), Vector2(235, -127),
		Vector2(half, -105), Vector2(half, 0)
	])
	draw_colored_polygon(panel, Color("243141"))
	draw_polyline(panel, DARK, 12, true)
	draw_polyline(panel, RIM, 3, true)
	dial(Vector2(-112, -119), kmh / 320.0, "%d km/h" % roundi(kmh))
	dial(Vector2(112, -119), power, "%d%% PWR" % roundi(power * 100))
	horizon(Vector2(0, -119))


func dial(center: Vector2, value: float, label: String) -> void:
	draw_circle(center, 46, RIM)
	draw_circle(center, 43, DARK)
	for i in 17:
		var tick := Vector2.UP.rotated((i - 8) * PI / 12)
		draw_line(center + tick * 38, center + tick * (30 if i % 4 == 0 else 34), Color.WHITE, 2, true)
	var needle := Vector2.UP.rotated((clampf(value, 0, 1) - 0.5) * TAU * 2 / 3)
	draw_line(center, center + needle * 31, GOLD, 3, true)
	draw_circle(center, 4, GOLD)
	draw_string(ThemeDB.fallback_font, center + Vector2(-40, 23), label, HORIZONTAL_ALIGNMENT_CENTER, 80, 12)


func horizon(center: Vector2) -> void:
	draw_circle(center, 49, RIM)
	draw_circle(center, 45, Color("589ed1"))
	var pitch := asin(clampf(attitude.x * 1.6, -1, 1))
	var ground := PackedVector2Array()
	for i in 41:
		var angle := lerpf(pitch, PI - pitch, i / 40.0) + attitude.z
		ground.append(center + Vector2.RIGHT.rotated(angle) * 45)
	if pitch < PI / 2:
		draw_colored_polygon(ground, Color("9b6142"))
	draw_line(ground[0], ground[-1], Color.WHITE, 2, true)
	draw_line(center - Vector2(28, 0), center + Vector2(28, 0), GOLD, 4)
	draw_circle(center, 5, GOLD)
