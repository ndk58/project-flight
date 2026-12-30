extends CharacterBody3D

@export_group("Speed")
@export_range(1, 100) var minimum_mps := 25.0
@export_range(1, 150) var maximum_mps := 85.0
@export_range(1, 50) var acceleration := 10.0
@export_range(0, 1) var starting_throttle := 0.0
@export_range(0.1, 1) var throttle_per_second := 0.4

@export_group("Steering (degrees per second)")
@export var pitch_rate := 48.0
@export var roll_rate := 95.0
@export var yaw_rate := 32.0
@export var bank_turn_rate := 28.0
@export_range(1, 20) var response := 5.0

@export_group("Landing")
@export var max_sink_mps := 6.0
@export var max_bank_degrees := 12.0
@export var takeoff_mps := 35.0

# Distance from the airplane origin to the bottoms of the tires.
const WHEEL_HEIGHT := 1.95
var grounded := false
var gear_down := false
var throttle := 0.0
var speed := 0.0
var crashed := false
var steering := Vector3.ZERO
@onready var spawn := global_transform


func _ready() -> void:
	reset()


func reset() -> void:
	global_transform = spawn
	grounded = spawn.origin.y <= WHEEL_HEIGHT + 0.001
	gear_down = grounded
	$Gear.visible = gear_down
	steering = Vector3.ZERO
	throttle = starting_throttle
	speed = target_speed()
	crashed = false


func target_speed() -> float:
	if grounded:
		return maximum_mps * throttle
	return lerpf(minimum_mps, maxf(minimum_mps, maximum_mps), throttle)


func toggle_gear() -> void:
	if not grounded and not crashed:
		gear_down = not gear_down
		$Gear.visible = gear_down


func axis(positive: Key, negative: Key) -> float:
	return float(Input.is_physical_key_pressed(positive)) - float(Input.is_physical_key_pressed(negative))


func _physics_process(delta: float) -> void:
	if crashed:
		return

	throttle = clampf(throttle + axis(KEY_SHIFT, KEY_CTRL) * throttle_per_second * delta, 0, 1)
	speed = move_toward(speed, target_speed(), acceleration * delta)
	var pitch := clampf(axis(KEY_S, KEY_W) + axis(KEY_DOWN, KEY_UP), -1, 1)
	var roll := clampf(axis(KEY_A, KEY_D) + axis(KEY_LEFT, KEY_RIGHT), -1, 1)
	var input := Vector3(pitch, axis(KEY_Q, KEY_E), roll)
	steering = steering.lerp(input, 1.0 - exp(-response * delta))
	$Propeller.rotate_z((24.0 + throttle * 40.0) * delta)
	if grounded:
		ground_roll(delta, pitch)
		return

	fly(delta)


func ground_roll(delta: float, pitch: float) -> void:
	rotate_y(deg_to_rad(steering.y * yaw_rate) * minf(speed / 5.0, 1.0) * delta)
	steering.x = 0.0
	steering.z = 0.0
	if speed >= takeoff_mps and pitch > 0:
		grounded = false
		rotate_object_local(Vector3.RIGHT, deg_to_rad(8.0))
	if move_and_collide(-basis.z * speed * delta):
		crash()


func fly(delta: float) -> void:
	# Banking adds a world-space turn toward the lower wing.
	rotate_y(deg_to_rad(basis.x.y * bank_turn_rate) * delta)
	rotate_object_local(Vector3.RIGHT, deg_to_rad(steering.x * pitch_rate) * delta)
	rotate_object_local(Vector3.UP, deg_to_rad(steering.y * yaw_rate) * delta)
	rotate_object_local(Vector3.BACK, deg_to_rad(steering.z * roll_rate) * delta)
	orthonormalize()
	var motion := -basis.z * speed * delta
	# Test wheel contact before the rigid airframe hits the flat field.
	if gear_down and position.y + motion.y <= WHEEL_HEIGHT and motion.y < 0:
		var gentle := -motion.y <= max_sink_mps * delta
		if gentle and absf(rotation.z) <= deg_to_rad(max_bank_degrees):
			if move_and_collide(motion):
				crash()
				return
			position.y = WHEEL_HEIGHT
			rotation = Vector3(0, rotation.y, 0)
			steering = Vector3.ZERO
			grounded = true
			return
	elif not move_and_collide(motion):
		return

	crash()


func crash() -> void:
	grounded = false
	crashed = true
	speed = 0.0
	throttle = 0.0

