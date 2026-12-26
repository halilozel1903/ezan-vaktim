// swift-tools-version: 5.9
import PackageDescription

// The prayer times as a library. The app itself is built with EzanVaktim.xcodeproj.
let package = Package(
    name: "ezan-vaktim",
    products: [
        .library(name: "PrayerTimes", targets: ["PrayerTimes"]),
    ],
    targets: [
        .target(name: "PrayerTimes", path: "Shared",
                exclude: ["Formatting.swift", "PrayerCard.swift", "Skyline.swift", "WeekTable.swift"]),
        .testTarget(name: "PrayerTimesTests", dependencies: ["PrayerTimes"], path: "Tests"),
    ]
)
