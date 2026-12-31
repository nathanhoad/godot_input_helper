#nullable enable
using Godot.Collections;

// ReSharper disable once CheckNamespace
namespace NathanHoad;

public static class InputHelper
{
    public delegate void DeviceChangedEventHandler(string device, int deviceIndex);

    public delegate void KeyboardInputChangedEventHandler(string action, InputEvent input);

    public delegate void JoypadInputChangedEventHandler(string action, InputEvent input);

    public delegate void JoypadChangedEventHandler(int deviceIndex, bool isConnected);

    public delegate void TouchscreenDetectedEventHandler();

    public delegate void KeyboardDetectedEventHandler();

    public delegate void JoypadDetectedEventHandler();

    public static DeviceChangedEventHandler? DeviceChanged;
    public static KeyboardInputChangedEventHandler? KeyboardInputChanged;
    public static JoypadInputChangedEventHandler? JoypadInputChanged;
    public static JoypadChangedEventHandler? JoypadChanged;
    public static TouchscreenDetectedEventHandler? TouchscreenDetected;
    public static KeyboardDetectedEventHandler? KeyboardDetected;
    public static JoypadDetectedEventHandler? JoypadDetected;


    // ReSharper disable InconsistentNaming
    public const string DEVICE_KEYBOARD = "keyboard";
    public const string DEVICE_TOUCH = "touch";
    public const string DEVICE_XBOX_CONTROLLER = "xbox";
    public const string DEVICE_SWITCH_CONTROLLER = "switch";
    public const string DEVICE_PLAYSTATION_CONTROLLER = "playstation";
    public const string DEVICE_STEAMDECK_CONTROLLER = "steamdeck";
    public const string DEVICE_GENERIC = "generic";

    public const string SUB_DEVICE_XBOX_ONE_CONTROLLER = "xbox_one";
    public const string SUB_DEVICE_XBOX_SERIES_CONTROLLER = "xbox_series";
    public const string SUB_DEVICE_PLAYSTATION3_CONTROLLER = "playstation3";
    public const string SUB_DEVICE_PLAYSTATION4_CONTROLLER = "playstation4";
    public const string SUB_DEVICE_PLAYSTATION5_CONTROLLER = "playstation5";
    public const string SUB_DEVICE_SWITCH_JOYCON_LEFT_CONTROLLER = "switch_left_joycon";
    public const string SUB_DEVICE_SWITCH_JOYCON_RIGHT_CONTROLLER = "switch_right_joycon";
    // ReSharper enable InconsistentNaming

    public static Node Instance
    {
        get
        {
            if (field != null) return field;

            field = (Node)Engine.GetSingleton("InputHelper");
            field.Connect("device_changed",
                Callable.From((string device, int deviceIndex) => DeviceChanged?.Invoke(device, deviceIndex)));
            field.Connect("keyboard_input_changed",
                Callable.From((string action, InputEvent input) => KeyboardInputChanged?.Invoke(action, input)));
            field.Connect("joypad_input_changed",
                Callable.From((string action, InputEvent input) => JoypadInputChanged?.Invoke(action, input)));
            field.Connect("joypad_changed",
                Callable.From((int deviceIndex, bool isConnected) => JoypadChanged?.Invoke(deviceIndex, isConnected)));
            field.Connect("touchscreen_detected", Callable.From(() => TouchscreenDetected?.Invoke()));
            field.Connect("keyboard_detected", Callable.From(() => KeyboardDetected?.Invoke()));
            field.Connect("joypad_detected", Callable.From(() => JoypadDetected?.Invoke()));

            return field;
        }
    }


    public static string Device => Instance.Get("device").AsString();

    public static int DeviceIndex => Instance.Get("device_index").AsInt32();

    public static string LastKnownJoypadDevice => Instance.Get("last_known_joypad_device").AsString();

    public static int LastKnownJoypadIndex => Instance.Get("last_known_joypad_index").AsInt32();

    public static bool HasDetectedTouchscreen => Instance.Get("has_detected_touchscreen").AsBool();

    public static bool HasDetectedKeyboard => Instance.Get("has_detected_keyboard").AsBool();

    public static bool HasDetectedJoypad => Instance.Get("has_detected_joypad").AsBool();

    public static float Deadzone
    {
        get => Instance.Get("deadzone").AsSingle();
        set => Instance.Set("deadzone", value);
    }

    public static int MouseMotionThreshold
    {
        get => Instance.Get("mouse_motion_threshold").AsInt32();
        set => Instance.Set("mouse_motion_threshold", value);
    }

    public static string JoypadDeviceOverride
    {
        get => Instance.Get("joypad_device_override").AsString();
        set => Instance.Set("joypad_device_override", value);
    }

    public static Callable JoypadDeviceResolver
    {
        get => Instance.Get("joypad_device_resolver").AsCallable();
        set => Instance.Set("joypad_device_resolver", value);
    }

    public static string SteamVirtualGamepadInfoPath
    {
        get => Instance.Get("steam_virtual_gamepad_info_path").AsString();
        set => Instance.Set("steam_virtual_gamepad_info_path", value);
    }

    public static string GetJoypadDeviceName(int deviceIndex, bool forceGranularIdentifier = false)
    {
        return Instance.Call("get_joypad_device_name", deviceIndex, forceGranularIdentifier).AsString();
    }

    public static bool IsSteamInputJoypad(int deviceIndex)
    {
        return Instance.Call("is_steam_input_joypad", deviceIndex).AsBool();
    }

