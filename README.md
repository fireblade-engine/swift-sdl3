# swift-sdl3

[SDL](https://github.com/libsdl-org/SDL) as a Swift package with prebuilt static libraries, for the [Fireblade](https://github.com/fireblade-engine) engine.

```swift
.package(url: "https://github.com/fireblade-engine/swift-sdl3.git", exact: "<version>")
```

Depend on a release: `main` cannot be built as a package, because its prebuilt archives are attached to releases only. Versions follow upstream (MAJOR.MINOR from upstream, PATCH = upstream patch × 100 + revision); each release names the exact upstream tag.

Built to the fireblade-engine dependency repo blueprint; how to update, release and build it locally: [shared-actions/docs/dependency-repos.md](https://github.com/fireblade-engine/shared-actions/blob/main/docs/dependency-repos.md).

SDL is built as a **static** library with SDL's own CMake on every platform family (`Scripts/compile.sh`), so no SDL3.dll or SDL3.framework has to sit next to an application. Backends SDL loads at run time on Linux (X11, Wayland, ALSA, PulseAudio, PipeWire) need only their headers at build time.
