// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "Calculator",
    platforms: [
        .macOS(.v26)
    ],
    targets: [
        .target(
            name: "CalculatorEngine"
        ),
        .executableTarget(
            name: "CalculatorApp",
            dependencies: ["CalculatorEngine"]
        ),
        .testTarget(
            name: "CalculatorEngineTests",
            dependencies: ["CalculatorEngine"]
        ),
        .testTarget(
            name: "ScriptTests"
        )
    ]
)
