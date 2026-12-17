// swift-tools-version: 6.2
import PackageDescription

// BEGIN BINARIES (written by the shared-actions manifest writer; empty on main, filled at release tags)
#if os(macOS)
let binaries: [Target] = [
    .binaryTarget(name: "CSDL_Apple", url: "https://github.com/fireblade-engine/swift-sdl3/releases/download/3.4.2202/CSDL_Apple.artifactbundle.zip", checksum: "85b86260c78294dc3fe484f94825a36f78ed6e9982ddfff80a7f72b00a92abbd"),
]
#elseif os(Linux)
let binaries: [Target] = [
    .binaryTarget(name: "CSDL_Linux", url: "https://github.com/fireblade-engine/swift-sdl3/releases/download/3.4.2202/CSDL_Linux.artifactbundle.zip", checksum: "bf7c56069b68e93927d8253a1cc3b252626460554d9a51d7abd5d6410ee980f9"),
]
#elseif os(Windows)
let binaries: [Target] = [
    .binaryTarget(name: "CSDL_Windows", url: "https://github.com/fireblade-engine/swift-sdl3/releases/download/3.4.2202/CSDL_Windows.artifactbundle.zip", checksum: "cc46807ac19f46ac2c29988f1dcdfdfc2e6de2937958d7b9296211a806dae430"),
]
#else
let binaries: [Target] = []
#endif
// END BINARIES

// BEGIN PLATFORMS (written by the shared-actions manifest writer from its platforms.json; empty on main)
let platforms: [SupportedPlatform] = [.macOS("15.0"), .iOS("18.0"), .tvOS("26.0"), .visionOS("26.0")]
// END PLATFORMS

let cSettingsSDL: [CSetting] = [
    .define("SDL_MAIN_HANDLED"),
    .define("SDL_MAIN_USE_CALLBACKS")
]

// SDL is a static library: everything it links against comes in through the consumer.
let apple: [Platform] = [.macOS, .iOS, .tvOS, .visionOS]
let systemLibraries: [LinkerSetting] = [
    .linkedFramework("AVFoundation", .when(platforms: apple)),
    .linkedFramework("AudioToolbox", .when(platforms: apple)),
    .linkedFramework("CoreAudio", .when(platforms: apple)),
    .linkedFramework("CoreFoundation", .when(platforms: apple)),
    .linkedFramework("CoreGraphics", .when(platforms: apple)),
    .linkedFramework("CoreHaptics", .when(platforms: apple)),
    .linkedFramework("CoreMedia", .when(platforms: apple)),
    .linkedFramework("CoreVideo", .when(platforms: apple)),
    .linkedFramework("Foundation", .when(platforms: apple)),
    .linkedFramework("GameController", .when(platforms: apple)),
    .linkedFramework("Metal", .when(platforms: apple)),
    .linkedFramework("QuartzCore", .when(platforms: apple)),
    .linkedFramework("UniformTypeIdentifiers", .when(platforms: apple)),
    .linkedFramework("AppKit", .when(platforms: [.macOS])),
    .linkedFramework("Carbon", .when(platforms: [.macOS])),
    .linkedFramework("ForceFeedback", .when(platforms: [.macOS])),
    .linkedFramework("IOKit", .when(platforms: [.macOS])),
    .linkedFramework("UIKit", .when(platforms: [.iOS, .tvOS, .visionOS])),
    .linkedFramework("CoreMotion", .when(platforms: [.iOS, .visionOS])),
    .linkedFramework("CoreBluetooth", .when(platforms: [.iOS, .tvOS, .visionOS])),
    .linkedFramework("OpenGLES", .when(platforms: [.iOS, .tvOS])),
    .linkedLibrary("iconv", .when(platforms: apple)),
    .linkedLibrary("dl", .when(platforms: [.linux])),
    .linkedLibrary("pthread", .when(platforms: [.linux])),
    .linkedLibrary("m", .when(platforms: [.linux])),
    .linkedLibrary("setupapi", .when(platforms: [.windows])),
    .linkedLibrary("winmm", .when(platforms: [.windows])),
    .linkedLibrary("imm32", .when(platforms: [.windows])),
    .linkedLibrary("version", .when(platforms: [.windows])),
    .linkedLibrary("ole32", .when(platforms: [.windows])),
    .linkedLibrary("oleaut32", .when(platforms: [.windows])),
    .linkedLibrary("gdi32", .when(platforms: [.windows])),
    .linkedLibrary("user32", .when(platforms: [.windows])),
    .linkedLibrary("advapi32", .when(platforms: [.windows])),
    .linkedLibrary("shell32", .when(platforms: [.windows])),
    .linkedLibrary("cfgmgr32", .when(platforms: [.windows]))
]

let package = Package(
    name: "swift-sdl3",
    platforms: platforms.isEmpty ? nil : platforms, // SwiftPM rejects an empty list
    products: [.library(name: "SDL", targets: ["SDL"])],
    targets: binaries + [
        .target(
            name: "SDL",
            dependencies: binaries.map { .target(name: $0.name) },
            cSettings: cSettingsSDL,
            linkerSettings: systemLibraries
        ),
        .testTarget(name: "SDLTests", dependencies: ["SDL"], cSettings: cSettingsSDL, linkerSettings: systemLibraries)
    ]
)
