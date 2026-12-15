# swift-sdl3

[![license](https://img.shields.io/badge/license-MIT-brightgreen.svg)](LICENSE)
[![release](https://img.shields.io/github/v/release/fireblade-engine/swift-sdl3)](https://github.com/fireblade-engine/swift-sdl3/releases/latest)
[![build](https://github.com/fireblade-engine/swift-sdl3/actions/workflows/dependency.yml/badge.svg?branch=main)](https://github.com/fireblade-engine/swift-sdl3/actions/workflows/dependency.yml)

[SDL](https://github.com/libsdl-org/SDL), the Simple DirectMedia Layer for windows, input, audio, and graphics in C, as a Swift package with prebuilt static libraries. Developed and maintained as part of the [Fireblade Game Engine project](https://github.com/fireblade-engine).

---

## Installation

swift-sdl3 requires Swift 6.2 or later and Swift Package Manager (SPM). It supports macOS, iOS, tvOS, and visionOS (arm64), Linux (x86_64), and Windows (x86_64).

SDL is built as a static library with SDL's own CMake on every platform family, so no SDL3.dll or SDL3.framework has to sit next to an application. Backends SDL loads at run time on Linux (X11, Wayland, ALSA, PulseAudio, PipeWire) need only their headers at build time.

Add it to your `Package.swift`:

```swift
// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "MyGame",
    platforms: [.macOS(.v15)],
    dependencies: [
        .package(url: "https://github.com/fireblade-engine/swift-sdl3.git", from: "3.4.0")
    ],
    targets: [
        .executableTarget(
            name: "MyGame",
            dependencies: [.product(name: "SDL", package: "swift-sdl3")])
    ]
)
```

> [!IMPORTANT]
> Depend on a release, not on `main`: the prebuilt libraries are attached to releases only.

---

## Quickstart

The `SDL` module exposes the C API of SDL3 unchanged, plus the `SDL_WINDOW_*` flags as Swift constants and a file dialog helper (`SDLDialog`):

```swift
import SDL

func sdlVersion() -> String {
    let version = Int(SDL_GetVersion())
    return "\(version / 1_000_000).\(version / 1_000 % 1_000).\(version % 1_000)"
}
```

The full API is documented on the [SDL wiki](https://wiki.libsdl.org/SDL3/FrontPage).

---

## Versioning

Versions follow upstream: MAJOR.MINOR is the SDL version, and PATCH is the upstream patch × 100 plus the revision of this package. Each release names the exact upstream tag.

---

## Contributing

This project is maintained by [Christian Treffs](https://github.com/ctreffs). Report problems with the library itself [upstream](https://github.com/libsdl-org/SDL/issues), and problems with this package [here](https://github.com/fireblade-engine/swift-sdl3/issues).

How to build, test, update, and release it: [dependency repo guide](https://github.com/fireblade-engine/shared-actions/blob/main/docs/dependency-repos.md).

---

## License

The code in this repository is licensed under the MIT License. See [LICENSE](LICENSE) for details.

The packaged library keeps its own license, which your product must also follow: SDL, zlib License, [LICENSES/SDL.txt](LICENSES/SDL.txt).
