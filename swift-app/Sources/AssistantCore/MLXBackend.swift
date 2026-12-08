import Foundation
import HuggingFace
import MLX
import MLXLLM
import MLXLMCommon
import Tokenizers

/// Backend B: the fine-tuned Qwen3-1.7B (LoRA merged, MLX 4-bit) via mlx-swift-lm.
///
/// Same prompt as the Python runs (hand-rendered Qwen3 template, thinking off, checked against the
/// real Jinja template by `assistant-eval check-prompts`), greedy decoding (temperature 0 → ArgMaxSampler),
/// at most 128 new tokens.
public final class MLXBackend: AssistantBackend, @unchecked Sendable {
    public let id = "mlx_swift_4bit"
    public let source: String
    let container: ModelContainer
    public static let defaultModel = "vvzzen/qwen3-1.7b-id-ms-assistant-mlx-4bit"
    public var maxNewTokens = 128

    private init(source: String, container: ModelContainer) {
        self.source = source
        self.container = container
    }

    /// `source` is a local MLX folder (from models/convert_mlx.sh) or a Hugging Face repo id.
    public static func load(source: String = defaultModel,
                            progress: (@Sendable (Double) -> Void)? = nil) async throws -> MLXBackend {
        // Keep the Metal buffer cache small: this has to share 8 GB with everything else.
        Memory.cacheLimit = 64 * 1024 * 1024
        let expanded = (source as NSString).expandingTildeInPath
        let container: ModelContainer
        if FileManager.default.fileExists(atPath: expanded) {
            container = try await loadModelContainer(
                from: URL(filePath: expanded), using: TransformersTokenizerLoader())
        } else {
            container = try await loadModelContainer(
                from: HubDownloader(), using: TransformersTokenizerLoader(), id: source,
                progress: .download { p in progress?(p.fractionCompleted) })
        }
        return MLXBackend(source: source, container: container)
    }

    /// Token ids for a prompt, for the parity check against transformers.
    public func encode(_ prompt: String) async -> [Int] {
        await container.perform { context in
            context.tokenizer.encode(text: prompt, addSpecialTokens: false)
        }
    }

    public func run(_ text: String) async -> BackendResult {
        let prompt = Prompt.qwen3(user: text)
        let maxTokens = maxNewTokens
        let start = ContinuousClock.now
        do {
            let (out, info, promptCount) = try await container.perform { context in
                let ids = context.tokenizer.encode(text: prompt, addSpecialTokens: false)
                let input = LMInput(tokens: MLXArray(ids))
                let params = GenerateParameters(maxTokens: maxTokens, temperature: 0)
                var text = "", reasoning = ""
                var info: GenerateCompletionInfo?
                for await event in try MLXLMCommon.generate(input: input, parameters: params, context: context) {
                    switch event {
                    case .chunk(let s): text += s
                    case .reasoning(let s): reasoning += s
                    case .info(let i): info = i
                    default: break
                    }
                }
                // The prompt closes an empty <think></think>, so no reasoning is expected; if the library
                // routes anything there anyway, keep it so it's visible in the output and gets scored.
                if text.isEmpty && !reasoning.isEmpty { text = reasoning }
                return (text, info, ids.count)
            }
            return BackendResult(
                output: out.trimmingCharacters(in: .whitespacesAndNewlines),
                latencyMs: elapsedMs(since: start),
                promptTokens: promptCount,
                outputTokens: info?.generationTokenCount,
                tokensPerSecond: info?.tokensPerSecond)
        } catch {
            return BackendResult(output: "", latencyMs: elapsedMs(since: start), error: "\(error)")
        }
    }
}
