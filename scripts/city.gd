extends Node3D

const BLOCK := 80
const WALLS := [Color("ede1cc"), Color("c27656"), Color("8ba3ad"), Color("eab879"), Color("e1e6e5")]
const GLASS := [Color("254560"), Color("426982"), Color("7baec4")]
const ROOF := Color("526272")
const PAINT := Color("ffedb2")
const CARS := [Color("c6372e"), Color("e6e2d9"), Color("295893"), Color("eba629"), Color("31776a")]

var rng := RandomNumberGenerator.new()
var parts: Array[Transform3D] = []
var colors: Array[Color] = []
var traffic: Array[PathFollow3D] = []
@export_range(2, 16, 0.5) var traffic_speed_mps := 10.0


func _ready() -> void:
	# Both districts share the central street and its markings.
	box(Vector3.ZERO, Vector3(656, 0.12, 336), Color("303640"))
	district(-160)
	district(160)
	for road in range(-4, 5):
		for along in range(-156, 160, 8):
			if absi(along) % BLOCK not in [4, 76]:
				box(Vector3(road * BLOCK, 0.08, along), Vector3(0.35, 0.04, 4), PAINT)
	for road in range(-2, 3):
		for along in range(-316, 320, 8):
			if absi(along) % BLOCK not in [4, 76]:
				box(Vector3(along, 0.08, road * BLOCK), Vector3(4, 0.04, 0.35), PAINT)
	var scenery := MultiMeshInstance3D.new()
	scenery.multimesh = build_batch()
	add_child(scenery)
	var models: Array[MultiMesh] = []
	for paint in CARS:
		car_parts(Vector3.ZERO, Vector3.RIGHT, paint)
		models.append(build_batch())
	# Separate loops avoid crossing traffic. Each follows the right-hand lane.
	add_route(Vector3.ZERO, 320, 160, 8, models)
	add_route(Vector3.LEFT * 160, 80, 80, 4, models)
	add_route(Vector3.RIGHT * 160, 80, 80, 4, models)


func _physics_process(delta: float) -> void:
	for car in traffic:
		car.progress += traffic_speed_mps * delta


func add_route(center: Vector3, half_width: float, half_depth: float, count: int, models: Array[MultiMesh]) -> void:
	var path := Path3D.new()
	path.position = center
	path.curve = Curve3D.new()
	add_child(path)
	var x := half_width - 2.5
	var z := half_depth - 2.5
	var corners := [Vector3(-x, 0, -z), Vector3(x, 0, -z), Vector3(x, 0, z), Vector3(-x, 0, z)]
	# Round each turn with a six-meter radius and tangent Bezier handles.
	for i in 4:
		var corner: Vector3 = corners[i]
		var incoming: Vector3 = corners[i - 1].direction_to(corner)
		var outgoing := corner.direction_to(corners[(i + 1) % 4])
		path.curve.add_point(corner - incoming * 6, Vector3.ZERO, incoming * 3.31)
		path.curve.add_point(corner + outgoing * 6, -outgoing * 3.31)
	path.curve.add_point(path.curve.get_point_position(0))

	for i in count:
		var car := PathFollow3D.new()
		car.rotation_mode = PathFollow3D.ROTATION_Y
		car.use_model_front = true
		path.add_child(car)
		car.progress_ratio = (i + 0.35) / count
		car.add_child(car_body(models[traffic.size() % models.size()]))
		traffic.append(car)


func car_body(model: MultiMesh) -> AnimatableBody3D:
	var body := AnimatableBody3D.new()
	body.sync_to_physics = false
	var geometry := MultiMeshInstance3D.new()
	geometry.multimesh = model
	body.add_child(geometry)
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.85, 1.6, 4.3)
	var collider := CollisionShape3D.new()
	collider.position.y = 0.86
	collider.shape = shape
	body.add_child(collider)
	return body


func district(offset: float) -> void:
	rng.seed = 419
	var parking := RandomNumberGenerator.new()
	parking.seed = 821
	for x in range(-2, 2):
		for z in range(-2, 2):
			var center := Vector3(x + 0.5, 0, z + 0.5) * BLOCK
			center.x += offset
			box(center, Vector3(64, 0.4, 64), Color("92938c"))
			for dx in [-15, 15]:
				for dz in [-15, 15]:
					var base := center + Vector3(dx, 0, dz)
					building(base, base.distance_to(Vector3(offset, 0, 0)) < 90)
			for side in [Vector3.LEFT, Vector3.RIGHT, Vector3.BACK, Vector3.FORWARD]:
				if parking.randf() < 0.65:
					var along := Vector3.UP.cross(side) * parking.randf_range(-24, 24)
					park_car(center + side * 33.6 + along, side.abs(), CARS[parking.randi_range(0, CARS.size() - 1)])


