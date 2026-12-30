# Project Flight

Project Flight is a single-player, low-poly 3D flight game for PC. Take off in a small propeller plane, fly over the city, and circle back to land. Switch between a chase camera and a cockpit with working airspeed, attitude, and throttle gauges.

The prototype uses Godot 4.8, GDScript, and the Compatibility renderer. The aircraft, airport, city, and traffic are built from simple shapes. No external assets or plugins are required.

## Run the game

1. Download or clone this repository. If you downloaded a ZIP, extract it first.
2. Open the Godot 4.8 Project Manager, click **Import**, and select [project.godot](project.godot).
3. Open the project and press **F5** to run [main.tscn](main.tscn).

You start on the runway with the landing gear down and the throttle at zero. The city is on your left, and the hangars and control tower are on your right.

## Your first flight

1. **Take off.** Hold **Shift** until the HUD shows at least **126 km/h**. Briefly press **S** or **↓** to lift the nose. Release the key once you're climbing.
2. **Climb and turn.** Press **G** to retract the gear. Tap **A** to bank toward the city. The plane turns as it banks, so tap **D** to level the wings when you're on course.
3. **Line up for landing.** Aim for the runway or a clear patch of grass. Press **G** to lower the gear. Hold **Ctrl** to slow down and gently lower the nose with **W** or **↑**.
4. **Touch down.** Watch **SINK** on the HUD. Keep the descent rate at or below **6 m/s** and the wings within **12°** of level. Tap **S** or **↓** to ease a steep descent.
5. **Stop.** Reduce throttle to zero and allow room to slow down. Use **Q** and **E** to steer while rolling.

The plane keeps flying at a minimum of **90 km/h** even at zero throttle. To descend, point the nose slightly down. If you crash or want another attempt, press **R** to return to the runway.

## Keyboard controls

| Key | Action |
| --- | --- |
| **W** / **↑** | Pitch down |
| **S** / **↓** | Pitch up |
| **A** / **←** | Roll left |
| **D** / **→** | Roll right |
| **Q** / **E** | Yaw left or right, or steer on the ground |
| **Shift** / **Ctrl** | Increase or decrease throttle |
| **G** | Extend or retract landing gear while airborne |
| **C** | Switch between chase and cockpit views |
| **Hold Z** | Look behind in chase view. Release to return to the forward view. |
| **R** | Reset on the runway |
| **Esc** | Quit the game |

## Adjust the prototype

Open [main.tscn](main.tscn) in Godot and select a node in the Scene panel. Change its settings in the Inspector, save, and press **F5** to test.

| Node | Settings |
| --- | --- |
| **Airplane** | Speed limits, acceleration, throttle response, turn rates, takeoff speed, and landing limits |
| **ProjectFlight** | Chase camera distance, height, and tracking response |
| **City** | Traffic speed |

Speed settings ending in `mps` use meters per second. Multiply by 3.6 to get the speed shown in km/h. For example, the default takeoff speed is 35 m/s, or 126 km/h.

## Project layout

| Path | Contents |
| --- | --- |
| [main.tscn](main.tscn) | Starting scene and placement of the aircraft, airport, city, and camera |
| [scenes/](scenes/) | Airplane, landing gear, field, airport, city, and HUD scenes |
| [scripts/flight.gd](scripts/flight.gd) | Flight controls, ground movement, landing, and crashes |
| [scripts/game.gd](scripts/game.gd) | Camera switching, tracking, and game controls |
| [scripts/hud.gd](scripts/hud.gd) and [scripts/cockpit.gd](scripts/cockpit.gd) | Flight readouts and cockpit instruments |
| [scripts/airport.gd](scripts/airport.gd) and [scripts/city.gd](scripts/city.gd) | Airport, buildings, streets, parked cars, and moving traffic |
| [assets/grass.gdshader](assets/grass.gdshader) | Color variation across the field |
