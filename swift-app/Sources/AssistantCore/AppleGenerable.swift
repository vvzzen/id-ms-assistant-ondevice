import Foundation
import FoundationModels

// @Generable mirror of src/schema.py: the same 8 actions, the same slots, the same enum values.
// Optional Swift properties = optional slots; the model may leave them out.
// AssistantCoreTests.testGenerableMirrorsPythonSchema checks this against Resources/schema.json.

@Generable(description: "One assistant action chosen from the user's command.")
public enum AppleAction {
    case setAlarm(SetAlarm)
    case setTimer(SetTimer)
    case setReminder(SetReminder)
    case sendMessage(SendMessage)
    case makeCall(MakeCall)
    case getWeather(GetWeather)
    case playMusic(PlayMusic)
    case navigate(Navigate)
}

// Times use a description guide only: the macOS 27 on-device model rejects regex guides with
// LanguageModelError.unsupportedGenerationGuide (checked on the first full run: 97/100 requests failed).
let dateValues = ["today", "tomorrow", "day_after_tomorrow",
                  "monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday"]

@Generable(description: "set_alarm: Set an alarm that rings at a clock time.")
public struct SetAlarm {
    @Guide(description: "24-hour clock time HH:MM")
    public var time: String
    @Guide(description: "relative date, only if mentioned", .anyOf(dateValues))
    public var date: String?
    @Guide(description: "purpose of the alarm, only if stated")
    public var label: String?
}

@Generable(description: "set_timer: Start a countdown timer for a duration.")
public struct SetTimer {
    @Guide(description: "total duration in seconds", .minimum(1))
    public var duration_seconds: Int
    @Guide(description: "purpose of the timer, only if stated")
    public var label: String?
}

@Generable(description: "set_reminder: Remind the user about a task, optionally at a time/date.")
public struct SetReminder {
    @Guide(description: "what to be reminded of")
    public var task: String
    @Guide(description: "24-hour clock time HH:MM, only if mentioned")
    public var time: String?
    @Guide(description: "relative date, only if mentioned", .anyOf(dateValues))
    public var date: String?
}

@Generable(description: "send_message: Send a text message to a contact.")
public struct SendMessage {
    @Guide(description: "the contact's name only")
    public var recipient: String
    @Guide(description: "the content to send, as the user said it")
    public var message: String
    @Guide(description: "only if an app is named", .anyOf(["whatsapp", "telegram", "sms", "line"]))
    public var app: String?
}

@Generable(description: "make_call: Phone or video call a contact.")
public struct MakeCall {
    @Guide(description: "the contact's name only")
    public var contact: String
    @Guide(description: "only if a video or voice call is explicitly asked for", .anyOf(["voice", "video"]))
    public var call_type: String?
}

@Generable(description: "get_weather: Get the weather forecast.")
public struct GetWeather {
    @Guide(description: "place, only if mentioned")
    public var location: String?
    @Guide(description: "relative date, only if mentioned", .anyOf(dateValues))
    public var date: String?
}

@Generable(description: "play_music: Play a song, artist, album, genre or playlist.")
public struct PlayMusic {
    @Guide(description: "title/artist/genre, without a leading lagu/musik/muzik/song")
    public var query: String
}

@Generable(description: "navigate: Start turn-by-turn directions to a destination.")
public struct Navigate {
    @Guide(description: "the destination name only")
    public var destination: String
    @Guide(description: "only if a travel mode is mentioned", .anyOf(["driving", "motorcycle", "walking", "transit"]))
    public var mode: String?
}

extension AppleAction {
    /// Convert to the flat JSON shape the Python scorer expects. Nil/empty optionals are omitted,
    /// exactly like the gold labels ("Omit slots the user did not mention").
    public var flat: FlatAction {
        func s(_ name: String, _ v: String?) -> (name: String, value: FlatAction.Value)? {
            guard let v, !v.isEmpty else { return nil }
            return (name, .string(v))
        }
        switch self {
        case .setAlarm(let a):
            return FlatAction(intent: "set_alarm", slots: [s("time", a.time), s("date", a.date), s("label", a.label)].compactMap { $0 })
        case .setTimer(let a):
            return FlatAction(intent: "set_timer", slots: [("duration_seconds", .int(a.duration_seconds))] + [s("label", a.label)].compactMap { $0 })
        case .setReminder(let a):
            return FlatAction(intent: "set_reminder", slots: [s("task", a.task), s("time", a.time), s("date", a.date)].compactMap { $0 })
        case .sendMessage(let a):
            return FlatAction(intent: "send_message", slots: [s("recipient", a.recipient), s("message", a.message), s("app", a.app)].compactMap { $0 })
        case .makeCall(let a):
            return FlatAction(intent: "make_call", slots: [s("contact", a.contact), s("call_type", a.call_type)].compactMap { $0 })
        case .getWeather(let a):
            return FlatAction(intent: "get_weather", slots: [s("location", a.location), s("date", a.date)].compactMap { $0 })
        case .playMusic(let a):
            return FlatAction(intent: "play_music", slots: [s("query", a.query)].compactMap { $0 })
        case .navigate(let a):
            return FlatAction(intent: "navigate", slots: [s("destination", a.destination), s("mode", a.mode)].compactMap { $0 })
        }
    }
}

/// Slot names per intent as declared above, for the schema-mirror test.
public let appleActionSlots: [String: [String]] = [
    "set_alarm": ["time", "date", "label"],
    "set_timer": ["duration_seconds", "label"],
    "set_reminder": ["task", "time", "date"],
    "send_message": ["recipient", "message", "app"],
    "make_call": ["contact", "call_type"],
    "get_weather": ["location", "date"],
    "play_music": ["query"],
    "navigate": ["destination", "mode"],
]
