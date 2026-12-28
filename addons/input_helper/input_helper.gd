extends Node


signal device_changed(device: String, device_index: int)
signal keyboard_input_changed(action: String, input: InputEvent)
signal joypad_input_changed(action: String, input: InputEvent)
signal joypad_changed(device_index: int, is_connected: bool)
## Emitted the first time in this session that the player touches the screen, which confirms that
## the device has a touchscreen. Not emitted if the touchscreen was already known about at
## startup (see [member has_detected_touchscreen]).
signal touchscreen_detected()
## Emitted the first time in this session that the player presses a key on a physical keyboard,
## which confirms that the device has one.
signal keyboard_detected()
## Emitted the first time in this session that the player actually uses a joypad. To know when
## one is merely connected, use [signal joypad_changed].
signal joypad_detected()

const ALL_DEVICES = -1

const DEVICE_KEYBOARD = "keyboard"
const DEVICE_TOUCH = "touch"
const DEVICE_XBOX_CONTROLLER = "xbox"
const DEVICE_SWITCH_CONTROLLER = "switch"
const DEVICE_PLAYSTATION_CONTROLLER = "playstation"
const DEVICE_STEAMDECK_CONTROLLER = "steamdeck"
const DEVICE_GENERIC = "generic"

const SUB_DEVICE_XBOX_ONE_CONTROLLER = "xbox_one"
const SUB_DEVICE_XBOX_SERIES_CONTROLLER = "xbox_series"

const SUB_DEVICE_PLAYSTATION3_CONTROLLER = "playstation3"
const SUB_DEVICE_PLAYSTATION4_CONTROLLER = "playstation4"
const SUB_DEVICE_PLAYSTATION5_CONTROLLER = "playstation5"

const SUB_DEVICE_SWITCH_JOYCON_LEFT_CONTROLLER = "switch_left_joycon"
const SUB_DEVICE_SWITCH_JOYCON_RIGHT_CONTROLLER = "switch_right_joycon"

const XBOX_BUTTON_LABELS = ["A", "B", "X", "Y", "Back", "Guide", "Start", "Left Stick", "Right Stick", "LB", "RB", "Up", "Down", "Left", "Right", "Share", "Paddle 1", "Paddle 2", "Paddle 3", "Paddle 4"]
const XBOX_ONE_BUTTON_LABELS = ["A", "B", "X", "Y", "View", "Guide", "Menu", "Left Stick", "Right Stick", "LB", "RB", "Up", "Down", "Left", "Right", "Share", "Paddle 1", "Paddle 2", "Paddle 3", "Paddle 4"]
const XBOX_SERIES_BUTTON_LABELS = ["A", "B", "X", "Y", "View", "Guide", "Menu", "Left Stick", "Right Stick", "LB", "RB", "Up", "Down", "Left", "Right", "Share", "Paddle 1", "Paddle 2", "Paddle 3", "Paddle 4"]
const STEAMDECK_BUTTON_LABELS = ["A", "B", "X", "Y", "View", "?", "Options", "Left Stick", "Right Stick", "L1", "R1", "Up", "Down", "Left", "Right", "", "", "", "", ""]
# Note: share and home buttons are not recognized
const SWITCH_BUTTON_LABELS = ["B", "A", "Y", "X", "Minus", "", "Plus", "Left Stick", "Right Stick", "LS", "RS", "Up", "Down", "Left", "Right", "Capture"]
# Mapping for left and right joypad connected together (extended gamepad)
# Left Stick is Axis 0 and 1
# Right Stick is Axis 2 and 3
# ZL and ZR are Axis 4 and 5
const SWITCH_EXTENDED_GAMEPAD_BUTTON_LABELS = ["B", "A", "Y", "X", "Minus", "", "Plus", "Left Stick", "Right Stick", "L", "R", "Up", "Down", "Left", "Right", "Capture"]
# The PS3 controller has Select/Start and no touchpad or microphone
const PLAYSTATION_3_BUTTON_LABELS = ["Cross", "Circle", "Square", "Triangle", "Select", "PS", "Start", "L3", "R3", "L1", "R1", "Up", "Down", "Left", "Right"]
const PLAYSTATION_4_BUTTON_LABELS = ["Cross", "Circle", "Square", "Triangle", "Share", "PS", "Options", "L3", "R3", "L1", "R1", "Up", "Down", "Left", "Right", "Microphone", "", "", "", "", "Touchpad"]
# Deprecated: use PLAYSTATION_3_BUTTON_LABELS or PLAYSTATION_4_BUTTON_LABELS
const PLAYSTATION_3_4_BUTTON_LABELS = PLAYSTATION_4_BUTTON_LABELS
# Note: Microphone does not work on PC / touchpad is not recognized
const PLAYSTATION_5_BUTTON_LABELS = ["Cross", "Circle", "Square", "Triangle", "Create", "PS", "Options", "L3", "R3", "L1", "R1", "Up", "Down", "Left", "Right", "Microphone", "", "", "", "", "Touchpad"]

const SERIAL_VERSION = 1

