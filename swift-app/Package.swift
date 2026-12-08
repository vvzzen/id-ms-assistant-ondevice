// swift-tools-version: 6.2
//
// On-device comparison app: Apple Foundation Models vs the fine-tuned Qwen3-1.7B (MLX 4-bit).
//
// Build with xcodebuild (MLX needs its Metal shaders compiled, which plain `swift build` does not do):
//   cd swift-app
//   xcodebuild -scheme AssistantApp   -destination 'platform=macOS' -derivedDataPath .build/xcode build
//   xcodebuild -scheme assistant-eval -destination 'platform=macOS' -derivedDataPath .build/xcode build
// or open Package.swift in Xcode and run the AssistantApp scheme.

import PackageDescription

let v5: [SwiftSetting] = [.swiftLanguageMode(.v5)]

let package = Package(
    name: "OnDeviceAssistant",
    platforms: [.macOS("27.0")],
    products: [
        .executable(name: "AssistantApp", targets: ["AssistantApp"]),
        .executable(name: "assistant-eval", targets: ["assistant-eval"]),
    ],
    dependencies: [
        .package(url: "https://github.com/ml-explore/mlx-swift-lm", .upToNextMinor(from: "3.33.0")),
        .package(url: "https://github.com/huggingface/swift-huggingface", from: "0.9.0"),
        .package(url: "https://github.com/huggingface/swift-transformers", from: "1.3.0"),
    ],
    targets: [
        .target(
            name: "AssistantCore",
            dependencies: [
                .product(name: "MLXLLM", package: "mlx-swift-lm"),
                .product(name: "MLXLMCommon", package: "mlx-swift-lm"),
                .product(name: "HuggingFace", package: "swift-huggingface"),
                .product(name: "Tokenizers", package: "swift-transformers"),
            ],
            resources: [.process("Resources")],
            swiftSettings: v5
        ),
        .executableTarget(name: "AssistantApp", dependencies: ["AssistantCore"], swiftSettings: v5),
        .executableTarget(name: "assistant-eval", dependencies: ["AssistantCore"], swiftSettings: v5),
        .testTarget(name: "AssistantCoreTests", dependencies: ["AssistantCore"], swiftSettings: v5),
    ]
)
