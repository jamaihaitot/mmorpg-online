extends Node

# Controller input handler
# Manages gamepad/controller input for all platforms

signal controller_connected(id: int)
signal controller_disconnected(id: int)
signal button_pressed(button: String, player_id: int)
signal axis_changed(axis: String, value: float, player_id: int)

var connected_controllers = {}
var deadzone = 0.1

func _ready():
	# Check for already connected controllers
	for i in range(8): # Check first 8 possible controller slots
		if Input.get_connected_joypads().has(i):
			_on_joy_connection_changed(i, true)

	# Connect to controller connection signals
	Input.connect("joy_connection_changed", Callable(self, "_on_joy_connection_changed"))

func _on_joy_connection_changed(device: int, connected: bool):
	if connected:
		connected_controllers[device] = true
		var controller_name = Input.get_joy_name(device)
		print("Controller connected: ", controller_name, " (ID: ", device, ")")
		emit_signal("controller_connected", device)
	else:
		connected_controllers.erase(device)
		print("Controller disconnected (ID: ", device, ")")
		emit_signal("controller_disconnected", device)

func _process(_delta):
	# Process input from all connected controllers
	for controller_id in connected_controllers.keys():
		process_controller_input(controller_id)

func process_controller_input(controller_id: int):
	# Left stick movement
	var left_x = Input.get_joy_axis(controller_id, JOY_AXIS_LEFT_X)
	var left_y = Input.get_joy_axis(controller_id, JOY_AXIS_LEFT_Y)

	if abs(left_x) > deadzone or abs(left_y) > deadzone:
		emit_signal("axis_changed", "left_stick", Vector2(left_x, left_y), controller_id)

	# Right stick
	var right_x = Input.get_joy_axis(controller_id, JOY_AXIS_RIGHT_X)
	var right_y = Input.get_joy_axis(controller_id, JOY_AXIS_RIGHT_Y)

	if abs(right_x) > deadzone or abs(right_y) > deadzone:
		emit_signal("axis_changed", "right_stick", Vector2(right_x, right_y), controller_id)

	# Triggers
	var left_trigger = Input.get_joy_axis(controller_id, JOY_AXIS_TRIGGER_LEFT)
	var right_trigger = Input.get_joy_axis(controller_id, JOY_AXIS_TRIGGER_RIGHT)

	if left_trigger > deadzone:
		emit_signal("axis_changed", "left_trigger", left_trigger, controller_id)
	if right_trigger > deadzone:
		emit_signal("axis_changed", "right_trigger", right_trigger, controller_id)

	# Buttons
	check_button(controller_id, JOY_BUTTON_A, "a")
	check_button(controller_id, JOY_BUTTON_B, "b")
	check_button(controller_id, JOY_BUTTON_X, "x")
	check_button(controller_id, JOY_BUTTON_Y, "y")
	check_button(controller_id, JOY_BUTTON_START, "start")
	check_button(controller_id, JOY_BUTTON_BACK, "back")
	check_button(controller_id, JOY_BUTTON_LEFT_SHOULDER, "left_shoulder")
	check_button(controller_id, JOY_BUTTON_RIGHT_SHOULDER, "right_shoulder")
	check_button(controller_id, JOY_BUTTON_DPAD_UP, "dpad_up")
	check_button(controller_id, JOY_BUTTON_DPAD_DOWN, "dpad_down")
	check_button(controller_id, JOY_BUTTON_DPAD_LEFT, "dpad_left")
	check_button(controller_id, JOY_BUTTON_DPAD_RIGHT, "dpad_right")

func check_button(controller_id: int, button: int, button_name: String):
	if Input.is_joy_button_pressed(controller_id, button):
		emit_signal("button_pressed", button_name, controller_id)

func get_connected_controllers() -> Array:
	return connected_controllers.keys()

func is_controller_connected(controller_id: int) -> bool:
	return connected_controllers.has(controller_id)

func get_controller_name(controller_id: int) -> String:
	if is_controller_connected(controller_id):
		return Input.get_joy_name(controller_id)
	return ""

func rumble(controller_id: int, weak: float, strong: float, duration: float):
	if is_controller_connected(controller_id):
		Input.start_joy_vibration(controller_id, weak, strong, duration)

func stop_rumble(controller_id: int):
	if is_controller_connected(controller_id):
		Input.stop_joy_vibration(controller_id)
