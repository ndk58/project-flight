extends Node3D

@export_range(1, 20) var camera_response := 6.0
@export var camera_offset := Vector3(0, 3.6, 12)

@onready var plane = $Airplane
@onready var camera: Camera3D = $Camera
var chase := Basis.IDENTITY
var cockpit := false


func _ready() -> void:
	update_view(1.0)


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo():
		match event.keycode:
			KEY_ESCAPE:
				get_tree().quit()
			KEY_C:
				cockpit = not cockpit
				plane.get_node("Canopy").visible = not cockpit
				plane.get_node("Propeller").visible = not cockpit
				$HUD/Cockpit.visible = cockpit
				update_view(1.0)
			KEY_G:
				plane.toggle_gear()
			KEY_R:
				plane.reset()
				update_view(1.0)


func _process(delta: float) -> void:
	update_view(1.0 - exp(-camera_response * delta))


func update_view(weight: float) -> void:
	chase = chase.slerp(plane.global_basis, weight).orthonormalized()
	if cockpit:
		camera.global_transform = plane.global_transform.translated_local(Vector3(0, 1.04, -0.35))
		camera.rotate_object_local(Vector3.RIGHT, deg_to_rad(-6.0))
		$HUD/Cockpit.instruments(plane.speed, plane.rotation, plane.throttle)
	else:
		var offset := camera_offset
		if Input.is_physical_key_pressed(KEY_Z):
			offset.z = -offset.z
		var eye: Vector3 = plane.position + chase * offset
		eye.y = maxf(eye.y, 1.0)
		camera.position = eye
		camera.look_at(plane.position + chase.y * 1.1, chase.y)
	$Field/Ground.position = Vector3(plane.position.x, 0, plane.position.z)
	$HUD.display(plane)