# Everything that is known about each device, in the order that they are checked:
#
# - family: the simplified device that this device is a kind of.
# - keywords: what to look for in a joypad's name to identify it as this device.
# - simplified_keywords: more things to look for, but only when identifying the family (these
#   are too vague to tell which specific device it is).
# - steam_types: what Steam Input calls this device when it is behind a virtual gamepad.
# - labels: the names of the buttons.
#
# The first device with a matching keyword wins so more specific devices have to come before
# the vaguer ones (eg. "Xbox One Controller" before "XBox").
const DEVICES = {
	SUB_DEVICE_XBOX_ONE_CONTROLLER: {
		family = DEVICE_XBOX_CONTROLLER,
		keywords = ["Xbox One Controller"],
		steam_types = ["xboxone"],
		labels = XBOX_ONE_BUTTON_LABELS
	},
	SUB_DEVICE_XBOX_SERIES_CONTROLLER: {
		family = DEVICE_XBOX_CONTROLLER,
		keywords = ["Xbox Series Controller", "Xbox Wireless Controller"],
		labels = XBOX_SERIES_BUTTON_LABELS
	},
	DEVICE_XBOX_CONTROLLER: {
		family = DEVICE_XBOX_CONTROLLER,
		keywords = ["XInput", "XBox"],
		steam_types = ["xbox360"],
		labels = XBOX_BUTTON_LABELS
	},
	SUB_DEVICE_PLAYSTATION3_CONTROLLER: {
		family = DEVICE_PLAYSTATION_CONTROLLER,
		keywords = ["PS3"],
		steam_types = ["ps3"],
		labels = PLAYSTATION_3_BUTTON_LABELS
	},
	SUB_DEVICE_PLAYSTATION4_CONTROLLER: {
		family = DEVICE_PLAYSTATION_CONTROLLER,
		keywords = ["Nacon Revolution Unlimited Pro Controller", "PS4", "DUALSHOCK 4"],
		steam_types = ["ps4"],
		labels = PLAYSTATION_4_BUTTON_LABELS
	},
	SUB_DEVICE_PLAYSTATION5_CONTROLLER: {
		family = DEVICE_PLAYSTATION_CONTROLLER,
		keywords = ["Sony DualSense", "PS5", "DualSense Wireless Controller"],
		steam_types = ["ps5"],
		labels = PLAYSTATION_5_BUTTON_LABELS
	},
	DEVICE_PLAYSTATION_CONTROLLER: {
		family = DEVICE_PLAYSTATION_CONTROLLER,
		simplified_keywords = ["Sony", "DualSense"],
		labels = PLAYSTATION_5_BUTTON_LABELS
	},
	DEVICE_STEAMDECK_CONTROLLER: {
		family = DEVICE_STEAMDECK_CONTROLLER,
		keywords = ["Steam"],
		labels = STEAMDECK_BUTTON_LABELS
	},
	DEVICE_SWITCH_CONTROLLER: {
		family = DEVICE_SWITCH_CONTROLLER,
		keywords = ["Switch", "Joy-Con (L/R)", "PowerA Core Controller"],
		simplified_keywords = ["Joy-Con"],
		steam_types = ["switchpro", "joyconpair"],
		labels = SWITCH_EXTENDED_GAMEPAD_BUTTON_LABELS
	},
	SUB_DEVICE_SWITCH_JOYCON_LEFT_CONTROLLER: {
		family = DEVICE_SWITCH_CONTROLLER,
		keywords = ["Joy-Con (L)"],
		steam_types = ["joyconleft"],
		labels = SWITCH_BUTTON_LABELS
	},
	SUB_DEVICE_SWITCH_JOYCON_RIGHT_CONTROLLER: {
		family = DEVICE_SWITCH_CONTROLLER,
		keywords = ["joy-Con (R)"],
		steam_types = ["joyconright"],
		labels = SWITCH_BUTTON_LABELS
	},
	DEVICE_GENERIC: {
		family = DEVICE_GENERIC,
		labels = XBOX_BUTTON_LABELS
	},
}
# How often to check if Steam has rewritten its virtual gamepad info file.
const STEAM_VIRTUAL_GAMEPAD_INFO_CHECK_INTERVAL_MS = 3000

## Force every joypad to be treated as this device (eg. [constant DEVICE_PLAYSTATION_CONTROLLER])
## no matter what it reports itself as. Useful for a "button prompts" option in your settings
## menu. Set to [code]""[/code] to go back to detecting the device.
var joypad_device_override: String = "":
	set(value):
		joypad_device_override = value
		_refresh_joypad_device()
## An optional [Callable] that is given a joypad device index and returns the device name to use
## for it (eg. [constant DEVICE_PLAYSTATION_CONTROLLER]), or [code]""[/code] to let Input Helper
## detect the device. Use this to plug in another source of truth (like the Steamworks SDK).
var joypad_device_resolver: Callable = Callable():
	set(value):
		joypad_device_resolver = value
		_refresh_joypad_device()
## The file that Steam describes its virtual gamepads in. Steam Input hides the real controller
## behind a virtual Xbox controller and this file is the only way to know what the player is
## actually holding. Steam sets this when it launches the game so there is no need to change it.
var steam_virtual_gamepad_info_path: String = OS.get_environment("SteamVirtualGamepadInfo"):
	set(value):
		steam_virtual_gamepad_info_path = value
		_steam_virtual_gamepads_checked_at = -1

