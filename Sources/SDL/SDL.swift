//
// SDL.swift
// Fireblade Engine
//
// Copyright © 2018-2025 Fireblade Team. All rights reserved.
// Licensed under GNU General Public License v3.0. See LICENSE file for details.

#if canImport(CSDL)
@_exported import CSDL
#elseif canImport(CSDL3)
@_exported import CSDL3
#else
#error("SDL not supported")
#endif

// MARK: - SDL_WindowFlags

public let SDL_WINDOW_FULLSCREEN = UInt64(0x0000_0000_0000_0001) /** < window is in fullscreen mode */
public let SDL_WINDOW_OPENGL = UInt64(0x0000_0000_0000_0002) /** < window usable with OpenGL context */
public let SDL_WINDOW_OCCLUDED = UInt64(0x0000_0000_0000_0004) /** < window is occluded */
public let SDL_WINDOW_HIDDEN = UInt64(0x0000_0000_0000_0008) /** < window is neither mapped onto the desktop nor shown in the taskbar/dock/window list; SDL_ShowWindow() is required for it to become visible */
public let SDL_WINDOW_BORDERLESS = UInt64(0x0000_0000_0000_0010) /** < no window decoration */
public let SDL_WINDOW_RESIZABLE = UInt64(0x0000_0000_0000_0020) /** < window can be resized */
public let SDL_WINDOW_MINIMIZED = UInt64(0x0000_0000_0000_0040) /** < window is minimized */
public let SDL_WINDOW_MAXIMIZED = UInt64(0x0000_0000_0000_0080) /** < window is maximized */
public let SDL_WINDOW_MOUSE_GRABBED = UInt64(0x0000_0000_0000_0100) /** < window has grabbed mouse input */
public let SDL_WINDOW_INPUT_FOCUS = UInt64(0x0000_0000_0000_0200) /** < window has input focus */
public let SDL_WINDOW_MOUSE_FOCUS = UInt64(0x0000_0000_0000_0400) /** < window has mouse focus */
public let SDL_WINDOW_EXTERNAL = UInt64(0x0000_0000_0000_0800) /** < window not created by SDL */
public let SDL_WINDOW_MODAL = UInt64(0x0000_0000_0000_1000) /** < window is modal */
public let SDL_WINDOW_HIGH_PIXEL_DENSITY = UInt64(0x0000_0000_0000_2000) /** < window uses high pixel density back buffer if possible */
public let SDL_WINDOW_MOUSE_CAPTURE = UInt64(0x0000_0000_0000_4000) /** < window has mouse captured (unrelated to MOUSE_GRABBED) */
public let SDL_WINDOW_MOUSE_RELATIVE_MODE = UInt64(0x0000_0000_0000_8000) /** < window has relative mode enabled */
public let SDL_WINDOW_ALWAYS_ON_TOP = UInt64(0x0000_0000_0001_0000) /** < window should always be above others */
public let SDL_WINDOW_UTILITY = UInt64(0x0000_0000_0002_0000) /** < window should be treated as a utility window, not showing in the task bar and window list */
public let SDL_WINDOW_TOOLTIP = UInt64(0x0000_0000_0004_0000) /** < window should be treated as a tooltip and does not get mouse or keyboard focus, requires a parent window */
public let SDL_WINDOW_POPUP_MENU = UInt64(0x0000_0000_0008_0000) /** < window should be treated as a popup menu, requires a parent window */
public let SDL_WINDOW_KEYBOARD_GRABBED = UInt64(0x0000_0000_0010_0000) /** < window has grabbed keyboard input */
public let SDL_WINDOW_VULKAN = UInt64(0x0000_0000_1000_0000) /** < window usable for Vulkan surface */
public let SDL_WINDOW_METAL = UInt64(0x0000_0000_2000_0000) /** < window usable for Metal view */
public let SDL_WINDOW_TRANSPARENT = UInt64(0x0000_0000_4000_0000) /** < window with transparent buffer */
public let SDL_WINDOW_NOT_FOCUSABLE = UInt64(0x0000_0000_8000_0000) /** < window should not be focusable */

// MARK: - SDLEventType

extension SDL_EventType {
    public init<I>(_ rawValue: I) where I: FixedWidthInteger {
        self.init(rawValue: unsafeBitCast(rawValue, to: RawValue.self))
    }
}
