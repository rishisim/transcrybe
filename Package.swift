// swift-tools-version: 6.3

import PackageDescription

let package = Package(
    name: "Transcrybe",
    platforms: [
        .macOS(.v14),
    ],
    products: [
        .executable(name: "Transcrybe", targets: ["Transcrybe"]),
    ],
    targets: [
        .target(
            name: "TranscrybeCore",
            path: "Sources/TranscrybeCore"
        ),
        .executableTarget(
            name: "Transcrybe",
            dependencies: ["TranscrybeCore"],
            path: "Sources/TranscrybeApp"
        ),
        .testTarget(
            name: "TranscrybeCoreTests",
            dependencies: ["TranscrybeCore"],
            path: "Tests/TranscrybeCoreTests"
        ),
    ],
    swiftLanguageModes: [.v6]
)
