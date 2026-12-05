// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "NepaliCalendar",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(name: "NepaliCalendar", path: "Sources/NepaliCalendar"),
        .testTarget(name: "NepaliCalendarTests", dependencies: ["NepaliCalendar"], path: "Tests/NepaliCalendarTests"),
    ]
)
