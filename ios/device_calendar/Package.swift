// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.
//
// Swift Package Manager manifest for device_calendar's iOS implementation. The
// CocoaPods podspec (../device_calendar.podspec) compiles the same sources, so
// the plugin builds whether or not the app has SPM enabled. Layout and the
// FlutterFramework dependency follow Flutter's plugin_swift_package_manager
// template; the platform minimum matches the podspec's deployment target.

import PackageDescription

let package = Package(
    name: "device_calendar",
    platforms: [
        .iOS("13.0")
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
                .linkedFramework("EventKitUI")
            ]
        )
    ]
)
