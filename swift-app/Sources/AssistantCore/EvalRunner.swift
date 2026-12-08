import Foundation

/// Runs the frozen test set through one backend and writes jsonl + csv.
///
/// Each jsonl row is the original test row (id, style, text, label) plus `output` and timing fields,
/// the format scripts/evaluate.py and eval/report.py read. Scoring happens in Python (src/metrics.py),
/// so both backends are scored by exactly the same code as every earlier run.
public enum EvalRunner {
    public static func readJSONL(_ url: URL) throws -> [[String: Any]] {
        let text = try String(contentsOf: url, encoding: .utf8)
        return try text.split(separator: "\n", omittingEmptySubsequences: true).map {
            guard let obj = try JSONSerialization.jsonObject(with: Data($0.utf8)) as? [String: Any] else {
                throw CocoaError(.fileReadCorruptFile)
            }
            return obj
        }
    }

    /// Walk up from the current directory to the repo root (the folder holding upstream/data/test.jsonl).
    public static func repoRoot() -> URL {
        var dir = URL(filePath: FileManager.default.currentDirectoryPath)
        for _ in 0..<6 {
            if FileManager.default.fileExists(atPath: dir.appending(path: "upstream/data/test.jsonl").path) { return dir }
            dir = dir.deletingLastPathComponent()
        }
        return URL(filePath: FileManager.default.currentDirectoryPath)
    }

    public static func run(
        backend: any AssistantBackend, data: URL, out: URL, limit: Int? = nil, warmup: Bool = true,
        meta: [String: Any] = [:], log: (String) -> Void = { print($0) }
    ) async throws {
        var rows = try readJSONL(data)
        if let limit { rows = Array(rows.prefix(limit)) }
        try FileManager.default.createDirectory(at: out.deletingLastPathComponent(), withIntermediateDirectories: true)

        if warmup, let first = rows.first?["text"] as? String {
            log("warm-up (untimed): \(first)")
            _ = await backend.run(first)
        }

        var lines: [String] = []
        var csv = ["id,style,backend,rejected,rejection_reason,latency_ms,output_tokens,tokens_per_sec,output"]
        for (i, row) in rows.enumerated() {
            let text = row["text"] as? String ?? ""
            let r = await backend.run(text)
            var o = row
            o["output"] = r.output
            o["backend"] = backend.id
            o["latency_ms"] = (r.latencyMs * 10).rounded() / 10
            o["prompt_tokens"] = r.promptTokens ?? NSNull()
            o["output_tokens"] = r.outputTokens ?? NSNull()
            o["tokens_per_sec"] = r.tokensPerSecond.map { ($0 * 10).rounded() / 10 } ?? NSNull()
            o["rejected"] = r.rejected
            o["rejection_reason"] = r.rejectionReason ?? NSNull()
            o["error"] = r.error ?? NSNull()
            let data = try JSONSerialization.data(withJSONObject: o, options: [.sortedKeys, .withoutEscapingSlashes])
            lines.append(String(decoding: data, as: UTF8.self))
            csv.append([
                row["id"] as? String ?? "", row["style"] as? String ?? "", backend.id, String(r.rejected),
                r.rejectionReason ?? "", String(format: "%.1f", r.latencyMs), r.outputTokens.map(String.init) ?? "",
                r.tokensPerSecond.map { String(format: "%.1f", $0) } ?? "", r.output,
            ].map(csvField).joined(separator: ","))
            let status = r.rejected ? "REJECTED(\(r.rejectionReason ?? ""))" : (r.error != nil ? "ERROR" : r.output)
            log(String(format: "%3d/%d %6.0f ms  %@ -> %@", i + 1, rows.count, r.latencyMs, text, status))
        }
        try (lines.joined(separator: "\n") + "\n").write(to: out, atomically: true, encoding: .utf8)
        try (csv.joined(separator: "\n") + "\n").write(
            to: out.deletingPathExtension().appendingPathExtension("csv"), atomically: true, encoding: .utf8)

        var m = meta
        m["backend"] = backend.id
        m["n"] = rows.count
        m["os"] = ProcessInfo.processInfo.operatingSystemVersionString
        m["machine"] = machineModel()
        m["memory_gb"] = Double(ProcessInfo.processInfo.physicalMemory) / 1_073_741_824
        m["date"] = ISO8601DateFormatter().string(from: Date())
        let md = try JSONSerialization.data(withJSONObject: m, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes])
        try md.write(to: out.deletingPathExtension().appendingPathExtension("meta.json"))
        log("wrote \(rows.count) rows -> \(out.path) (+ .csv, .meta.json)")
    }

    static func csvField(_ s: String) -> String {
        s.contains(where: { $0 == "," || $0 == "\"" || $0 == "\n" }) ? "\"" + s.replacingOccurrences(of: "\"", with: "\"\"") + "\"" : s
    }

    public static func machineModel() -> String {
        var size = 0
        sysctlbyname("hw.model", nil, &size, nil, 0)
        var buf = [CChar](repeating: 0, count: max(size, 1))
        sysctlbyname("hw.model", &buf, &size, nil, 0)
        return String(cString: buf)
    }
}
