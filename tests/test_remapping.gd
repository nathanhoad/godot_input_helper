extends AbstractTest


# Only snapshot the actions defined in project.godot. Godot's built-in actions differ between platforms and engine versions.
const PROJECT_ACTIONS: PackedStringArray = ["ui_accept", "ui_test_empty"]
const SERIALIZED_INPUT_SNAPSHOT = '{"map":{"ui_accept":"key:Enter;mouse:1;joypad:1","ui_test_empty":""},"version":1}'
const SERIALIZED_ACCEPT_SNAPSHOT = '{"map":{"ui_accept":"key:Enter;key:Space;mouse:1"},"version":1}'
const DESERIALIZED_INPUT_SNAPSHOT = '{"map":{"ui_accept":"key:Enter;key:Space;mouse:1","ui_test_empty":"key:X|shift,ctrl;joypad:3;joypad:0|-1.000000"},"version":1}'


func _before_each() -> void:
	InputHelper.reset_all_actions()
	InputHelper.device = InputHelper.DEVICE_KEYBOARD


func test_can_serialize_and_deserialize_inputs() -> void:
	var inputs = InputHelper.serialize_inputs_for_actions(PROJECT_ACTIONS)
	assert(inputs == SERIALIZED_INPUT_SNAPSHOT, "Should match snapshot.")

	InputHelper.deserialize_inputs_for_actions(DESERIALIZED_INPUT_SNAPSHOT)
	inputs = InputHelper.serialize_inputs_for_actions(PROJECT_ACTIONS)
	assert(inputs == DESERIALIZED_INPUT_SNAPSHOT, "Should match snapshot.")

	inputs = InputHelper.serialize_inputs_for_actions([&"ui_accept"])
	assert(inputs == SERIALIZED_ACCEPT_SNAPSHOT, "Should match snapshot.")


func test_can_serialize_physical_keys() -> void:
	var physical_input = InputEventKey.new()
	physical_input.physical_keycode = KEY_COMMA
	physical_input.shift_pressed = true
	InputMap.action_erase_events(&"ui_test_empty")
	InputMap.action_add_event(&"ui_test_empty", physical_input)

	var inputs = InputHelper.serialize_inputs_for_action(&"ui_test_empty")
	assert(inputs == "key:Comma|physical,shift", "Should store the physical key, not its layout label.")

	InputHelper.deserialize_inputs_for_action(&"ui_test_empty", inputs)
	var loaded_input: InputEventKey = InputMap.action_get_events(&"ui_test_empty")[0]
	assert(loaded_input.physical_keycode == KEY_COMMA, "Should still be the physical Comma key.")
	assert(loaded_input.keycode == KEY_NONE, "Should not become a logical key.")
	assert(loaded_input.shift_pressed, "Should keep modifiers.")

	# Saves from before physical keys were stored load as logical keys
	InputHelper.deserialize_inputs_for_action(&"ui_test_empty", "key:Comma")
	loaded_input = InputMap.action_get_events(&"ui_test_empty")[0]
	assert(loaded_input.keycode == KEY_COMMA, "Should be the logical Comma key.")


func test_can_round_trip_all_inputs() -> void:
	var inputs = InputHelper.serialize_inputs_for_actions()
	assert(JSON.parse_string(inputs).map.size() == InputMap.get_actions().size(), "Should include every action.")

	InputHelper.deserialize_inputs_for_actions(inputs)
	assert(InputHelper.serialize_inputs_for_actions() == inputs, "Should be unchanged by a round trip.")


func test_can_manage_keyboard_or_joypad_input() -> void:
	var current_input = InputHelper.get_keyboard_or_joypad_input_for_action(&"ui_accept")
	assert(current_input.keycode == KEY_ENTER, "Should be the Enter key.")

	var next_input = InputEventKey.new()
	next_input.keycode = KEY_X
	InputHelper.set_keyboard_or_joypad_input_for_action(&"ui_accept", next_input)
	current_input = InputHelper.get_keyboard_or_joypad_input_for_action(&"ui_accept")
	assert(current_input.keycode == KEY_X, "Should be the X key.")

	InputHelper.device = InputHelper.DEVICE_XBOX_CONTROLLER

	current_input = InputHelper.get_keyboard_or_joypad_input_for_action(&"ui_left")
	assert(current_input.button_index == JOY_BUTTON_DPAD_LEFT, "Should be the Left button.")

	next_input = InputEventJoypadButton.new()
	next_input.button_index = JOY_BUTTON_LEFT_SHOULDER
	InputHelper.set_keyboard_or_joypad_input_for_action(&"ui_left", next_input)
	current_input = InputHelper.get_keyboard_or_joypad_input_for_action(&"ui_left")
	assert(current_input.button_index == JOY_BUTTON_LEFT_SHOULDER, "Should be the left shoulder button.")


