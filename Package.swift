// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Thred",
    defaultLocalization: "en",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(name: "ThredSanitiser", targets: ["ThredSanitiser"]),
        .library(name: "ThredCrypto", targets: ["ThredCrypto"]),
        .library(name: "ThredPersistence", targets: ["ThredPersistence"]),
        .library(name: "ThredEngine", targets: ["ThredEngine"]),
        .library(name: "ThredLLM", targets: ["ThredLLM"]),
        .library(name: "ThredFixtures", targets: ["ThredFixtures"]),
        .library(name: "ThredDesign", targets: ["ThredDesign"]),
    ],
    targets: [
        .target(name: "ThredSanitiser"),
        .target(name: "ThredCrypto"),
        .target(name: "ThredPersistence"),
        .target(name: "ThredEngine"),
        .target(
            name: "ThredLLM",
            dependencies: ["ThredSanitiser", "ThredPersistence"],
            resources: [.process("Prompts")]
        ),
        .target(
            name: "ThredFixtures",
            dependencies: ["ThredPersistence"],
            resources: [.process("Resources")]
        ),
        .target(name: "ThredDesign"),
        .testTarget(name: "ThredSanitiserTests", dependencies: ["ThredSanitiser"]),
        .testTarget(name: "ThredCryptoTests", dependencies: ["ThredCrypto"]),
        .testTarget(name: "ThredPersistenceTests", dependencies: ["ThredPersistence"]),
        .testTarget(name: "ThredEngineTests", dependencies: ["ThredEngine"]),
        .testTarget(
            name: "ThredLLMTests",
            dependencies: ["ThredLLM", "ThredSanitiser"]
        ),
        .testTarget(
            name: "ThredFixturesTests",
            dependencies: ["ThredFixtures", "ThredEngine", "ThredPersistence"]
        ),
        .testTarget(name: "ThredDesignTests", dependencies: ["ThredDesign"]),
    ],
    swiftLanguageModes: [.v6]
)
