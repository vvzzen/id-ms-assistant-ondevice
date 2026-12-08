import AssistantCore
import SwiftUI

struct ContentView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: 14) {
            Picker("Backend", selection: $model.choice) {
                ForEach(BackendChoice.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            HStack(spacing: 16) {
                StatusDot(ok: model.appleReady, label: "Apple", detail: model.appleStatus)
                StatusDot(ok: model.qwenReady, label: "Qwen3", detail: model.qwenStatus)
            }
            .font(.caption)

            HStack {
                TextField("Type a command in Indonesian, Malay, slang or code-switched…", text: $model.input)
                    .textFieldStyle(.roundedBorder)
                    .font(.title3)
                    .onSubmit { Task { await model.run() } }
                Button {
                    Task { await model.run() }
                } label: {
                    if model.running { ProgressView().controlSize(.small) } else { Text("Run") }
                }
                .keyboardShortcut(.return, modifiers: .command)
                .disabled(model.running)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(model.examples, id: \.self) { ex in
                        Button(ex) { model.input = ex; Task { await model.run() } }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                    }
                }
            }

            HStack(alignment: .top, spacing: 12) {
                ForEach(model.outcomes) { OutcomeCard(outcome: $0) }
            }
            Spacer()
        }
        .padding(20)
    }
}

struct StatusDot: View {
    let ok: Bool
    let label: String
    let detail: String
    var body: some View {
        HStack(spacing: 4) {
            Circle().fill(ok ? .green : .orange).frame(width: 8, height: 8)
            Text(label).bold()
            Text(detail).foregroundStyle(.secondary).lineLimit(1)
        }
    }
}

struct OutcomeCard: View {
    let outcome: RunOutcome

    var body: some View {
        let r = outcome.result
        VStack(alignment: .leading, spacing: 10) {
            Text(outcome.backendName).font(.caption).foregroundStyle(.secondary)

            Group {
                if r.rejected {
                    Label("Rejected: \(r.rejectionReason ?? "unknown")", systemImage: "hand.raised")
                        .foregroundStyle(.orange)
                } else if let action = r.action {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(action.cardLine).font(.title2.weight(.semibold))
                        if let detail = action.cardDetail { Text(detail).font(.title3) }
                    }
                } else {
                    Label(r.error == nil ? "No valid action" : "Error", systemImage: "exclamationmark.triangle")
                        .foregroundStyle(.red)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 10))

            HStack(spacing: 14) {
                Metric(label: "latency", value: String(format: "%.0f ms", r.latencyMs))
                Metric(label: "tokens/s", value: r.tokensPerSecond.map { String(format: "%.1f", $0) } ?? "–")
                Metric(label: "out tokens", value: r.outputTokens.map(String.init) ?? "–")
            }

            Text("Raw JSON").font(.caption).foregroundStyle(.secondary)
            Text(r.output.isEmpty ? (r.error ?? "(empty)") : r.output)
                .font(.system(.body, design: .monospaced))
                .textSelection(.enabled)
                .lineLimit(8)
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.black.opacity(0.06), in: RoundedRectangle(cornerRadius: 6))
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(.separator))
    }
}

struct Metric: View {
    let label: String
    let value: String
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(value).font(.system(.callout, design: .monospaced)).bold()
            Text(label).font(.caption2).foregroundStyle(.secondary)
        }
    }
}
