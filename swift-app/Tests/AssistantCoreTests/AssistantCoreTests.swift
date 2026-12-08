import Foundation
import Testing
@testable import AssistantCore

@Test func parsesFlatJSONKeepingSlotOrder() throws {
    let a = try #require(FlatAction.parse(#"<think>x</think> ```json {"intent": "set_alarm", "time": "06:00", "date": "tomorrow"} ```"#))
    #expect(a.intent == "set_alarm")
    #expect(a.slots.map(\.name) == ["time", "date"])
    #expect(a.cardLine == "⏰ Alarm · 06:00 · tomorrow")
}

@Test func serializesLikeLabelToJson() {
    let a = FlatAction(intent: "set_timer", slots: [("duration_seconds", .int(600)), ("label", .string("masak mie"))])
    #expect(a.json == #"{"intent": "set_timer", "duration_seconds": 600, "label": "masak mie"}"#)
    #expect(a.cardLine == "⏱️ Timer · 10 min · masak mie")
}

@Test func skipsUnparseableBraces() {
    #expect(FlatAction.parse("{oops} {\"intent\": \"play_music\", \"query\": \"Tulus\"}")?["query"] == "Tulus")
    #expect(FlatAction.parse("no json here") == nil)
}

@Test func systemPromptIsBundled() {
    #expect(Prompt.systemPrompt.hasPrefix("You turn a user's command"))
    #expect(Prompt.qwen3(user: "tes").hasSuffix("<|im_start|>user\ntes<|im_end|>\n<|im_start|>assistant\n<think>\n\n</think>\n\n"))
}

/// The @Generable types must declare exactly the slots of src/schema.py (exported to schema.json).
@Test func generableMirrorsPythonSchema() throws {
    let url = try #require(Prompt.resource("schema", "json"))
    let obj = try JSONSerialization.jsonObject(with: Data(contentsOf: url)) as! [String: Any]
    let actions = obj["actions"] as! [String: [String: Any]]
    #expect(Set(actions.keys) == Set(appleActionSlots.keys))
    for (intent, slots) in actions {
        #expect(Set(slots.keys) == Set(appleActionSlots[intent] ?? []), "slots differ for \(intent)")
    }
}
