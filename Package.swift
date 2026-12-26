// swift-tools-version: 5.9
import PackageDescription

// Only for the tests: the app itself is built with EzanVaktim.xcodeproj.
let package = Package(
    name: "EzanVaktim",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "PrayerCore", path: "Shared",
                exclude: ["Formatting.swift", "PrayerCard.swift", "Skyline.swift", "WeekTable.swift"]),
        .testTarget(name: "PrayerCoreTests", dependencies: ["PrayerCore"], path: "Tests"),
    ]
)
