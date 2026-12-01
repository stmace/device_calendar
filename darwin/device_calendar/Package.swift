// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.
//
// Swift Package Manager manifest for device_calendar's iOS and macOS
// implementation: one copy of the source for both (pubspec
// `sharedDarwinSource: true`, hence the darwin/ directory). The
// CocoaPods podspec (../device_calendar.podspec) compiles the same sources, so
// the plugin builds whether or not the app has SPM enabled. Layout and the
// FlutterFramework dependency follow Flutter's plugin_swift_package_manager
// plugin_darwin_spm template; the platform minimums match the podspec's
// deployment targets. macOS starts at 14, where requestFullAccessToEvents and
// EKAuthorizationStatus.fullAccess arrive. EventKitUI is iOS only.

import PackageDescription

let package = Package(
    name: "device_calendar",
    platforms: [
        .iOS("13.0"),
        .macOS("14.0")
    ],
    products: [
        .library(name: "device-calendar", targets: ["device_calendar"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "device_calendar",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ],
            linkerSettings: [
                .linkedFramework("EventKit"),
                .linkedFramework("EventKitUI", .when(platforms: [.iOS]))
            ]
        )
    ]
)
