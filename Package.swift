// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SwipeableTabView",
    platforms: [.iOS(.v15)],
    products: [.library(name: "SwipeableTabView", targets: ["SwipeableTabView"])],
    targets: [
        .target(name: "SwipeableTabView"),
        .testTarget(name: "SwipeableTabViewTests", dependencies: ["SwipeableTabView"])
    ]
)
