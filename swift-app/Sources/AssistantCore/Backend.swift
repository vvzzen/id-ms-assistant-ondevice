import Foundation

/// What one backend returned for one command.
public struct BackendResult: Sendable {
    /// Text that gets scored by src/metrics.py. MLX: the raw generation. Apple: the guided-generation
    /// result serialized as flat JSON (or raw text in `.text` mode). Empty when rejected or failed.
    public var output: String
    public var action: FlatAction?
    public var latencyMs: Double
    public var promptTokens: Int?
    public var outputTokens: Int?
    public var tokensPerSecond: Double?
    /// The model or framework declined to answer (unsupported language, guardrail, refusal).
    public var rejected: Bool = false
    public var rejectionReason: String?
    /// Any other failure (decoding, context size, assets, ...). Not a rejection; still scored as invalid.
    public var error: String?

    public init(output: String, action: FlatAction? = nil, latencyMs: Double, promptTokens: Int? = nil,
                outputTokens: Int? = nil, tokensPerSecond: Double? = nil, rejected: Bool = false,
                rejectionReason: String? = nil, error: String? = nil) {
        self.output = output
        self.action = action ?? FlatAction.parse(output)
        self.latencyMs = latencyMs
        self.promptTokens = promptTokens
        self.outputTokens = outputTokens
        self.tokensPerSecond = tokensPerSecond
        self.rejected = rejected
        self.rejectionReason = rejectionReason
        self.error = error
    }
}

public protocol AssistantBackend: AnyObject, Sendable {
    /// Short id used in result files, e.g. "apple_fm_guided", "mlx_swift_4bit".
    var id: String { get }
    func run(_ text: String) async -> BackendResult
}

func elapsedMs(since start: ContinuousClock.Instant) -> Double {
    let d = ContinuousClock.now - start
    return Double(d.components.seconds) * 1000 + Double(d.components.attoseconds) / 1e15
}