# The slots from Steam's virtual gamepad info file, keyed by slot number.
var _steam_virtual_gamepads: Dictionary = {}
var _steam_virtual_gamepads_modified_at: int = -1
var _steam_virtual_gamepads_checked_at: int = -1

## The deadzone to ignore for joypad motion
var deadzone: float = 0.5
## The mouse distance to ignore before movement is assumed
var mouse_motion_threshold: int = 100
## The last known joypad device name (or "" if no joypad detected)
var last_known_joypad_device: String = get_joypad_device_name(0) if Input.get_connected_joypads().size() > 0 else ""
## The last known joypad index
var last_known_joypad_index: int = 0 if Input.get_connected_joypads().size() > 0 else -1

## True if the platform reported a touchscreen at startup, or once the player has touched the
## screen in this session.
var has_detected_touchscreen: bool = has_touchscreen()
## True once the player has pressed a key on a physical keyboard in this session.
var has_detected_keyboard: bool = false
## True once the player has actually used a joypad in this session. To know if one is merely
## connected, use [method has_joypad].
var has_detected_joypad: bool = false

## Used internally
var device_last_changed_at: int = 0
var _last_known_granular_joypad_device: String = get_joypad_device_name(0, true)

@onready var device: String = guess_device_name()
@onready var device_index: int = 0 if has_joypad() else -1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	if not Engine.has_singleton("InputHelper"):
		Engine.register_singleton("InputHelper", self)

	Input.joy_connection_changed.connect(func(device_index, is_connected):
		# Steam rewrites its virtual gamepad info when controllers come and go.
		_steam_virtual_gamepads_checked_at = -1
		joypad_changed.emit(device_index, is_connected))


func _input(event: InputEvent) -> void:
	_detect_input_devices(event)

	var next_device: String = device
	var next_device_index: int = device_index

	# Did we just touch the screen?
	if _is_touch_event(event):
		next_device = DEVICE_TOUCH
		next_device_index = -1

	# Mouse events that Godot emulated from a touch and keys that didn't come
	# from a physical keyboard don't tell us anything about the device.
	elif _is_emulated_event(event) or (event is InputEventKey and not _is_physical_key_event(event)):
		pass

	# Did we just press a key on the keyboard or move the mouse?
	elif event is InputEventKey \
		or event is InputEventMouseButton \
		or (event is InputEventMouseMotion and (event as InputEventMouseMotion).relative.length_squared() > mouse_motion_threshold):
		next_device = DEVICE_KEYBOARD
		next_device_index = -1

	# Did we just use a joypad?
	elif _is_joypad_event(event):
		next_device = get_joypad_device_name(event.device)
		last_known_joypad_device = next_device
		next_device_index = event.device
		last_known_joypad_index = next_device_index

		_last_known_granular_joypad_device = get_joypad_device_name(event.device, true)

	# Debounce changes for 1 second because some joypads register twice in Windows for some reason
	var not_changed_in_last_second = Engine.get_frames_drawn() - device_last_changed_at > Engine.get_frames_per_second()
	if (next_device != device or next_device_index != device_index) and not_changed_in_last_second:
		device_last_changed_at = Engine.get_frames_drawn()

		device = next_device
		device_index = next_device_index
		device_changed.emit(device, device_index)


# Detect from the first real input of each kind which input devices the player is using. Godot
# can't list keyboards and only some platforms report a touchscreen, so this is the only reliable
# way to know.
func _detect_input_devices(event: InputEvent) -> void:
	if _is_touch_event(event):
		if not has_detected_touchscreen:
			has_detected_touchscreen = true
			touchscreen_detected.emit()
	elif event is InputEventKey and event.pressed and _is_physical_key_event(event):
		if not has_detected_keyboard:
			has_detected_keyboard = true
			keyboard_detected.emit()
	elif _is_joypad_event(event) and (event is InputEventJoypadMotion or event.pressed):
		if not has_detected_joypad:
			has_detected_joypad = true
			joypad_detected.emit()


# Is this an event that Godot emulated from another kind of input (a mouse event from a touch, or
# a touch from a mouse event)?
func _is_emulated_event(event: InputEvent) -> bool:
	return event.device == InputEvent.DEVICE_ID_EMULATION


# Is this a real touch on a touchscreen?
func _is_touch_event(event: InputEvent) -> bool:
	return (event is InputEventScreenTouch or event is InputEventScreenDrag) and not _is_emulated_event(event)


# Did this key event come from a physical keyboard? System buttons (eg. the Android back button)
# and on-screen keyboards also send key events.
func _is_physical_key_event(event: InputEventKey) -> bool:
	if event.keycode in [KEY_BACK, KEY_MENU, KEY_VOLUMEUP, KEY_VOLUMEDOWN, KEY_VOLUMEMUTE]:
		return false
	if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD) and DisplayServer.virtual_keyboard_get_height() > 0:
		return false
	return true


# Is this a joypad button or a joypad axis moved beyond the deadzone?
func _is_joypad_event(event: InputEvent) -> bool:
	return event is InputEventJoypadButton \
		or (event is InputEventJoypadMotion and abs(event.axis_value) > deadzone)


