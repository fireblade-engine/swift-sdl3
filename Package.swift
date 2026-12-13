// swift-tools-version: 6.2
import PackageDescription

// BEGIN BINARIES (written by the shared-actions manifest writer; empty on main, filled at release tags)
#if os(macOS)
let binaries: [Target] = [
    .binaryTarget(name: "CSDL_Apple", url: "https://github.com/fireblade-engine/swift-sdl3/releases/download/3.4.2000/CSDL_Apple.artifactbundle.zip", checksum: "87882b7955e85e4ab11d60924a02778e399b3b87de3a2497913d1be61ddebb07"),
]
#elseif os(Linux)
let binaries: [Target] = [
    .binaryTarget(name: "CSDL_Linux", url: "https://github.com/fireblade-engine/swift-sdl3/releases/download/3.4.2000/CSDL_Linux.artifactbundle.zip", checksum: "661722e3d00eb2c932f1e945547474fcab45464be255c7dd3606d98a5d27b0dc"),
]
#elseif os(Windows)
let binaries: [Target] = [
    .binaryTarget(name: "CSDL_Windows", url: "https://github.com/fireblade-engine/swift-sdl3/releases/download/3.4.2000/CSDL_Windows.artifactbundle.zip", checksum: "e4ced1accf9157001353b808c740f9ed5e15e67d40e795ee05f97dfafaca5179"),
]
#else
let binaries: [Target] = []
#endif
// END BINARIES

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
    platforms: [.macOS(.v15), .iOS(.v18), .tvOS(.v26), .visionOS(.v26)],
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
