// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "NOCTA",
    platforms: [.macOS(.v12)],
    products: [.executable(name: "NOCTA", targets: ["NOCTA"])],
    targets: [
        .executableTarget(name: "NOCTA"),
        .testTarget(name: "NOCTATests", dependencies: ["NOCTA"])
    ]
)
