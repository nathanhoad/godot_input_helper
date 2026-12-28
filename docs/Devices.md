# Detecting Devices

Connect your input indicators to the `device_changed` signal to be notified when the player uses a new input device. For example:

```gdscript
func _ready() -> void:
    InputHelper.device_changed.connect(_on_input_device_changed)


func _on_input_device_changed(device: String, device_index: int) -> void:
    print("XBox? ", device == InputHelper.DEVICE_XBOX_CONTROLLER)
    print("Device index? ", device_index) # Probably 0
```

You can also try to guess the controller before any input is registered (thanks [@\_was](https://github.com/was-games)):

```gdscript
InputHelper.guess_device_name() # Maybe "xbox" if you have an XBox controller plugged in
```

The last known controller is available under `InputHelper.last_known_joypad_device` even if the current `device` changes to "keyboard".

## Touchscreens

When the player touches the screen, `device` changes to `InputHelper.DEVICE_TOUCH` (`"touch"`) with a `device_index` of `-1`. Mouse events that Godot emulates from touches ("Emulate Mouse From Touch") are ignored so they don't flip the device back to `"keyboard"`, and touches emulated from the mouse ("Emulate Touch From Mouse") don't count as touches.

On mobile, `guess_device_name()` returns `"touch"` when there is no joypad connected.

Note that `get_keyboard_or_joypad_input_for_action` only knows about keyboards and joypads, so it gives the joypad input while the device is `"touch"`.

## Detecting which devices the player has

Godot can list connected joypads (`InputHelper.has_joypad()`) but it can't tell you if there is a keyboard, and only mobile and web reliably report a touchscreen (`InputHelper.has_touchscreen()`). To fill the gaps, Input Helper remembers what the player has actually used in this session with some properties and signals:

- `InputHelper.has_detected_touchscreen` is `true` if the player touched the screen (or the platform reported a touchscreen at startup). `InputHelper.touchscreen_detected` is emitted when the player touches the screen.
- `InputHelper.has_detected_keyboard` is `true` if the player pressed a key on the physical keyboard. `InputHelper.keyboard_detected` is emitted when the player presses a key on the physical keyboard.
- `InputHelper.has_detected_joypad` is `true` if the player pressed a button or moves a stick on a joypad. `InputHelper.joypad_detected` is emitted when the player presses a button or moves a stick on a joypad.

Each signal is emitted at most once, so check the property first if you connect late:

```gdscript
func _ready() -> void:
    if InputHelper.has_detected_touchscreen:
        show_touch_controls()
    else:
        InputHelper.touchscreen_detected.connect(show_touch_controls)
```

System buttons (like the Android back button) and on-screen keyboards don't count as a keyboard, and using only the mouse doesn't either.

## Granular devicer identifiers

To get more granular names for devices you can enable the "Use granular device identifiers" setting in Project Settings under Input Helper > Devices.

## Steam Input

When Steam Input is enabled for a game, Steam hides the player's real controller and gives the game a virtual Xbox controller instead. Left alone, that would make every controller look like `"xbox"`.

Input Helper looks past the virtual controller by reading the gamepad info that Steam provides to games it launches, so a DualSense running through Steam Input is still reported as `"playstation"` (or `"playstation5"` with granular identifiers). This needs no setup and doesn't depend on the Steamworks SDK. If Steam doesn't say what the real controller is then the device falls back to `"xbox"` (or `"steamdeck"` on a Steam Deck).

A few helpers are available:

- `InputHelper.get_joypad_device_name(device_index)` gets the device name for a connected joypad, looking past Steam Input.
- `InputHelper.is_steam_input_joypad(device_index)` is `true` if the joypad is one of Steam Input's virtual gamepads.
- `InputHelper.is_steam_deck()` is `true` if Steam launched the game on a Steam Deck.

> [!IMPORTANT]
> Players can rebind buttons in Steam's own controller configurator. Input Helper can't see those bindings so labels describe the button that Steam sends to the game, which might not be the one that the player physically pressed.
> 
> Anything that needs the Steam Input API itself (action sets, Steam's own glyphs, the Steam Deck's back buttons as their own inputs) needs the Steamworks SDK. If you are using something like [GodotSteam](https://codeberg.org/godotsteam/godotsteam) you can pass what it knows to Input Helper with `joypad_device_resolver` (see below).

## Overriding the detected device

To let players choose which button prompts they see (or to work around a controller that gets detected incorrectly), set `joypad_device_override` and every joypad will be treated as that device:

```gdscript
InputHelper.joypad_device_override = InputHelper.DEVICE_PLAYSTATION_CONTROLLER

# Go back to detecting the device
InputHelper.joypad_device_override = ""
```

If you have your own way of identifying controllers, set `joypad_device_resolver` to a `Callable` that is given a joypad's device index and returns the device name, or `""` to let Input Helper detect it:

```gdscript
InputHelper.joypad_device_resolver = func(device_index: int) -> String:
    if my_own_check_for_switch_controller(device_index):
        return InputHelper.DEVICE_SWITCH_CONTROLLER
    return ""
```

### Using GodotSteam

You don't need [GodotSteam](https://codeberg.org/godotsteam/godotsteam) for Input Helper to work with Steam Input, but if your game already uses it then you can ask Steam directly what the player is holding and hand the answer to Input Helper with `joypad_device_resolver`. This is handy as a backup for the cases where Steam doesn't provide its gamepad info to the game.

Godot gives each Steam Input joypad a `steam_input_index` (in `Input.get_joy_info`), which is the handle that Steam knows the controller by. Pass that to GodotSteam's `getInputTypeForHandle` to find out what kind of controller it is:

```gdscript
const STEAM_INPUT_TYPES: Dictionary = {
    Steam.INPUT_TYPE_XBOX360_CONTROLLER: InputHelper.DEVICE_XBOX_CONTROLLER,
    Steam.INPUT_TYPE_XBOXONE_CONTROLLER: InputHelper.DEVICE_XBOX_CONTROLLER,
    Steam.INPUT_TYPE_PS3_CONTROLLER: InputHelper.DEVICE_PLAYSTATION_CONTROLLER,
    Steam.INPUT_TYPE_PS4_CONTROLLER: InputHelper.DEVICE_PLAYSTATION_CONTROLLER,
    Steam.INPUT_TYPE_PS5_CONTROLLER: InputHelper.DEVICE_PLAYSTATION_CONTROLLER,
    Steam.INPUT_TYPE_SWITCH_PRO_CONTROLLER: InputHelper.DEVICE_SWITCH_CONTROLLER,
    Steam.INPUT_TYPE_SWITCH_JOYCON_PAIR: InputHelper.DEVICE_SWITCH_CONTROLLER,
    Steam.INPUT_TYPE_SWITCH_JOYCON_SINGLE: InputHelper.DEVICE_SWITCH_CONTROLLER,
    Steam.INPUT_TYPE_STEAM_DECK_CONTROLLER: InputHelper.DEVICE_STEAMDECK_CONTROLLER,
}


func _ready() -> void:
    # Steam has to be initialized before this (eg. with Steam.steamInitEx())
    Steam.inputInit()

    InputHelper.joypad_device_resolver = func(device_index: int) -> String:
        var joy_info: Dictionary = Input.get_joy_info(device_index)
        # Joypads that aren't going through Steam Input are left for Input Helper to detect.
        if not joy_info.has("steam_input_index"): return ""

        var handle: int = str(joy_info.steam_input_index).to_int()
        return STEAM_INPUT_TYPES.get(Steam.getInputTypeForHandle(handle), "")
```

Returning `""` for anything that Steam doesn't recognise lets Input Helper fall back to its own detection.

If you want more specific button labels (eg. "Share" on a DualShock 4 instead of the DualSense's "Create") then return the granular names from the resolver instead, like `InputHelper.SUB_DEVICE_PLAYSTATION4_CONTROLLER` for `Steam.INPUT_TYPE_PS4_CONTROLLER`.

> [!NOTE]
> Older versions of Godot give the gamepad's slot as `steam_input_index` instead of its handle. If that's what you see then convert it with `Steam.getControllerForGamepadIndex(index)` first.

## Remapping

To remap input, have a look at [Input Mapping](./Mapping.md).

## Device Tester

If you clone the full repository down from GitHub you will have access to the examples folder. In there you can have a look at the device tester examples to test inputs.

## Switch Joy-Cons on Windows

While Nintendo Switch Joy-Cons do connect to Windows via Bluetooth and do show up as joypads they don't seem to actually send any input events. They did work in the past so I'm not sure if it's a Windows bug or intentional.
