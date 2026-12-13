//
// SDLTests.swift
// Fireblade Engine
//
// Copyright © 2018-2025 Fireblade Team. All rights reserved.
// Licensed under GNU General Public License v3.0. See LICENSE file for details.

@testable import SDL
import Testing

@Test func testVersion() {
    #expect(SDL_MAJOR_VERSION == 3)
    // The linked library matches the headers it was compiled against (SDL_VERSIONNUM: major * 1000000 + minor * 1000 + micro),
    // so vendor updates need no test change.
    let compiledVersion = SDL_MAJOR_VERSION * 1_000_000 + SDL_MINOR_VERSION * 1000 + SDL_MICRO_VERSION
    #expect(SDL_GetVersion() == compiledVersion)
}

/// Only macOS runs a window server and audio for test processes; iOS, tvOS and visionOS test bundles have no running app,
/// and CI runs Linux and Windows headless.
private let subsystemsAvailable: Bool = {
    #if os(macOS)
    true
    #else
    false
    #endif
}()

@Test(.enabled(if: subsystemsAvailable, "SDL subsystems need a window server and an app; only macOS test processes have both"))
@MainActor
func testPlatformInitialization() {
    let subSystems: [SDL_InitFlags] = [
        SDL_INIT_AUDIO,
        SDL_INIT_VIDEO,
        SDL_INIT_JOYSTICK,
        SDL_INIT_HAPTIC,
        SDL_INIT_GAMEPAD,
        SDL_INIT_EVENTS,
        SDL_INIT_SENSOR,
        SDL_INIT_CAMERA
    ]

    for subSystem in subSystems {
        #expect(SDL_InitSubSystem(subSystem), "Failed to initialize SDL subsystem: \(subSystem) - \(String(cString: SDL_GetError()))")
    }

    SDL_Quit()
}

#if SDL_MAIN_NEEDED
@_cdecl("SDL_main")
func SDL_main_dummy(
    _ argc: Int32,
    _ argv: UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>!
) -> Int32 {
    // needs to be defined to make the linker happy
    -1
}

@MainActor
@Test func test_SDL_MAIN_NEEDED() throws {
    _ = SDL_main_func.self
    _ = SDL_main.self
    _ = SDL_EnterAppMainCallbacks.self
    _ = SDL_AppInit_func.self
    _ = SDL_AppIterate_func.self
    _ = SDL_AppEvent_func.self
    _ = SDL_AppQuit_func.self
}
#endif

@_cdecl("SDL_AppInit")
func SDK_AppInit_dummy(
    _ appstate: UnsafeMutablePointer<UnsafeMutableRawPointer?>?,
    _ argc: Int32,
    _ argv: UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>?
) -> SDL_AppResult {
    SDL_APP_SUCCESS
}

@_cdecl("SDL_AppIterate")
func SDL_AppIterate_dummy(
    _ appstate: UnsafeMutablePointer<UnsafeMutableRawPointer?>?
) -> SDL_AppResult {
    SDL_APP_SUCCESS
}

@_cdecl("SDL_AppEvent")
func SDL_AppEvent_dummy(
    _ appstate: UnsafeMutablePointer<UnsafeMutableRawPointer?>?,
    _ event: UnsafeMutablePointer<SDL_Event>?
) -> SDL_AppResult {
    SDL_APP_SUCCESS
}

@_cdecl("SDL_AppQuit")
func SDL_AppQuit_dummy(
    _ appstate: UnsafeMutablePointer<UnsafeMutableRawPointer?>?
) {}

@MainActor
@Test func test_SDL_MAIN_USE_CALLBACKS() throws {
    _ = SDL_AppInit_func.self
    _ = SDL_AppIterate_func.self
    _ = SDL_AppEvent_func.self
    _ = SDL_AppQuit_func.self
    _ = SDL_MainThreadCallback.self
}
