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

## Remapping

To remap input, have a look at [Input Mapping](./Mapping.md).

## Device Tester

If you clone the full repository down from GitHub you will have access to the examples folder. In there you can have a look at the device tester examples to test inputs.

## Switch Joy-Cons on Windows

While Nintendo Switch Joy-Cons do connect to Windows via Bluetooth and do show up as joypads they don't seem to actually send any input events. They did work in the past so I'm not sure if it's a Windows bug or intentional.
