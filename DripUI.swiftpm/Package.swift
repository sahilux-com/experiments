// swift-tools-version: 5.9

// Swift Playgrounds / Xcode app package.
// Open the DripUI.swiftpm folder in Xcode 15+ (or Swift Playgrounds 4.4+) and run.

import PackageDescription
import AppleProductTypes

let package = Package(
    name: "DripUI",
    platforms: [
        .iOS("17.0")
    ],
    products: [
        .iOSApplication(
            name: "DripUI",
            targets: ["AppModule"],
            bundleIdentifier: "com.example.DripUI",
            teamIdentifier: "",
            displayVersion: "1.0",
            bundleVersion: "1",
            appIcon: .placeholder(icon: .star),
            accentColor: .presetColor(.red),
            supportedDeviceFamilies: [
                .phone
            ],
            supportedInterfaceOrientations: [
                .portrait
            ]
        )
    ],
    targets: [
        .executableTarget(
            name: "AppModule",
            path: "."
        )
    ]
)
