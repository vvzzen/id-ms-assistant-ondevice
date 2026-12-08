import AssistantCore
import Foundation

// Batch evaluation CLI. Run from the repo root or swift-app/ (paths default to the repo's data/ and results/).
//
//   assistant-eval availability
//   assistant-eval check-prompts [--model PATH]
//   assistant-eval run --backend mlx|apple|apple-text [--model PATH] [--limit N] [--out PATH]
//   assistant-eval ask --backend mlx|apple|apple-text "bangunin gw jam 6 besok"

let usage = """
usage:
  assistant-eval availability
  assistant-eval check-prompts [--model PATH_OR_HUB_ID] [--expected eval/expected_prompts_qwen3.jsonl]
  assistant-eval run --backend mlx|apple|apple-text [--model PATH_OR_HUB_ID] [--data upstream/data/test.jsonl] [--out FILE.jsonl] [--limit N]
  assistant-eval ask --backend mlx|apple|apple-text [--model PATH_OR_HUB_ID] "command text"
"""

var args = Array(CommandLine.arguments.dropFirst())
guard let command = args.first else { print(usage); exit(2) }
args.removeFirst()

func option(_ name: String) -> String? {
    guard let i = args.firstIndex(of: name), i + 1 < args.count else { return nil }
    let v = args[i + 1]
    args.removeSubrange(i...(i + 1))
    return v
}

let root = EvalRunner.repoRoot()
let defaultModel: String = {
    let local = root.appending(path: "models/mlx/qwen3-1.7b-id-ms-assistant-4bit")
    return FileManager.default.fileExists(atPath: local.path) ? local.path : MLXBackend.defaultModel
}()

func makeBackend(_ name: String, model: String) async throws -> any AssistantBackend {
    switch name {
    case "mlx": return try await MLXBackend.load(source: model)
    case "apple": return AppleFMBackend(mode: .guided)
    case "apple-text": return AppleFMBackend(mode: .text)
    default: print(usage); exit(2)
    }
}

func printJSON(_ value: some Encodable) {
    let enc = JSONEncoder()
    enc.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
    print(String(decoding: try! enc.encode(value), as: UTF8.self))
}

switch command {
case "availability":
    let a = AppleFMBackend().availability()
    printJSON(a)
    // Also save it next to the results, since it explains rejections.
    let out = root.appending(path: "results/runs/apple_availability.json")
    try? FileManager.default.createDirectory(at: out.deletingLastPathComponent(), withIntermediateDirectories: true)
    let enc = JSONEncoder()
    enc.outputFormatting = [.prettyPrinted, .sortedKeys]
    try enc.encode(a).write(to: out)

case "check-prompts":
    let model = option("--model") ?? defaultModel
    let expected = URL(filePath: option("--expected") ?? root.appending(path: "eval/expected_prompts_qwen3.jsonl").path)
    let tests = try EvalRunner.readJSONL(root.appending(path: "upstream/data/test.jsonl"))
    let texts = Dictionary(uniqueKeysWithValues: tests.map { ($0["id"] as! String, $0["text"] as! String) })
    let backend = try await MLXBackend.load(source: model)
    var bad = 0
    let rows = try EvalRunner.readJSONL(expected)
    for row in rows {
        let id = row["id"] as! String
        let mine = Prompt.qwen3(user: texts[id]!)
        let ids = await backend.encode(mine)
        let wantIds = (row["prompt_ids"] as? [NSNumber])?.map(\.intValue)
        if mine != row["prompt"] as? String || (wantIds != nil && ids != wantIds) {
            bad += 1
            print("MISMATCH \(id): string \(mine == row["prompt"] as? String ? "ok" : "differs"), ids \(ids == wantIds ? "ok" : "differ (\(ids.count) vs \(wantIds?.count ?? -1))")")
        }
    }
    print(bad == 0 ? "prompt parity OK: \(rows.count) prompts identical to the Python chat template (string and token ids)"
                   : "\(bad)/\(rows.count) prompts differ")
    exit(bad == 0 ? 0 : 1)

case "run":
    guard let name = option("--backend") else { print(usage); exit(2) }
    let model = option("--model") ?? defaultModel
    let data = URL(filePath: option("--data") ?? root.appending(path: "upstream/data/test.jsonl").path)
    let limit = option("--limit").flatMap(Int.init)
    let backend = try await makeBackend(name, model: model)
    let out = URL(filePath: option("--out") ?? root.appending(path: "results/runs/\(backend.id).jsonl").path)
    var meta: [String: Any] = ["data": data.lastPathComponent]
    if let b = backend as? MLXBackend { meta["model"] = b.source; meta["max_new_tokens"] = b.maxNewTokens; meta["decoding"] = "greedy (temperature 0)" }
    if let b = backend as? AppleFMBackend {
        let a = b.availability()
        meta["model"] = "SystemLanguageModel.default"
        meta["decoding"] = "greedy (SamplingMode.greedy)"
        meta["apple_available"] = a.available
        meta["apple_unavailable_reason"] = a.reason ?? NSNull()
        meta["apple_supports_id_ID"] = a.supportsIndonesian
        meta["apple_supports_ms_MY"] = a.supportsMalay
        meta["apple_current_locale"] = a.currentLocale
        if !a.available { print("Apple model unavailable: \(a.reason ?? "?"); every row will be recorded as an error") }
    }
    try await EvalRunner.run(backend: backend, data: data, out: out, limit: limit, meta: meta)

case "ask":
    guard let name = option("--backend"), let text = args.last else { print(usage); exit(2) }
    let model = option("--model") ?? defaultModel
    let backend = try await makeBackend(name, model: model)
    let r = await backend.run(text)
    print(r.action?.cardLine ?? "(no action)")
    print(r.output)
    print(String(format: "%.0f ms, %@ tok/s%@", r.latencyMs, r.tokensPerSecond.map { String(format: "%.1f", $0) } ?? "–",
                 r.rejected ? ", REJECTED: \(r.rejectionReason ?? "")" : (r.error.map { ", error: \($0)" } ?? "")))

default:
    print(usage)
    exit(2)
}