## Get the name of a joypad
func get_joy_name(at_device_index: int) -> String:
	var joy_name: String = Input.get_joy_name(at_device_index)
	if joy_name == "" and Input.get_joy_info(at_device_index).size() > 0 and "xinput" in Input.get_joy_info(at_device_index).keys()[0]:
		joy_name = "XInput"
	return joy_name


## Get the device name for an event
func get_device_from_event(event: InputEvent) -> String:
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		return DEVICE_TOUCH
	elif event is InputEventKey or event is InputEventMouseButton or event is InputEventMouseMotion:
		return DEVICE_KEYBOARD
	elif event is InputEventJoypadButton or event is InputEventJoypadMotion:
		return get_joypad_device_name(event.device)
	else:
		return DEVICE_GENERIC


## Get the device name for an event
func get_device_index_from_event(event: InputEvent) -> int:
	if event is InputEventJoypadButton or event is InputEventJoypadMotion:
		return event.device
	else:
		return -1


## Convert a Godot device identifier to a simplified string
func get_simplified_device_name(raw_name: String, force_granular_identifier: bool = false) -> String:
	var use_granular_identifier: bool = force_granular_identifier or InputHelperSettings.get_setting(InputHelperSettings.USE_GRANULAR_DEVICE_IDENTIFIERS, false)

	var lowercase_name: String = raw_name.to_lower()
	for device_key: String in DEVICES:
		var details: Dictionary = DEVICES[device_key]
		var keywords: Array = details.get("keywords", [])
		if not use_granular_identifier:
			keywords = keywords + details.get("simplified_keywords", [])

		for keyword: String in keywords:
			if keyword.to_lower() in lowercase_name:
				return device_key if use_granular_identifier else details.family

	return DEVICE_GENERIC


## Get the simplified device name of a connected joypad. Unlike [method get_simplified_device_name]
## this looks past Steam Input's virtual gamepad to the controller that the player is actually
## holding, and respects [member joypad_device_override] and [member joypad_device_resolver].
func get_joypad_device_name(at_device_index: int, force_granular_identifier: bool = false) -> String:
	if joypad_device_override != "":
		return joypad_device_override

	if joypad_device_resolver.is_valid():
		var resolved_name: Variant = joypad_device_resolver.call(at_device_index)
		if (resolved_name is String or resolved_name is StringName) and resolved_name != "":
			return resolved_name

	var joy_name: String = get_joy_name(at_device_index)
	var joy_info: Dictionary = Input.get_joy_info(at_device_index)

	var steam_name: String = _get_steam_device_name(joy_info, force_granular_identifier)
	if steam_name != "":
		return steam_name

	var simplified_name: String = get_simplified_device_name(joy_name, force_granular_identifier)
	# Steam's virtual gamepad is only a Steam Deck when it's actually on a Steam Deck. Anywhere
	# else we don't know what's behind it so go with the Xbox controller that it's pretending to be.
	if simplified_name == DEVICE_STEAMDECK_CONTROLLER and "virtual gamepad" in joy_name.to_lower() and not is_steam_deck():
		return DEVICE_XBOX_CONTROLLER
	return simplified_name


## Check if a joypad is one of Steam Input's virtual gamepads.
func is_steam_input_joypad(at_device_index: int) -> bool:
	return Input.get_joy_info(at_device_index).has("steam_input_index")


## Check if the game was launched by Steam on a Steam Deck.
func is_steam_deck() -> bool:
	return OS.get_environment("SteamDeck") == "1"


# Work out the real controller behind one of Steam Input's virtual gamepads. Returns "" if the
# joypad isn't a Steam virtual gamepad or if Steam hasn't said what is behind it.
func _get_steam_device_name(joy_info: Dictionary, use_granular_identifier: bool = false) -> String:
	if not joy_info.has("steam_input_index"): return ""

	var gamepad: Dictionary = _get_steam_virtual_gamepad(joy_info.steam_input_index)
	if gamepad.is_empty(): return ""

	var gamepad_name: String = gamepad.get("name", "")
	if "steam deck" in gamepad_name.to_lower():
		return DEVICE_STEAMDECK_CONTROLLER

	use_granular_identifier = use_granular_identifier or InputHelperSettings.get_setting(InputHelperSettings.USE_GRANULAR_DEVICE_IDENTIFIERS, false)
	var gamepad_type: String = gamepad.get("type", "").to_lower().trim_prefix("*")
	for device_key: String in DEVICES:
		if gamepad_type in DEVICES[device_key].get("steam_types", []):
			return device_key if use_granular_identifier else DEVICES[device_key].family

	# Steam didn't give a type that we know so see if the name of the real controller helps.
	var simplified_name: String = get_simplified_device_name(gamepad_name, use_granular_identifier)
	if simplified_name != DEVICE_GENERIC:
		return simplified_name

	return ""


# Find the slot in Steam's virtual gamepad info for a joypad's "steam_input_index".
func _get_steam_virtual_gamepad(steam_input_index: Variant) -> Dictionary:
	_reload_steam_virtual_gamepads()
	if _steam_virtual_gamepads.is_empty(): return {}

	# Current versions of Godot give the Steam Input handle of the gamepad...
	var handle: int = _parse_steam_integer(str(steam_input_index))
	if handle != 0:
		for gamepad: Dictionary in _steam_virtual_gamepads.values():
			if gamepad.get("handle", 0) == handle:
				return gamepad

	# ...and older versions give the slot.
	return _steam_virtual_gamepads.get(handle, {})


