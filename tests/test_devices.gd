extends AbstractTest


func _before_each() -> void:
	InputHelper.device = InputHelper.DEVICE_KEYBOARD
	InputHelper.device_index = -1
	InputHelper.has_detected_touchscreen = false
	InputHelper.has_detected_keyboard = false
	InputHelper.has_detected_joypad = false
	_skip_debounce()


# Device changes are debounced so pretend the last one was long ago.
func _skip_debounce() -> void:
	InputHelper.device_last_changed_at = -100000


func _touch(device: int = 0) -> InputEventScreenTouch:
	var event: InputEventScreenTouch = InputEventScreenTouch.new()
	event.pressed = true
	event.device = device
	return event


func _key(keycode: Key) -> InputEventKey:
	var event: InputEventKey = InputEventKey.new()
	event.keycode = keycode
	event.pressed = true
	return event


func test_can_detect_touchscreen() -> void:
	InputHelper._input(_touch())
	assert(InputHelper.has_detected_touchscreen, "Should detect the touchscreen.")
	assert(InputHelper.device == InputHelper.DEVICE_TOUCH, "Should change to touch.")
	assert(InputHelper.device_index == -1, "Should have no device index.")

	# The mouse click that Godot emulates from a touch shouldn't change the device.
	_skip_debounce()
	var click: InputEventMouseButton = InputEventMouseButton.new()
	click.pressed = true
	click.device = InputEvent.DEVICE_ID_EMULATION
	InputHelper._input(click)
	assert(InputHelper.device == InputHelper.DEVICE_TOUCH, "Should still be touch.")

	# A real mouse click should.
	click.device = 0
	InputHelper._input(click)
	assert(InputHelper.device == InputHelper.DEVICE_KEYBOARD, "Should change to keyboard.")
	assert(not InputHelper.has_detected_keyboard, "Should not detect a keyboard from the mouse.")


func test_ignores_emulated_touch() -> void:
	InputHelper._input(_touch(InputEvent.DEVICE_ID_EMULATION))
	assert(not InputHelper.has_detected_touchscreen, "Should not detect a touchscreen.")
	assert(InputHelper.device == InputHelper.DEVICE_KEYBOARD, "Should still be keyboard.")


func test_can_detect_keyboard() -> void:
	InputHelper.device = InputHelper.DEVICE_TOUCH

	InputHelper._input(_key(KEY_BACK))
	assert(not InputHelper.has_detected_keyboard, "Should not detect a keyboard from a system button.")
	assert(InputHelper.device == InputHelper.DEVICE_TOUCH, "Should still be touch.")

	InputHelper._input(_key(KEY_A))
	assert(InputHelper.has_detected_keyboard, "Should detect the keyboard.")
	assert(InputHelper.device == InputHelper.DEVICE_KEYBOARD, "Should change to keyboard.")


func test_can_detect_joypad() -> void:
	var motion: InputEventJoypadMotion = InputEventJoypadMotion.new()
	motion.axis_value = InputHelper.deadzone / 2
	InputHelper._input(motion)
	assert(not InputHelper.has_detected_joypad, "Should not detect a joypad from stick drift.")

	var button: InputEventJoypadButton = InputEventJoypadButton.new()
	button.pressed = true
	InputHelper._input(button)
	assert(InputHelper.has_detected_joypad, "Should detect the joypad.")


func test_detection_signals_emit_once() -> void:
	var counts: Dictionary = { touch = 0, key = 0 }
	var on_touch: Callable = func(): counts.touch += 1
	var on_key: Callable = func(): counts.key += 1
	InputHelper.touchscreen_detected.connect(on_touch)
	InputHelper.keyboard_detected.connect(on_key)

	InputHelper._input(_touch())
	InputHelper._input(_touch())
	InputHelper._input(_key(KEY_A))
	InputHelper._input(_key(KEY_B))

	InputHelper.touchscreen_detected.disconnect(on_touch)
	InputHelper.keyboard_detected.disconnect(on_key)

	assert(counts.touch == 1, "Should emit touchscreen_detected once.")
	assert(counts.key == 1, "Should emit keyboard_detected once.")


func test_can_get_device_from_event() -> void:
	assert(InputHelper.get_device_from_event(_touch()) == InputHelper.DEVICE_TOUCH, "Should be touch.")
	assert(InputHelper.get_device_from_event(_key(KEY_A)) == InputHelper.DEVICE_KEYBOARD, "Should be keyboard.")
