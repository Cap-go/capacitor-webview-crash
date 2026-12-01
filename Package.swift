// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CapgoCapacitorWebviewCrash",
    platforms: [.iOS(.v16)],
    products: [
        .library(
            name: "CapgoCapacitorWebviewCrash",
            targets: ["WebViewCrashPlugin"])
    ],
    dependencies: [
        .package(url: "https://github.com/ionic-team/capacitor.git", from: "9.0.0")
    ],
    targets: [
        .target(
            name: "WebViewCrashPlugin",
            dependencies: [
                .product(name: "Capacitor", package: "capacitor")
            ],
            path: "ios/Sources/WebViewCrashPlugin"),
        .testTarget(
            name: "WebViewCrashPluginTests",
            dependencies: ["WebViewCrashPlugin"],
            path: "ios/Tests/WebViewCrashPluginTests")
    ]
)