    public static bool IsSteamDeck()
    {
        return Instance.Call("is_steam_deck").AsBool();
    }

    public static string GetSimplifiedDeviceName(string rawName, bool forceGranularIdentifier = false)
    {
        return Instance.Call("get_simplified_device_name", rawName, forceGranularIdentifier).AsString();
    }

    public static string GetDeviceFromEvent(InputEvent @event)
    {
        return Instance.Call("get_device_from_event", @event).AsString();
    }

    public static int GetDeviceIndexFromEvent(InputEvent @event)
    {
        return Instance.Call("get_device_index_from_event", @event).AsInt32();
    }

    public static bool HasJoypad()
    {
        return Instance.Call("has_joypad").AsBool();
    }

    public static bool HasTouchscreen()
    {
        return Instance.Call("has_touchscreen").AsBool();
    }

    public static string GuessDeviceName()
    {
        return Instance.Call("guess_device_name").AsString();
    }

    public static void ResetAllActions()
    {
        Instance.Call("reset_all_actions");
    }

    public static void SetKeyboardOrJoypadInputForAction(string action, InputEvent input, bool swapIfTaken = true)
    {
        Instance.Call("set_keyboard_or_joypad_input_for_action", action, input, swapIfTaken);
    }

    public static InputEvent GetKeyboardOrJoypadInputForAction(string action)
    {
        return Instance.Call("get_keyboard_or_joypad_input_for_action", action).As<InputEvent>();
    }

    public static Array<InputEvent> GetKeyboardOrJoypadInputsForAction(string action)
    {
        return Instance.Call("get_keyboard_or_joypad_inputs_for_action", action)
            .AsGodotArray<InputEvent>();
    }

    public static string GetLabelForInput(InputEvent input)
    {
        return Instance.Call("get_label_for_input", input).AsString();
    }

    public static string SerializeInputsForAction(string action)
    {
        return Instance.Call("serialize_inputs_for_action", action).AsString();
    }

    public static string SerializeInputsForActions(Array<string>? actions = null)
    {
        actions ??= [];

        return Instance.Call("serialize_inputs_for_actions", actions).AsString();
    }

    public static void DeserializeInputsForAction(string action, string serializedInputs)
    {
        Instance.Call("deserialize_inputs_for_action", action, serializedInputs);
    }

    public static void DeserializeInputsForActions(string serializedInputs)
    {
        Instance.Call("deserialize_inputs_for_actions", serializedInputs);
    }

    #region Keyboard/Mouse

    public static Array<InputEvent> GetKeyboardInputsForAction(string action)
    {
        return Instance.Call("get_keyboard_inputs_for_action", action).AsGodotArray<InputEvent>();
    }

    public static InputEvent GetKeyboardInputForAction(string action)
    {
        return Instance.Call("get_keyboard_input_for_action", action).As<InputEvent>();
    }

    public static void SetKeyboardInputForAction(string action, InputEvent input, bool swapIfTaken = true)
    {
        Instance.Call("set_keyboard_input_for_action", action, input, swapIfTaken);
    }

    public static void ReplaceKeyboardInputForAction(string action, InputEvent currentInput, InputEvent input,
        bool swapIfTaken = true)
    {
        Instance.Call("replace_keyboard_input_for_action", action, currentInput, input, swapIfTaken);
    }

    public static void ReplaceKeyboardInputAtIndex(string action, int index, InputEvent input,
        bool swapIfTaken = true)
    {
        Instance.Call("replace_keyboard_input_at_index", action, index, input, swapIfTaken);
    }

    #endregion

    #region Joypad

    public static Array<InputEvent> GetJoypadInputsForAction(string action)
    {
        return Instance.Call("get_joypad_inputs_for_action", action).AsGodotArray<InputEvent>();
    }

    public static InputEvent GetJoypadInputForAction(string action)
    {
        return Instance.Call("get_joypad_input_for_action", action).As<InputEvent>();
    }

    public static void SetJoypadInputForAction(string action, InputEvent input, bool swapIfTaken = true)
    {
        Instance.Call("set_joypad_input_for_action", action, input, swapIfTaken);
    }

    public static void ReplaceJoypadInputForAction(string action, InputEvent currentInput, InputEvent input,
        bool swapIfTaken = true)
    {
        Instance.Call("replace_joypad_input_for_action", action, currentInput, input, swapIfTaken);
    }

    public static void ReplaceJoypadInputAtIndex(string action, int index, InputEvent input,
        bool swapIfTaken = true)
    {
        Instance.Call("replace_joypad_input_at_index", action, index, input, swapIfTaken);
    }

    public static void RumbleSmall(int targetDevice = 0)
    {
        Instance.Call("rumble_small", targetDevice);
    }

    public static void RumbleMedium(int targetDevice = 0)
    {
        Instance.Call("rumble_medium", targetDevice);
    }

    public static void RumbleLarge(int targetDevice = 0)
    {
        Instance.Call("rumble_large", targetDevice);
    }

    public static void StartRumbleSmall(int targetDevice = 0)
    {
        Instance.Call("start_rumble_small", targetDevice);
    }

    public static void StartRumbleMedium(int targetDevice = 0)
    {
        Instance.Call("start_rumble_medium", targetDevice);
    }

    public static void StartRumbleLarge(int targetDevice = 0)
    {
        Instance.Call("start_rumble_large", targetDevice);
    }

    public static void StopRumble(int targetDevice = 0)
    {
        Instance.Call("stop_rumble", targetDevice);
    }

    #endregion
}