# Reload Steam's virtual gamepad info if it has changed since we last looked.
func _reload_steam_virtual_gamepads() -> void:
	if steam_virtual_gamepad_info_path == "":
		_steam_virtual_gamepads = {}
		return

	var now: int = Time.get_ticks_msec()
	if _steam_virtual_gamepads_checked_at > -1 and now - _steam_virtual_gamepads_checked_at < STEAM_VIRTUAL_GAMEPAD_INFO_CHECK_INTERVAL_MS: return
	_steam_virtual_gamepads_checked_at = now

	if not FileAccess.file_exists(steam_virtual_gamepad_info_path):
		_steam_virtual_gamepads = {}
		_steam_virtual_gamepads_modified_at = -1
		return

	var modified_at: int = FileAccess.get_modified_time(steam_virtual_gamepad_info_path)
	if modified_at == _steam_virtual_gamepads_modified_at and modified_at != 0: return

	var file: FileAccess = FileAccess.open(steam_virtual_gamepad_info_path, FileAccess.READ)
	if file == null: return

	_steam_virtual_gamepads_modified_at = modified_at
	_steam_virtual_gamepads = _parse_steam_virtual_gamepad_info(file.get_as_text())


# Parse Steam's virtual gamepad info, which looks like:
#
#   [slot 0]
#   name=PS5 Controller
#   VID=0x054c
#   PID=0x0ce6
#   type=ps5
#   handle=123456789
#
# Note to self: while the format looks like a ConfigFile it can't be parsed that way.
func _parse_steam_virtual_gamepad_info(text: String) -> Dictionary:
	var gamepads: Dictionary = {}
	var slot: int = -1

	for line: String in text.split("\n"):
		line = line.strip_edges()

		if line.begins_with("[slot ") and line.ends_with("]"):
			slot = line.trim_prefix("[slot ").trim_suffix("]").to_int()
			# Only the first mention of a slot counts.
			if gamepads.has(slot):
				slot = -1
			else:
				gamepads[slot] = {}
			continue

		var separator_index: int = line.find("=")
		if slot == -1 or separator_index == -1: continue

		var key: String = line.substr(0, separator_index).strip_edges()
		var value: String = line.substr(separator_index + 1).strip_edges()
		match key:
			"name", "type":
				gamepads[slot][key] = value
			"VID":
				gamepads[slot]["vendor_id"] = _parse_steam_integer(value)
			"PID":
				gamepads[slot]["product_id"] = _parse_steam_integer(value)
			"handle":
				gamepads[slot]["handle"] = _parse_steam_integer(value)

	return gamepads


# Parse a decimal or hexadecimal integer. Steam Input handles are unsigned 64 bit numbers so big ones are wrapped
# around to match how Godot reports them.
func _parse_steam_integer(text: String) -> int:
	text = text.strip_edges().to_lower()

	var is_negative: bool = text.begins_with("-")
	text = text.trim_prefix("-")

	var base: int = 10
	if text.begins_with("0x"):
		base = 16
		text = text.trim_prefix("0x")

	var value: int = 0
	for character: String in text:
		var digit: int = "0123456789abcdef".find(character)
		if digit == -1 or digit >= base: break
		value = value * base + digit

	return -value if is_negative else value


# Joypad names might have changed so work out the current joypad again.
func _refresh_joypad_device() -> void:
	if not is_node_ready(): return
	if last_known_joypad_index < 0 or not last_known_joypad_index in Input.get_connected_joypads(): return

	last_known_joypad_device = get_joypad_device_name(last_known_joypad_index)
	_last_known_granular_joypad_device = get_joypad_device_name(last_known_joypad_index, true)

	var is_using_joypad: bool = device_index == last_known_joypad_index and not device in [DEVICE_KEYBOARD, DEVICE_TOUCH]
	if is_using_joypad and device != last_known_joypad_device:
		device = last_known_joypad_device
		device_changed.emit(device, device_index)


## Check if there is a connected joypad
func has_joypad() -> bool:
	return Input.get_connected_joypads().size() > 0


## Check if the platform reports a touchscreen. Only mobile and web report one reliably so
## a [code]false[/code] here doesn't necessarily rule one out. See [member has_detected_touchscreen].
func has_touchscreen() -> bool:
	# Emulated touch makes Godot report a touchscreen even when there isn't one.
	if ProjectSettings.get_setting("input_devices/pointing/emulate_touch_from_mouse", false):
		return false
	return DisplayServer.is_touchscreen_available()


