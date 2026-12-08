import AppKit
import AssistantCore
import SwiftUI

@main
struct AssistantApp: App {
    @State private var model = AppModel()

    init() {
        // Launched as a SwiftPM executable there is no app bundle; make it a regular foreground app.
        NSApplication.shared.setActivationPolicy(.regular)
        NSApplication.shared.activate()
    }

    var body: some Scene {
        WindowGroup("On-device Assistant · ID/MS") {
            ContentView()
                .environment(model)
                .frame(minWidth: 760, minHeight: 560)
                .task { await model.prepare() }
        }
    }
}

enum BackendChoice: String, CaseIterable, Identifiable {
    case apple = "Apple Foundation Model"
    case qwen = "Qwen3-1.7B LoRA (MLX 4-bit)"
    case both = "Both"
    var id: String { rawValue }
}

struct RunOutcome: Identifiable {
    let id = UUID()
    let backendName: String
    let result: BackendResult
}

@Observable @MainActor
final class AppModel {
    var choice: BackendChoice = .both
    var input = "bangunin aku jam setengah 7 besok pagi"
    var outcomes: [RunOutcome] = []
    var running = false

    var appleStatus = "checking…"
    var appleReady = false
    var qwenStatus = "not loaded"
    var qwenReady = false

    let apple = AppleFMBackend(mode: .guided)
    var qwen: MLXBackend?

    /// Example commands for the demo: written for the demo, in neither data/train.jsonl nor data/test.jsonl.
    let examples = [
        "bangunin aku jam setengah 7 besok pagi",
        "chat si Dimas di telegram, bilang meeting diundur",
        "Bawa saya ke Pavilion KL, naik LRT.",
        "pasang timer sejam setengah buat rendang",
        "ingetin gw bayar kos lusa jam 9 malem",
        "Tolong video call Mak Cik Siti.",
    ]

    func prepare() async {
        let a = apple.availability()
        appleReady = a.available
        appleStatus = a.available
            ? "ready · Indonesian \(a.supportsIndonesian ? "supported" : "not supported") · Malay \(a.supportsMalay ? "supported" : "not supported")"
            : "unavailable: \(a.reason ?? "?")"
        await loadQwen()
    }

    func loadQwen() async {
        guard qwen == nil else { return }
        qwenStatus = "loading…"
        let source = Self.localModelPath() ?? MLXBackend.defaultModel
        do {
            qwen = try await MLXBackend.load(source: source) { [weak self] p in
                Task { @MainActor in self?.qwenStatus = String(format: "downloading %.0f%%", p * 100) }
            }
            qwenReady = true
            qwenStatus = "ready · \(source.hasPrefix("/") ? "local" : source)"
        } catch {
            qwenStatus = "load failed: \(error.localizedDescription)"
        }
    }

    static func localModelPath() -> String? {
        let root = EvalRunner.repoRoot()
        let p = root.appending(path: "models/mlx/qwen3-1.7b-id-ms-assistant-4bit").path
        if let env = ProcessInfo.processInfo.environment["QWEN_MLX_MODEL"] { return env }
        return FileManager.default.fileExists(atPath: p) ? p : nil
    }

    func run() async {
        let text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !running else { return }
        running = true
        defer { running = false }
        outcomes = []
        if choice != .qwen {
            outcomes.append(RunOutcome(backendName: BackendChoice.apple.rawValue, result: await apple.run(text)))
        }
        if choice != .apple, let qwen {
            outcomes.append(RunOutcome(backendName: BackendChoice.qwen.rawValue, result: await qwen.run(text)))
        }
    }
}
