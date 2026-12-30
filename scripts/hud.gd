extends CanvasLayer


func display(plane) -> void:
	var gear := "DOWN" if plane.gear_down else "UP"
	if plane.grounded:
		if plane.speed < plane.takeoff_mps:
			gear = "DOWN   |   Shift to reach %d km/h" % roundi(plane.takeoff_mps * 3.6)
		else:
			gear = "DOWN   |   S or ↓ to take off"
	elif plane.gear_down:
		gear += "     SINK   %.1f / %.1f m/s" % [
			maxf(0, plane.basis.z.y * plane.speed), plane.max_sink_mps
		]
	var altitude: float = plane.position.y
	if plane.gear_down:
		altitude = maxf(0, altitude - plane.WHEEL_HEIGHT)
	$Stats.text = "AIRSPEED   %03d km/h     ALT   %d m     THROTTLE   %d%%     GEAR   %s" % [
		roundi(plane.speed * 3.6), roundi(altitude), roundi(plane.throttle * 100), gear
	]
	$Crash.visible = plane.crashed