func building(base: Vector3, downtown: bool) -> void:
	var floors := rng.randi_range(7, 21) if downtown else rng.randi_range(2, 8)
	var width := rng.randi_range(5, 8) * 3.0
	var depth := rng.randi_range(5, 8) * 3.0
	var height := floors * 3.5
	var size := Vector3(width, height, depth)
	var center := base + Vector3.UP * height * 0.5
	box(center, size, WALLS[rng.randi_range(0, WALLS.size() - 1)])
	var roof := base + Vector3.UP * height
	box(roof, Vector3(width + 0.6, 0.65, depth + 0.6), ROOF)
	box(roof + Vector3.UP, Vector3(width * 0.48, 1.8, depth * 0.4), Color("abb4b9"))
	add_collider(center, size)
	add_collider(roof + Vector3.UP, Vector3(width * 0.48, 1.8, depth * 0.4))

	var pane_width := 2.7 if downtown else 1.8
	for side in [-1, 1]:
		door(base + Vector3.BACK * side * depth / 2, Vector3.RIGHT)
		door(base + Vector3.RIGHT * side * width / 2, Vector3.BACK)
	for floor_index in range(1, floors):
		var row := base + Vector3.UP * (floor_index * 3.5 + 1.9)
		for side in [-1, 1]:
			for column in int(width / 3):
				var x := column * 3.0 + 1.5 - width / 2
				window(row + Vector3(x, 0, side * depth / 2), Vector3(pane_width, 1.9, 0.18))
			for column in int(depth / 3):
				var z := column * 3.0 + 1.5 - depth / 2
				window(row + Vector3(side * width / 2, 0, z), Vector3(0.18, 1.9, pane_width))


func door(base: Vector3, across: Vector3) -> void:
	var normal := Vector3.UP.cross(across).abs()
	var center := base + Vector3.UP * 1.5
	box(center, across * 2.8 + Vector3.UP * 2.6 + normal * 0.24, Color("172331"))
	for side in [-1, 1]:
		var leaf: Vector3 = center + across * side * 0.62
		box(leaf, across * 1.14 + Vector3.UP * 2.36 + normal * 0.32, Color("80452e"))
		box(center + across * side * 0.2, across * 0.1 + Vector3.UP * 0.55 + normal * 0.42, PAINT)
	box(base + Vector3.UP * 2.95, across * 3.5 + Vector3.UP * 0.2 + normal * 2.4, ROOF)


func park_car(base: Vector3, across: Vector3, paint: Color) -> void:
	car_parts(base, across, paint)
	var along := Vector3.UP.cross(across).abs()
	add_collider(base + Vector3.UP * 0.86, across * 1.85 + along * 4.3 + Vector3.UP * 1.6)


func car_parts(base: Vector3, across: Vector3, paint: Color) -> void:
	var along := Vector3.UP.cross(across).abs()
	var up := Vector3.UP
	box(base + up * 0.73, across * 1.85 + along * 4.3 + up * 0.72, paint)
	box(base + up * 1.33, across * 1.65 + along * 2.5 + up * 0.54, Color("20374c"))
	box(base + up * 1.63, across * 1.68 + along * 2.4 + up * 0.12, paint)
	for side in [-1, 1]:
		for end in [-1, 1]:
			var wheel: Vector3 = base + across * side * 0.85 + along * end * 1.35
			box(wheel + up * 0.38, across * 0.28 + along * 0.65 + up * 0.64, Color("14181c"))
			var light: Vector3 = base + across * side * 0.62 + along * end * 2.15
			box(light + up * 0.84, across * 0.42 + along * 0.08 + up * 0.2, PAINT if end == 1 else Color("c31e18"))


func add_collider(center: Vector3, size: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = center
	$Buildings.add_child(collider)


func window(center: Vector3, size: Vector3) -> void:
	box(center, size, GLASS[rng.randi_range(0, GLASS.size() - 1)])


func box(center: Vector3, size: Vector3, color: Color) -> void:
	parts.append(Transform3D(Basis.from_scale(size), center))
	colors.append(color)


# Batch either the static city or a reusable vehicle model.
func build_batch() -> MultiMesh:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	var cube := BoxMesh.new()
	cube.material = material
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	batch.mesh = cube
	batch.instance_count = parts.size()
	for i in parts.size():
		batch.set_instance_transform(i, parts[i])
		batch.set_instance_color(i, colors[i])
	parts.clear()
	colors.clear()
	return batch
