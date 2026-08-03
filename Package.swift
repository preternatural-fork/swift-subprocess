// swift-tools-version: 6.1
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let systemDependency: Package.Dependency
#if compiler(>=6.3.2)
systemDependency = .package(
    url: "https://github.com/swift-precompiled/swift-system.git",
    from: "1.5.0"
)
#else
systemDependency = .package(
    url: "https://github.com/apple/swift-system",
    from: "1.5.0"
)
#endif

var dep: [Package.Dependency] = [
    systemDependency
]
#if !os(Windows)
dep.append(
    .package(
        url: "https://github.com/apple/swift-docc-plugin",
        from: "1.4.5"
    ),
)
#endif

// Enable SubprocessFoundation by default
var defaultTraits: Set<String> = ["SubprocessFoundation"]

#if compiler(>=6.2)
// Keep SubprocessSpan opt-in until the Xcode 26/macOS Sequoia runtime crash is resolved.
// defaultTraits.insert("SubprocessSpan")
#endif

let packageSwiftSettings: [SwiftSetting] = [
    .define("SUBPROCESS_ASYNCIO_DISPATCH", .when(platforms: [.macOS, .custom("freebsd"), .openbsd]))
]

let package = Package(
    name: "Subprocess",
    platforms: [.macOS(.v13), .iOS("99.0")],
    products: [
        .library(
            name: "Subprocess",
            targets: ["Subprocess"]
        )
    ],
    traits: [
        "SubprocessFoundation",
        "SubprocessSpan",
        .default(
            enabledTraits: defaultTraits
        ),
    ],
    dependencies: dep,
    targets: [
        .target(
            name: "Subprocess",
            dependencies: [
                "_SubprocessCShims",
                .product(name: "SystemPackage", package: "swift-system"),
            ],
            path: "Sources/Subprocess",
            exclude: ["CMakeLists.txt"],
            swiftSettings: [
                .enableExperimentalFeature("StrictConcurrency"),
                .enableExperimentalFeature("NonescapableTypes"),
                .enableExperimentalFeature("LifetimeDependence"),
                .enableExperimentalFeature("Lifetimes"),
                .enableExperimentalFeature("Span"),
            ] + packageSwiftSettings
        ),
        .testTarget(
            name: "SubprocessTests",
            dependencies: [
                "_SubprocessCShims",
                "Subprocess",
                "TestResources",
                .product(name: "SystemPackage", package: "swift-system"),
            ],
            swiftSettings: [
                .enableExperimentalFeature("Span")
            ] + packageSwiftSettings
        ),

        .target(
            name: "TestResources",
            dependencies: [
                .product(name: "SystemPackage", package: "swift-system")
            ],
            path: "Tests/TestResources",
            resources: [
                .copy("Resources")
            ]
        ),

        .target(
            name: "_SubprocessCShims",
            path: "Sources/_SubprocessCShims",
            exclude: ["CMakeLists.txt"]
        ),
    ]
)