func test_can_get_keyboard_or_joypad_inputs() -> void:
	var current_inputs = InputHelper.get_keyboard_or_joypad_inputs_for_action(&"ui_accept")
	assert(current_inputs.size() == 2, "Should have one input.")
	assert(current_inputs[0].keycode == KEY_ENTER, "Should be the Enter key.")
	assert(current_inputs[1].button_index == MOUSE_BUTTON_LEFT, "Should be the Left mouse button.")

	InputHelper.device = InputHelper.DEVICE_XBOX_CONTROLLER

	current_inputs = InputHelper.get_keyboard_or_joypad_inputs_for_action(&"ui_left")
	assert(current_inputs.size() == 2, "Should have two input.")
	assert(current_inputs[0].button_index == JOY_BUTTON_DPAD_LEFT, "Should be the Left button.")
	assert(current_inputs[1].axis == JOY_AXIS_LEFT_X, "Should be the Left button.")


func test_can_manage_keyboard_input() -> void:
	var old_input = InputHelper.get_keyboard_input_for_action(&"ui_accept")
	assert(old_input.keycode == KEY_ENTER, "Should be the Enter key.")

	var next_input = InputEventKey.new()
	next_input.keycode = KEY_X
	InputHelper.set_keyboard_input_for_action(&"ui_accept", next_input)
	next_input = InputHelper.get_keyboard_input_for_action(&"ui_accept")
	assert(next_input.keycode == KEY_X, "Should be the X key.")

	var alternative_input = InputEventMouseButton.new()
	alternative_input.button_index = MOUSE_BUTTON_MIDDLE
	InputHelper.replace_keyboard_input_at_index(&"ui_accept", 1, alternative_input)
	alternative_input = InputHelper.get_keyboard_inputs_for_action(&"ui_accept")[1]
	assert(alternative_input.button_index == MOUSE_BUTTON_MIDDLE, "Should be the Middle mouse button.")

	InputHelper.replace_keyboard_input_for_action(&"ui_accept", next_input, old_input)
	var replaced_input = InputHelper.get_keyboard_inputs_for_action(&"ui_accept")[0]
	assert(replaced_input.keycode == KEY_ENTER, "Should be the Enter key.")


func test_can_manage_joypad_input() -> void:
	var old_input = InputEventJoypadButton.new()
	old_input.button_index = JOY_BUTTON_A
	InputHelper.set_joypad_input_for_action(&"ui_accept", old_input)

	old_input = InputHelper.get_joypad_input_for_action(&"ui_accept")
	assert(old_input.button_index == JOY_BUTTON_A, "Should be the A button.")

	var next_input = InputEventJoypadButton.new()
	next_input.button_index = JOY_BUTTON_B
	InputHelper.set_joypad_input_for_action(&"ui_accept", next_input)
	next_input = InputHelper.get_joypad_input_for_action(&"ui_accept")
	assert(next_input.button_index == JOY_BUTTON_B, "Should be the B button.")

	var alternative_input = InputEventJoypadMotion.new()
	alternative_input.axis = JOY_AXIS_LEFT_X
	alternative_input.axis_value = 1
	InputHelper.replace_joypad_input_at_index(&"ui_accept", 1, alternative_input)
	alternative_input = InputHelper.get_joypad_inputs_for_action(&"ui_accept")[1]
	assert(alternative_input.axis == JOY_AXIS_LEFT_X, "Should be the Left X axis.")
	assert(alternative_input.axis_value == 1, "Should be the Left X axis value 1.")

	InputHelper.replace_joypad_input_for_action(&"ui_accept", next_input, old_input)
	var replaced_input = InputHelper.get_joypad_inputs_for_action(&"ui_accept")[0]
	assert(replaced_input.button_index == JOY_BUTTON_A, "Should be the A button.")


func test_will_emit_changed_signal() -> void:
	var empty_input = InputHelper.get_joypad_input_for_action(&"ui_test_empty")
	assert(empty_input == null, "Should be no button for ui_test_empty.")

	# We have to use a dictionary because integers pass by value
	var signal_calls: Dictionary = { count = 0 }
	var on_joypad_input_changed: Callable
	on_joypad_input_changed = func(_action, _input):
		signal_calls.count += 1
	InputHelper.joypad_input_changed.connect(on_joypad_input_changed)

	# Set it from nothing
	var next_input = InputEventJoypadButton.new()
	next_input.button_index = JOY_BUTTON_RIGHT_SHOULDER
	InputHelper.set_joypad_input_for_action(&"ui_test_empty", next_input)
	assert(signal_calls.count == 1, "Should have emitted signal.")

	# Replace it
	var next_next_input = InputEventJoypadButton.new()
	next_next_input.button_index = JOY_BUTTON_B
	InputHelper.set_joypad_input_for_action(&"ui_test_empty", next_next_input, false)
	assert(signal_calls.count == 2, "Should have emitted signal.")

	InputHelper.joypad_input_changed.disconnect(on_joypad_input_changed)
