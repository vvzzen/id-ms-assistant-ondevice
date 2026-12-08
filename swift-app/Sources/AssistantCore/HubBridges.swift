import Foundation
import HuggingFace
import MLXLMCommon
import Tokenizers

// Hand-written equivalents of mlx-swift-lm's `#hubDownloader()` and `#huggingFaceTokenizerLoader()`
// macros (MLXHuggingFaceMacros, 3.33.0). Writing them out avoids depending on a third-party compiler
// plugin that Xcode would otherwise ask to trust before building.

enum HubBridgeError: Error, CustomStringConvertible {
    case invalidRepositoryID(String)
    var description: String {
        switch self {
        case .invalidRepositoryID(let id): "invalid Hugging Face repository id: \(id)"
        }
    }
}

/// Downloads model snapshots through swift-huggingface's `HubClient` (anonymous; public repos only).
struct HubDownloader: MLXLMCommon.Downloader {
    private let client: HubClient

    init(_ client: HubClient = HubClient()) { self.client = client }

    func download(
        id: String,
        revision: String?,
        matching patterns: [String],
        useLatest: Bool,
        progressHandler: @Sendable @escaping (Progress) -> Void
    ) async throws -> URL {
        guard let repo = Repo.ID(rawValue: id) else { throw HubBridgeError.invalidRepositoryID(id) }
        return try await client.downloadSnapshot(
            of: repo, revision: revision ?? "main", matching: patterns,
            progressHandler: { @MainActor progress in progressHandler(progress) })
    }
}

/// Loads a swift-transformers tokenizer from a model folder and adapts it to MLXLMCommon.Tokenizer.
struct TransformersTokenizerLoader: MLXLMCommon.TokenizerLoader {
    func load(from directory: URL) async throws -> any MLXLMCommon.Tokenizer {
        TokenizerBridge(try await AutoTokenizer.from(modelFolder: directory))
    }
}

struct TokenizerBridge: MLXLMCommon.Tokenizer {
    private let upstream: any Tokenizers.Tokenizer

    init(_ upstream: any Tokenizers.Tokenizer) { self.upstream = upstream }

    func encode(text: String, addSpecialTokens: Bool) -> [Int] {
        upstream.encode(text: text, addSpecialTokens: addSpecialTokens)
    }

    func decode(tokenIds: [Int], skipSpecialTokens: Bool) -> String {
        upstream.decode(tokens: tokenIds, skipSpecialTokens: skipSpecialTokens)
    }

    func convertTokenToId(_ token: String) -> Int? { upstream.convertTokenToId(token) }
    func convertIdToToken(_ id: Int) -> String? { upstream.convertIdToToken(id) }

    var bosToken: String? { upstream.bosToken }
    var eosToken: String? { upstream.eosToken }
    var unknownToken: String? { upstream.unknownToken }

    func applyChatTemplate(
        messages: [[String: any Sendable]],
        tools: [[String: any Sendable]]?,
        additionalContext: [String: any Sendable]?
    ) throws -> [Int] {
        do {
            return try upstream.applyChatTemplate(
                messages: messages, tools: tools, additionalContext: additionalContext)
        } catch Tokenizers.TokenizerError.missingChatTemplate {
            throw MLXLMCommon.TokenizerError.missingChatTemplate
        }
    }
}
