import Foundation

/// Prompt construction shared by both backends.
///
/// The system prompt is `src/prompting.py`'s SYSTEM_PROMPT, exported byte for byte by
/// `eval/export_for_swift.py` into Resources/system_prompt.txt, so Python and Swift can't drift.
public enum Prompt {
    public static let systemPrompt: String = {
        guard let url = Bundle.module.url(forResource: "system_prompt", withExtension: "txt"),
              let text = try? String(contentsOf: url, encoding: .utf8)
        else { fatalError("system_prompt.txt missing from AssistantCore resources; run eval/export_for_swift.py") }
        return text
    }()

    /// URL of a bundled resource (system_prompt.txt, schema.json).
    public static func resource(_ name: String, _ ext: String) -> URL? {
        Bundle.module.url(forResource: name, withExtension: ext)
    }

    /// Qwen3 chat template for [system, user] with `add_generation_prompt=True, enable_thinking=False`,
    /// written out by hand. `assistant-eval check-prompts` compares it, string and token ids, with what the
    /// real Jinja template in transformers produces for every test row (eval/expected_prompts_qwen3.jsonl).
    public static func qwen3(user: String, system: String = systemPrompt) -> String {
        "<|im_start|>system\n\(system)<|im_end|>\n"
            + "<|im_start|>user\n\(user)<|im_end|>\n"
            + "<|im_start|>assistant\n<think>\n\n</think>\n\n"
    }
}
