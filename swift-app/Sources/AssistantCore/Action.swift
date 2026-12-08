import Foundation

/// A flat action, `{"intent": ..., <slot>: <value>, ...}`, with slot order kept for display.
/// This is the common currency of both backends: the MLX backend parses it out of raw model text,
/// the Apple backend converts its `@Generable` value into it. Scoring is done in Python
/// (src/metrics.py) on the serialized JSON, never here.
public struct FlatAction: Equatable, Sendable {
    public enum Value: Equatable, Sendable {
        case string(String)
        case int(Int)
        case other(String)  // anything else, kept as JSON text

        public var display: String {
            switch self {
            case .string(let s): s
            case .int(let i): String(i)
            case .other(let j): j
            }
        }
    }

    public var intent: String
    public var slots: [(name: String, value: Value)]

    public init(intent: String, slots: [(name: String, value: Value)] = []) {
        self.intent = intent
        self.slots = slots
    }

    public static func == (a: FlatAction, b: FlatAction) -> Bool {
        a.intent == b.intent && a.slots.map(\.name) == b.slots.map(\.name) && a.slots.map(\.value) == b.slots.map(\.value)
    }

    public subscript(_ name: String) -> String? {
        slots.first { $0.name == name }?.value.display
    }

    /// Compact JSON, intent first, same shape as the training targets (`label_to_json`).
    public var json: String {
        var parts = ["\"intent\": \(Self.quote(intent))"]
        for (name, value) in slots {
            let v: String
            switch value {
            case .string(let s): v = Self.quote(s)
            case .int(let i): v = String(i)
            case .other(let j): v = j
            }
            parts.append("\(Self.quote(name)): \(v)")
        }
        return "{" + parts.joined(separator: ", ") + "}"
    }

    static func quote(_ s: String) -> String {
        let data = try! JSONSerialization.data(withJSONObject: [s], options: [.withoutEscapingSlashes])
        let arr = String(decoding: data, as: UTF8.self)  // ["..."]
        return String(arr.dropFirst().dropLast())
    }

    // MARK: Parsing (mirrors src/metrics.py parse_output: strip <think>, code fences, first {...} with "intent")

    public static func parse(_ raw: String) -> FlatAction? {
        var text = raw.replacingOccurrences(of: #"(?s)<think>.*?</think>"#, with: "", options: .regularExpression)
        text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        var idx = text.startIndex
        while let open = text[idx...].firstIndex(of: "{") {
            if let close = matchingBrace(in: text, from: open),
               let obj = decodeObject(String(text[open...close])) {
                return obj
            }
            idx = text.index(after: open)
        }
        return nil
    }

    private static func matchingBrace(in s: String, from start: String.Index) -> String.Index? {
        var depth = 0, inString = false, escaped = false
        var i = start
        while i < s.endIndex {
            let c = s[i]
            if inString {
                if escaped { escaped = false } else if c == "\\" { escaped = true } else if c == "\"" { inString = false }
            } else if c == "\"" { inString = true }
            else if c == "{" { depth += 1 }
            else if c == "}" { depth -= 1; if depth == 0 { return i } }
            i = s.index(after: i)
        }
        return nil
    }

    private static func decodeObject(_ json: String) -> FlatAction? {
        guard let data = json.data(using: .utf8),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let intent = obj["intent"] as? String
        else { return nil }
        // JSONSerialization loses key order; recover it from the text.
        let order = keyOrder(json)
        var slots: [(String, Value)] = []
        for key in order where key != "intent" {
            guard let v = obj[key], !(v is NSNull) else { continue }
            if let s = v as? String { slots.append((key, .string(s))) }
            else if let n = v as? NSNumber, CFGetTypeID(n) != CFBooleanGetTypeID(), n.doubleValue == n.doubleValue.rounded() {
                slots.append((key, .int(n.intValue)))
            } else if let d = try? JSONSerialization.data(withJSONObject: v, options: [.fragmentsAllowed]) {
                slots.append((key, .other(String(decoding: d, as: UTF8.self))))
            }
        }
        return FlatAction(intent: intent, slots: slots.map { (name: $0.0, value: $0.1) })
    }

    private static func keyOrder(_ json: String) -> [String] {
        // top-level keys only: a "key": at depth 1
        var keys: [String] = []
        var depth = 0, i = json.startIndex
        while i < json.endIndex {
            let c = json[i]
            if c == "{" || c == "[" { depth += 1 }
            else if c == "}" || c == "]" { depth -= 1 }
            else if c == "\"" {
                var j = json.index(after: i), buf = "", escaped = false
                while j < json.endIndex {
                    let d = json[j]
                    if escaped { buf.append(d); escaped = false }
                    else if d == "\\" { escaped = true }
                    else if d == "\"" { break }
                    else { buf.append(d) }
                    j = json.index(after: j)
                }
                var k = json.index(after: j)
                while k < json.endIndex, json[k].isWhitespace { k = json.index(after: k) }
                if depth == 1, k < json.endIndex, json[k] == ":" { keys.append(buf) }
                i = j
            }
            i = json.index(after: i)
        }
        return keys
    }
}

// MARK: - Action card text

extension FlatAction {
    public var emoji: String {
        switch intent {
        case "set_alarm": "⏰"
        case "set_timer": "⏱️"
        case "set_reminder": "📝"
        case "send_message": "💬"
        case "make_call": "📞"
        case "get_weather": "🌤️"
        case "play_music": "🎵"
        case "navigate": "🧭"
        default: "❓"
        }
    }

    public var title: String {
        switch intent {
        case "set_alarm": "Alarm"
        case "set_timer": "Timer"
        case "set_reminder": "Reminder"
        case "send_message": "Message"
        case "make_call": "Call"
        case "get_weather": "Weather"
        case "play_music": "Music"
        case "navigate": "Directions"
        default: intent
        }
    }

    /// e.g. "⏰ Alarm · 06:00 · tomorrow"
    public var cardLine: String {
        var bits = ["\(emoji) \(title)"]
        let order: [String] = switch intent {
        case "set_alarm": ["time", "date", "label"]
        case "set_timer": ["duration_seconds", "label"]
        case "set_reminder": ["task", "time", "date"]
        case "send_message": ["recipient", "app"]
        case "make_call": ["contact", "call_type"]
        case "get_weather": ["location", "date"]
        case "play_music": ["query"]
        case "navigate": ["destination", "mode"]
        default: slots.map(\.name)
        }
        for name in order {
            guard let v = self[name] else { continue }
            bits.append(name == "duration_seconds" ? Self.formatDuration(v) : v.replacingOccurrences(of: "_", with: " "))
        }
        return bits.joined(separator: " · ")
    }

    /// Second line for actions with a longer free-text payload.
    public var cardDetail: String? {
        intent == "send_message" ? self["message"].map { "“\($0)”" } : nil
    }

    static func formatDuration(_ s: String) -> String {
        guard let n = Int(s) else { return s }
        let h = n / 3600, m = (n % 3600) / 60, sec = n % 60
        return [h > 0 ? "\(h) h" : nil, m > 0 ? "\(m) min" : nil, sec > 0 ? "\(sec) s" : nil]
            .compactMap { $0 }.joined(separator: " ")
    }
}
