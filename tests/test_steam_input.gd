extends AbstractTest


const INFO_PATH = "user://test_steam_virtual_gamepad_info.txt"
const INFO = """
name=Ignored because it is not in a slot

[slot 0]
name=PS5 Controller
VID=0x054c
PID=0x0ce6
type=ps5
handle=123456789

[slot 1]
name=Nintendo Switch Pro Controller
VID=0x057e
PID=0x2009
type=switchpro
handle=0xFFFFFFFFFFFFFFFE

[slot 2]
name=Steam Deck Controller
type=xbox360
handle=555

[slot 3]
name=Wireless Controller
type=somethingnew
handle=777

[slot 0]
name=Duplicate slot
type=xbox360
handle=999
"""


func _write_info(text: String) -> void:
	var file: FileAccess = FileAccess.open(INFO_PATH, FileAccess.WRITE)
	file.store_string(text)
	file.close()
	# Setting the path makes Input Helper read the file again.
	InputHelper.steam_virtual_gamepad_info_path = INFO_PATH
	InputHelper._steam_virtual_gamepads_modified_at = -1


func _before_each() -> void:
	_write_info(INFO)


func _after_each() -> void:
	InputHelper.steam_virtual_gamepad_info_path = ""
	InputHelper.joypad_device_override = ""
	InputHelper.joypad_device_resolver = Callable()
	DirAccess.remove_absolute(INFO_PATH)


func test_can_parse_virtual_gamepad_info() -> void:
	var gamepads: Dictionary = InputHelper._parse_steam_virtual_gamepad_info(INFO)

	assert(gamepads.size() == 4, "Should have 4 slots.")
	assert(gamepads[0].name == "PS5 Controller", "Should keep the first mention of a slot.")
	assert(gamepads[0].type == "ps5", "Should have a type.")
	assert(gamepads[0].vendor_id == 0x054c, "Should parse hexadecimal.")
	assert(gamepads[0].handle == 123456789, "Should parse decimal.")
	assert(gamepads[1].handle == -2, "Should wrap big handles.")


func test_can_resolve_real_controller() -> void:
	var name: String = InputHelper._get_steam_device_name({ steam_input_index = "123456789" })
	assert(name == InputHelper.DEVICE_PLAYSTATION_CONTROLLER, "Should be playstation.")

	name = InputHelper._get_steam_device_name({ steam_input_index = "123456789" }, true)
	assert(name == InputHelper.SUB_DEVICE_PLAYSTATION5_CONTROLLER, "Should be playstation5.")

	# Godot reports handles as signed numbers.
	name = InputHelper._get_steam_device_name({ steam_input_index = "-2" })
	assert(name == InputHelper.DEVICE_SWITCH_CONTROLLER, "Should be switch.")

	name = InputHelper._get_steam_device_name({ steam_input_index = "555" })
	assert(name == InputHelper.DEVICE_STEAMDECK_CONTROLLER, "Should be steamdeck.")

	# Older versions of Godot give the slot instead of the handle.
	name = InputHelper._get_steam_device_name({ steam_input_index = 1 })
	assert(name == InputHelper.DEVICE_SWITCH_CONTROLLER, "Should find by slot.")


func test_falls_back_when_unknown() -> void:
	assert(InputHelper._get_steam_device_name({}) == "", "Should ignore joypads that aren't from Steam.")
	assert(InputHelper._get_steam_device_name({ steam_input_index = "424242" }) == "", "Should ignore unknown handles.")
	assert(InputHelper._get_steam_device_name({ steam_input_index = "777" }) == "", "Should ignore unknown types.")

	InputHelper.steam_virtual_gamepad_info_path = ""
	assert(InputHelper._get_steam_device_name({ steam_input_index = "123456789" }) == "", "Should ignore everything without the file.")

	InputHelper.steam_virtual_gamepad_info_path = "user://does_not_exist.txt"
	assert(InputHelper._get_steam_device_name({ steam_input_index = "123456789" }) == "", "Should cope with a missing file.")


func test_reloads_when_file_changes() -> void:
	var name: String = InputHelper._get_steam_device_name({ steam_input_index = "123456789" })
	assert(name == InputHelper.DEVICE_PLAYSTATION_CONTROLLER, "Should be playstation.")

	_write_info("[slot 0]\ntype=xboxone\nhandle=123456789")
	name = InputHelper._get_steam_device_name({ steam_input_index = "123456789" }, true)
	assert(name == InputHelper.SUB_DEVICE_XBOX_ONE_CONTROLLER, "Should be xbox_one.")


func test_can_override_joypad_device() -> void:
	InputHelper.joypad_device_resolver = func(index: int) -> String:
		return InputHelper.DEVICE_SWITCH_CONTROLLER if index == 3 else ""
	assert(InputHelper.get_joypad_device_name(3) == InputHelper.DEVICE_SWITCH_CONTROLLER, "Should use the resolver.")
	assert(InputHelper.get_joypad_device_name(99) == InputHelper.DEVICE_GENERIC, "Should detect when the resolver has no answer.")

	InputHelper.joypad_device_override = InputHelper.DEVICE_PLAYSTATION_CONTROLLER
	assert(InputHelper.get_joypad_device_name(3) == InputHelper.DEVICE_PLAYSTATION_CONTROLLER, "Should prefer the override.")

	var button: InputEventJoypadButton = InputEventJoypadButton.new()
	button.device = 99
	assert(InputHelper.get_device_from_event(button) == InputHelper.DEVICE_PLAYSTATION_CONTROLLER, "Should override events.")

	InputHelper.joypad_device_override = ""
	assert(InputHelper.get_joypad_device_name(99) == InputHelper.DEVICE_GENERIC, "Should detect again.")
