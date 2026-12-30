extends StaticBody3D

const ASPHALT := Color("363d48")
const WHITE := Color("f5f3e7")
const YELLOW := Color("ffb821")
const STEEL := Color("45566a")
const GLASS := Color("20435b")
const RED := Color("d7432c")

var materials := {}
var cube := BoxMesh.new()


func _ready() -> void:
	# Pavement sits just above the field and shares its flat collision surface.
	box(Vector3.ZERO, Vector3(36, 0.06, 660), ASPHALT)
	for z in range(-280, 281, 20):
		box(Vector3(0, 0.05, z), Vector3(0.55, 0.03, 10), WHITE)
	for side in [-1, 1]:
		box(Vector3(side * 17, 0.05, 0), Vector3(0.4, 0.03, 658), WHITE)
		for end in [-1, 1]:
			for stripe in range(4, 17, 3):
				box(Vector3(side * stripe, 0.05, end * 316), Vector3(1.6, 0.03, 18), WHITE)
			box(Vector3(side * 10, 0.05, end * 220), Vector3(3, 0.03, 20), WHITE)

	# Two taxiways connect the apron to the runway.
	box(Vector3(85, 0, 90), Vector3(70, 0.06, 260), Color("797f84"))
	for z in [-10, 190]:
		box(Vector3(34, 0, z), Vector3(32, 0.06, 18), ASPHALT)
		box(Vector3(44, 0.06, z), Vector3(44, 0.03, 0.35), YELLOW)
	box(Vector3(66, 0.06, 90), Vector3(0.35, 0.03, 200), YELLOW)
	for z in [24, 76, 128]:
		hangar(Vector3(103, 0, z))
	tower(Vector3(83, 0, 165))


func hangar(base: Vector3) -> void:
	box(base + Vector3.UP * 6, Vector3(30, 12, 42), Color("bcc9d0"), true)
	box(base + Vector3.UP * 12, Vector3(32, 1, 44), STEEL)
	box(base + Vector3(-15, 5, 0), Vector3(0.3, 10, 34), STEEL)
	for panel in range(-15, 16, 6):
		box(base + Vector3(-15.2, 4.9, panel), Vector3(0.2, 9.8, 5.8), Color("8194a0"))
		box(base + Vector3(-15.35, 7, panel), Vector3(0.2, 1.5, 5), GLASS)
	box(base + Vector3(0, 11, 0), Vector3(30.5, 1, 42.5), RED)


func tower(base: Vector3) -> void:
	box(base + Vector3.UP * 12, Vector3(7, 24, 7), WHITE, true)
	for y in [6, 14, 22]:
		box(base + Vector3.UP * y, Vector3(7.1, 3, 7.1), RED)
	box(base + Vector3.UP * 24, Vector3(14, 1, 14), STEEL, true)
	box(base + Vector3.UP * 26.5, Vector3(12, 4, 12), GLASS, true)
	box(base + Vector3.UP * 29, Vector3(14, 1, 14), WHITE, true)
	box(base + Vector3.UP * 32, Vector3(0.4, 5, 0.4), STEEL)
	box(base + Vector3.UP * 34.5, Vector3.ONE, RED)


func box(center: Vector3, size: Vector3, color: Color, solid := false) -> void:
	if not materials.has(color):
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		materials[color] = material
	var part := MeshInstance3D.new()
	part.mesh = cube
	part.position = center
	part.scale = size
	part.material_override = materials[color]
	if size.y < 0.1:
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(part)
	if solid:
		var collider := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collider.shape = shape
		collider.position = center
		add_child(collider)
