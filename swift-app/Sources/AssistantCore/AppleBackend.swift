import Foundation
import FoundationModels

/// Backend A: Apple's on-device Foundation Model (SystemLanguageModel.default).
///
/// Same instructions as the Qwen3 runs (src/prompting.py SYSTEM_PROMPT). Two modes:
///  - `.guided` (default): guided generation into the @Generable `AppleAction`, so output is always
///    schema-valid when the model answers. This is how Apple intends the API to be used.
///  - `.text`: plain text, parsed like the Qwen3 output, to compare like for like.
/// A fresh session per command (no history leaks between test rows), greedy sampling.
///
/// Rejections are recorded, never worked around: no prompt translation, no locale spoofing.
public final class AppleFMBackend: AssistantBackend, @unchecked Sendable {
    public enum Mode: String, Sendable { case guided, text }

    public let mode: Mode
    public var id: String { "apple_fm_\(mode.rawValue)" }
    public var maxResponseTokens = 256
    let model = SystemLanguageModel.default

    public init(mode: Mode = .guided) {
        self.mode = mode
    }

    // MARK: Availability

    public struct Availability: Sendable, Codable {
        public var available: Bool
        public var reason: String?
        public var supportsIndonesian: Bool
        public var supportsMalay: Bool
        public var supportsCurrentLocale: Bool
        public var currentLocale: String
        public var supportedLanguages: [String]
        public var contextSize: Int?
    }

    public func availability() -> Availability {
        let avail: Bool
        var reason: String?
        switch model.availability {
        case .available: avail = true
        case .unavailable(let r):
            avail = false
            switch r {
            case .deviceNotEligible: reason = "deviceNotEligible"
            case .appleIntelligenceNotEnabled: reason = "appleIntelligenceNotEnabled"
            case .modelNotReady: reason = "modelNotReady"
            @unknown default: reason = "\(r)"
            }
        @unknown default:
            avail = false
            reason = "unknown"
        }
        let langs = model.supportedLanguages.map { $0.maximalIdentifier }.sorted()
        return Availability(
            available: avail, reason: reason,
            supportsIndonesian: model.supportsLocale(Locale(identifier: "id_ID")),
            supportsMalay: model.supportsLocale(Locale(identifier: "ms_MY")),
            supportsCurrentLocale: model.supportsLocale(),
            currentLocale: Locale.current.identifier,
            supportedLanguages: langs,
            contextSize: avail ? model.contextSize : nil)
    }

    // MARK: Run

    public func run(_ text: String) async -> BackendResult {
        let session = LanguageModelSession(model: model, instructions: Prompt.systemPrompt)
        let options = GenerationOptions(samplingMode: .greedy, maximumResponseTokens: maxResponseTokens)
        let start = ContinuousClock.now
        do {
            switch mode {
            case .guided:
                let response = try await session.respond(to: text, generating: AppleAction.self, options: options)
                let flat = response.content.flat
                return BackendResult(
                    output: flat.json, action: flat, latencyMs: elapsedMs(since: start),
                    promptTokens: response.usage.input.totalTokenCount,
                    outputTokens: response.usage.output.totalTokenCount,
                    tokensPerSecond: Self.tps(response.usage.output.totalTokenCount, elapsedMs(since: start)))
            case .text:
                let response = try await session.respond(to: text, options: options)
                return BackendResult(
                    output: response.content.trimmingCharacters(in: .whitespacesAndNewlines),
                    latencyMs: elapsedMs(since: start),
                    promptTokens: response.usage.input.totalTokenCount,
                    outputTokens: response.usage.output.totalTokenCount,
                    tokensPerSecond: Self.tps(response.usage.output.totalTokenCount, elapsedMs(since: start)))
            }
        } catch {
            let ms = elapsedMs(since: start)
            let (rejection, detail) = Self.classify(error)
            if let rejection {
                return BackendResult(output: "", latencyMs: ms, rejected: true, rejectionReason: rejection, error: detail)
            }
            return BackendResult(output: "", latencyMs: ms, error: detail)
        }
    }

    /// Output tokens per second over the whole call (includes prompt processing; Apple doesn't report
    /// prefill and decode time separately).
    static func tps(_ tokens: Int, _ ms: Double) -> Double? {
        tokens > 0 && ms > 0 ? Double(tokens) / (ms / 1000) : nil
    }

    /// (rejection reason or nil, human-readable detail). Rejection = the model/framework declined to answer.
    /// macOS 27 throws `LanguageModelError`; the older `LanguageModelSession.GenerationError` is handled too.
    static func classify(_ error: any Error) -> (String?, String) {
        var detail = "\(type(of: error)): \(error)"
        if let e = error as? LanguageModelError, case .unsupportedGenerationGuide(let g) = e {
            detail += " (schema: \(g.schemaName ?? "-"); \(g.debugDescription); \(g.metadata))"
        }
        if let e = error as? LanguageModelError {
            switch e {
            case .unsupportedLanguageOrLocale: return ("unsupported_language_or_locale", detail)
            case .guardrailViolation: return ("guardrail_violation", detail)
            case .refusal: return ("refusal", detail)
            default: return (nil, detail)
            }
        }
        if let e = error as? LanguageModelSession.GenerationError {
            switch e {
            case .unsupportedLanguageOrLocale: return ("unsupported_language_or_locale", detail)
            case .guardrailViolation: return ("guardrail_violation", detail)
            case .refusal: return ("refusal", detail)
            default: return (nil, detail)
            }
        }
        return (nil, detail)
    }
}