## Guess the initial input device
func guess_device_name() -> String:
	if has_joypad():
		return get_joypad_device_name(0)
	elif has_touchscreen() and (OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")):
		return DEVICE_TOUCH
	else:
		return DEVICE_KEYBOARD


#region Mapping


func reset_all_actions() -> void:
	InputMap.load_from_project_settings()
	for action in InputMap.get_actions():
		var input: InputEvent = get_joypad_input_for_action(action)
		if input != null:
			joypad_input_changed.emit(action, input)

		input = get_keyboard_input_for_action(action)
		if input != null:
			keyboard_input_changed.emit(action, input)


## Set the key or button for an action
func set_keyboard_or_joypad_input_for_action(action: String, event: InputEvent, swap_if_taken: bool = true) -> void:
	if event is InputEventKey or event is InputEventMouse:
		set_keyboard_input_for_action(action, event, swap_if_taken)
	elif event is InputEventJoypadButton:
		set_joypad_input_for_action(action, event, swap_if_taken)


## Get the key or button for a given action depending on the current device
func get_keyboard_or_joypad_input_for_action(action: String) -> InputEvent:
	if device == DEVICE_KEYBOARD:
		return get_keyboard_input_for_action(action)
	else:
		return get_joypad_input_for_action(action)


## Get the key or button for a given action depending on the current device
func get_keyboard_or_joypad_inputs_for_action(action: String) -> Array[InputEvent]:
	if device == DEVICE_KEYBOARD:
		return get_keyboard_inputs_for_action(action)
	else:
		return get_joypad_inputs_for_action(action)


## Get a text label for a given input
func get_label_for_input(input: InputEvent) -> String:
	if input == null: return ""

	if input is InputEventKey:
		if input.physical_keycode > 0 :
			var keycode: Key = DisplayServer.keyboard_get_keycode_from_physical(input.physical_keycode) if DisplayServer.keyboard_get_current_layout() > -1 else input.physical_keycode
			return OS.get_keycode_string(keycode)
		elif input.keycode > 0:
			return OS.get_keycode_string(input.keycode)
		else:
			return input.as_text()

	elif input is InputEventMouseButton:
		match input.button_index:
			MOUSE_BUTTON_LEFT:
				return "Mouse Left Button"
			MOUSE_BUTTON_MIDDLE:
				return "Mouse Middle Button"
			MOUSE_BUTTON_RIGHT:
				return "Mouse Right Button"
		return "Mouse Button %d" % input.button_index

	elif input is InputEventJoypadButton:
		var labels: Array = DEVICES.get(_last_known_granular_joypad_device, {}).get("labels", [])
		if input.button_index < labels.size():
			return "%s Button" % labels[input.button_index]
		else:
			return "Button %d" % input.button_index

	elif input is InputEventJoypadMotion:
		var motion: InputEventJoypadMotion = input as InputEventJoypadMotion
		match motion.axis:
			JOY_AXIS_LEFT_X:
				return "Left Stick %s" % ("Left" if motion.axis_value < 0 else "Right")
			JOY_AXIS_LEFT_Y:
				return "Left Stick %s" % ("Up" if motion.axis_value < 0 else "Down")
			JOY_AXIS_RIGHT_X:
				return "Right Stick %s" % ("Left" if motion.axis_value < 0 else "Right")
			JOY_AXIS_RIGHT_Y:
				return "Right Stick %s" % ("Up" if motion.axis_value < 0 else "Down")
			JOY_AXIS_TRIGGER_LEFT:
				return "Left Trigger"
			JOY_AXIS_TRIGGER_RIGHT:
				return "Right Trigger"

	return input.as_text()


## Serialize a single action's inputs.
func serialize_inputs_for_action(action: StringName) -> String:
	var action_inputs: PackedStringArray = []
	var inputs: Array[InputEvent] = InputMap.action_get_events(action)
	for input in inputs:
		if input is InputEventKey:
			var s: String
			var modifiers: Array[String] = []
			if input.physical_keycode > 0:
				s = OS.get_keycode_string(input.physical_keycode)
				modifiers.append("physical")
			elif input.keycode > 0:
				s = OS.get_keycode_string(input.keycode)
			else:
				s = get_label_for_input(input)
			if input.alt_pressed:
				modifiers.append("alt")
			if input.shift_pressed:
				modifiers.append("shift")
			if input.ctrl_pressed:
				modifiers.append("ctrl")
			if input.meta_pressed:
				modifiers.append("meta")
			if not modifiers.is_empty():
				s += "|" + ",".join(modifiers)
			action_inputs.append("key:%s" % s)
		elif input is InputEventMouseButton:
			action_inputs.append("mouse:%d" % input.button_index)
		elif input is InputEventJoypadButton:
			action_inputs.append("joypad:%d" % input.button_index)
		elif input is InputEventJoypadMotion:
			action_inputs.append("joypad:%d|%f" % [input.axis, input.axis_value])

	return ";".join(action_inputs)


## Serialize a list of action inputs to string. If actions is empty then it will serialize
## all actions.
func serialize_inputs_for_actions(actions: PackedStringArray = []) -> String:
	if actions == null or actions.is_empty():
		actions = InputMap.get_actions()

	var map: Dictionary = {}
	for action in actions:
		map[action] = serialize_inputs_for_action(action)

	return JSON.stringify({
		version = SERIAL_VERSION,
		map = map
	})


## Deserialize a single action's inputs.
func deserialize_inputs_for_action(action: String, serialized_inputs: String) -> void:
	InputMap.action_erase_events(action)
	var action_inputs: PackedStringArray = serialized_inputs.split(";")
	for action_input in action_inputs:
		var bits: PackedStringArray = action_input.split(":")

		# Ignore any empty actions
		if bits.size() < 2: continue

		var input_type: String = bits[0]
		var input_details: String = bits[1]

		match input_type:
			"key":
				var keyboard_input = InputEventKey.new()
				var detail_bits: PackedStringArray = input_details.split("|")
				var key: Key = OS.find_keycode_from_string(detail_bits[0])
				var modifiers: PackedStringArray = detail_bits[1].split(",") if detail_bits.size() > 1 else PackedStringArray()
				if modifiers.has("physical"):
					keyboard_input.physical_keycode = key
				else:
					keyboard_input.keycode = key
				keyboard_input.alt_pressed = modifiers.has("alt")
				keyboard_input.shift_pressed = modifiers.has("shift")
				keyboard_input.ctrl_pressed = modifiers.has("ctrl")
				keyboard_input.meta_pressed = modifiers.has("meta")
				InputMap.action_add_event(action, keyboard_input)
				keyboard_input_changed.emit(action, keyboard_input)

			"mouse":
				var mouse_input = InputEventMouseButton.new()
				mouse_input.button_index = int(input_details)
				InputMap.action_add_event(action, mouse_input)
				keyboard_input_changed.emit(action, mouse_input)

			"joypad":
				if "|" in str(input_details):
					var joypad_motion_input = InputEventJoypadMotion.new()
					var joypad_bits = input_details.split("|")
					joypad_motion_input.axis = int(joypad_bits[0])
					joypad_motion_input.axis_value = float(joypad_bits[1])
					joypad_motion_input.device = ALL_DEVICES
					InputMap.action_add_event(action, joypad_motion_input)
					joypad_input_changed.emit(action, joypad_motion_input)
				else:
					var joypad_input = InputEventJoypadButton.new()
					joypad_input.button_index = int(input_details)
					joypad_input.device = ALL_DEVICES
					InputMap.action_add_event(action, joypad_input)
					joypad_input_changed.emit(action, joypad_input)


## Deserialise a list of actions' inputs.
func deserialize_inputs_for_actions(serialized_inputs: String) -> void:
	var data: Dictionary = JSON.parse_string(serialized_inputs)

	# Use legacy deserialization
	if not data.has("version"):
		_deprecated_deserialize_inputs_for_actions(serialized_inputs)
		return

	# Version 1
	for action in data.map.keys():
		deserialize_inputs_for_action(action, data.map[action])


# Load inputs from a serialized string. [deprecated]
func _deprecated_deserialize_inputs_for_actions(string: String) -> void:
	var map: Dictionary = JSON.parse_string(string)
	for action in map.keys():
		InputMap.action_erase_events(action)

		for key in map[action]["keyboard"]:
			var keyboard_input = InputEventKey.new()
			if "|" in key:
				var bits = key.split("|")
				keyboard_input.keycode = OS.find_keycode_from_string(bits[0])
				bits = bits[1].split(",")
				if bits.has("alt"):
					keyboard_input.alt_pressed = true
				if bits.has("shift"):
					keyboard_input.shift_pressed = true
				if bits.has("ctrl"):
					keyboard_input.ctrl_pressed = true
				if bits.has("meta"):
					keyboard_input.meta_pressed = true
			else:
				keyboard_input.keycode = OS.find_keycode_from_string(key)
			InputMap.action_add_event(action, keyboard_input)

		for button_index in map[action]["mouse"]:
			var mouse_input = InputEventMouseButton.new()
			mouse_input.button_index = int(button_index)
			InputMap.action_add_event(action, mouse_input)

		for button_index_or_motion in map[action]["joypad"]:
			if "|" in str(button_index_or_motion):
				var joypad_motion_input = InputEventJoypadMotion.new()
				var bits = button_index_or_motion.split("|")
				joypad_motion_input.axis = int(bits[0])
				joypad_motion_input.axis_value = float(bits[1])
				InputMap.action_add_event(action, joypad_motion_input)
			else:
				var joypad_input = InputEventJoypadButton.new()
				joypad_input.button_index = int(button_index_or_motion)
				InputMap.action_add_event(action, joypad_input)


#endregion

#region Keyboard/mouse input


## Get all of the keys/mouse buttons used for an action.
func get_keyboard_inputs_for_action(action: String) -> Array[InputEvent]:
	return InputMap.action_get_events(action).filter(func(event):
		return event is InputEventKey or event is InputEventMouseButton
	)


## Get the first key for an action
func get_keyboard_input_for_action(action: String) -> InputEvent:
	var inputs: Array[InputEvent] = get_keyboard_inputs_for_action(action)
	return null if inputs.is_empty() else inputs[0]


## Set the key used for an action
func set_keyboard_input_for_action(action: String, input: InputEvent, swap_if_taken: bool = true) -> Error:
	return _update_keyboard_input_for_action(action, input, swap_if_taken, null)


## Replace a specific key with another key
func replace_keyboard_input_for_action(action: String, current_input: InputEvent, input: InputEvent, swap_if_taken: bool = true) -> Error:
	return _update_keyboard_input_for_action(action, input, swap_if_taken, current_input)


## Replace a specific key, given its index
func replace_keyboard_input_at_index(action: String, index: int, input: InputEvent, swap_if_taken: bool = true) -> Error:
	var inputs: Array[InputEvent] = get_keyboard_inputs_for_action(action)
	var replacing_input = InputEventKey.new() if (inputs.is_empty() or inputs.size() <= index) else inputs[index]
	return _update_keyboard_input_for_action(action, input, swap_if_taken, replacing_input)


func _update_keyboard_input_for_action(action: String, input: InputEvent, swap_if_taken: bool, replacing_input: InputEvent = null) -> Error:
	if not (input is InputEventKey or input is InputEventMouseButton): return ERR_INVALID_DATA

	var is_valid_keyboard_event = func(event):
		return event is InputEventKey or event is InputEventMouseButton

	return _update_input_for_action(action, input, swap_if_taken, replacing_input, is_valid_keyboard_event, keyboard_input_changed)


#endregion

#region Joypad input


## Get all buttons used for an action
func get_joypad_inputs_for_action(action: String) -> Array[InputEvent]:
	return InputMap.action_get_events(action).filter(func(event):
		return event is InputEventJoypadButton or event is InputEventJoypadMotion
	)


## Get the first button for an action
func get_joypad_input_for_action(action: String) -> InputEvent:
	var buttons: Array[InputEvent] = get_joypad_inputs_for_action(action)
	return null if buttons.is_empty() else buttons[0]


## Set the button for an action
func set_joypad_input_for_action(action: String, input: InputEvent, swap_if_taken: bool = true) -> Error:
	return _update_joypad_input_for_action(action, input, swap_if_taken, null)


## Replace a specific button for an action
func replace_joypad_input_for_action(action: String, current_input: InputEvent, input: InputEventJoypadButton, swap_if_taken: bool = true) -> Error:
	return _update_joypad_input_for_action(action, input, swap_if_taken, current_input)


## Replace a button, given its index
func replace_joypad_input_at_index(action: String, index: int, input: InputEvent, swap_if_taken: bool = true) -> Error:
	var inputs: Array[InputEvent] = get_joypad_inputs_for_action(action)
	var replacing_input
	if inputs.is_empty() or inputs.size() <= index:
		replacing_input = InputEventJoypadButton.new()
		replacing_input.button_index = JOY_BUTTON_INVALID
	else:
		replacing_input = inputs[index]
	return _update_joypad_input_for_action(action, input, swap_if_taken, replacing_input)


## Set the action used for a button
func _update_joypad_input_for_action(action: String, input: InputEvent, swap_if_taken: bool = true, replacing_input: InputEvent = null) -> Error:
	# Even though event happened on one device, we need the mapping to work on all devices
	input.device = ALL_DEVICES

	var is_valid_joypad_event = func(event):
		return event is InputEventJoypadButton or event is InputEventJoypadMotion

	return _update_input_for_action(action, input, swap_if_taken, replacing_input, is_valid_joypad_event, joypad_input_changed)


func _update_input_for_action(action: String, input: InputEvent, swap_if_taken: bool, replacing_input: InputEvent, check_is_valid: Callable, did_change_signal: Signal) -> Error:
	# Find any action that is already mapped to this input
	var clashing_action = ""
	var clashing_event
	if swap_if_taken:
		for other_action in InputMap.get_actions():
			if other_action == action: continue

			for event in InputMap.action_get_events(other_action):
				if event.is_match(input):
					clashing_action = other_action
					clashing_event = event

	# Find the key based event for the target action
	var action_events: Array[InputEvent] = InputMap.action_get_events(action)
	var is_replacing: bool = false
	for i in range(0, action_events.size()):
		var event: InputEvent = action_events[i]
		if check_is_valid.call(event):
			if replacing_input != null and not event.is_match(replacing_input):
				continue

			# Remap the other event if there is a clashing one
			if clashing_action:
				_update_input_for_action(clashing_action, event, false, clashing_event, check_is_valid, did_change_signal)

			# Replace the event
			action_events[i] = input
			is_replacing = true
			break

	# If we were trying to replace something but didn't find it then just add it to the end
	if not is_replacing:
		action_events.append(input)

	# Apply the changes
	InputMap.action_erase_events(action)
	for event in action_events:
		if event != null:
			InputMap.action_add_event(action, event)

	did_change_signal.emit(action, input)

	return OK


#endregion

#region Rumbling


func rumble_small(target_device: int = 0) -> void:
	Input.start_joy_vibration(target_device, 0.4, 0, 0.1)


func rumble_medium(target_device: int = 0) -> void:
	Input.start_joy_vibration(target_device, 0, 0.7, 0.1)


func rumble_large(target_device: int = 0) -> void:
	Input.start_joy_vibration(target_device, 0, 1, 0.1)


func start_rumble_small(target_device: int = 0) -> void:
	Input.start_joy_vibration(target_device, 0.4, 0, 0)


func start_rumble_medium(target_device: int = 0) -> void:
	Input.start_joy_vibration(target_device, 0, 0.7, 0)


func start_rumble_large(target_device: int = 0) -> void:
	Input.start_joy_vibration(target_device, 0, 1, 0)


func stop_rumble(target_device: int = 0) -> void:
	Input.stop_joy_vibration(target_device)


#endregion
