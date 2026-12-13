//
// SDL+Dialog.swift
// Fireblade Engine
//
// Copyright © 2018-2026 Fireblade Team. All rights reserved.
// Licensed under GNU General Public License v3.0. See LICENSE file for details.

import Foundation

public struct SDLDialogFilter: Sendable {
    public var name: String
    public var pattern: String

    public init(name: String, pattern: String) {
        self.name = name
        self.pattern = pattern
    }
}

public final class SDLDialogHandlerBox: @unchecked Sendable {
    public let completion: @Sendable ([URL]) -> Void
    var filterNames: [UnsafeMutablePointer<CChar>] = []
    var filterPatterns: [UnsafeMutablePointer<CChar>] = []
    public private(set) var cFilters: [SDL_DialogFileFilter] = []
    public private(set) var defaultLocationCStr: UnsafeMutablePointer<CChar>?

    public init(
        filters: [SDLDialogFilter],
        defaultLocation: String?,
        completion: @escaping @Sendable ([URL]) -> Void
    ) {
        self.completion = completion
        for filter in filters {
            guard let namePtr = SDL_strdup(filter.name),
                  let patternPtr = SDL_strdup(filter.pattern) else {
                continue
            }
            filterNames.append(namePtr)
            filterPatterns.append(patternPtr)
            cFilters.append(SDL_DialogFileFilter(name: namePtr, pattern: patternPtr))
        }
        if let defaultLocation {
            defaultLocationCStr = SDL_strdup(defaultLocation)
        }
    }

    deinit {
        for ptr in filterNames { SDL_free(ptr) }
        for ptr in filterPatterns { SDL_free(ptr) }
        if let defaultLocationCStr { SDL_free(defaultLocationCStr) }
    }
}

public enum SDLDialog {
    public static func showOpenFileDialog(
        window: OpaquePointer? = nil,
        filters: [SDLDialogFilter] = [],
        defaultLocation: String? = nil,
        allowMany: Bool = false,
        completion: @escaping @Sendable ([URL]) -> Void
    ) {
        let box = SDLDialogHandlerBox(
            filters: filters,
            defaultLocation: defaultLocation,
            completion: completion
        )
        let userdata = Unmanaged.passRetained(box).toOpaque()

        let callback: SDL_DialogFileCallback = { userdata, filelist, _ in
            guard let userdata else { return }
            let box = Unmanaged<SDLDialogHandlerBox>.fromOpaque(userdata).takeRetainedValue()
            var urls: [URL] = []
            if let filelist {
                var current = filelist
                while let pathCStr = current.pointee {
                    let path = String(cString: pathCStr)
                    urls.append(URL(fileURLWithPath: path))
                    current = current.advanced(by: 1)
                }
            }
            box.completion(urls)
        }

        SDL_ShowOpenFileDialog(
            callback,
            userdata,
            window,
            box.cFilters.isEmpty ? nil : box.cFilters,
            Int32(box.cFilters.count),
            box.defaultLocationCStr,
            allowMany
        )
    }

    public static func showSaveFileDialog(
        window: OpaquePointer? = nil,
        filters: [SDLDialogFilter] = [],
        defaultLocation: String? = nil,
        completion: @escaping @Sendable ([URL]) -> Void
    ) {
        let box = SDLDialogHandlerBox(
            filters: filters,
            defaultLocation: defaultLocation,
            completion: completion
        )
        let userdata = Unmanaged.passRetained(box).toOpaque()

        let callback: SDL_DialogFileCallback = { userdata, filelist, _ in
            guard let userdata else { return }
            let box = Unmanaged<SDLDialogHandlerBox>.fromOpaque(userdata).takeRetainedValue()
            var urls: [URL] = []
            if let filelist {
                var current = filelist
                while let pathCStr = current.pointee {
                    let path = String(cString: pathCStr)
                    urls.append(URL(fileURLWithPath: path))
                    current = current.advanced(by: 1)
                }
            }
            box.completion(urls)
        }

        SDL_ShowSaveFileDialog(
            callback,
            userdata,
            window,
            box.cFilters.isEmpty ? nil : box.cFilters,
            Int32(box.cFilters.count),
            box.defaultLocationCStr
        )
    }

    public static func showOpenFolderDialog(
        window: OpaquePointer? = nil,
        defaultLocation: String? = nil,
        allowMany: Bool = false,
        completion: @escaping @Sendable ([URL]) -> Void
    ) {
        let box = SDLDialogHandlerBox(
            filters: [],
            defaultLocation: defaultLocation,
            completion: completion
        )
        let userdata = Unmanaged.passRetained(box).toOpaque()

        let callback: SDL_DialogFileCallback = { userdata, filelist, _ in
            guard let userdata else { return }
            let box = Unmanaged<SDLDialogHandlerBox>.fromOpaque(userdata).takeRetainedValue()
            var urls: [URL] = []
            if let filelist {
                var current = filelist
                while let pathCStr = current.pointee {
                    let path = String(cString: pathCStr)
                    urls.append(URL(fileURLWithPath: path))
                    current = current.advanced(by: 1)
                }
            }
            box.completion(urls)
        }

        SDL_ShowOpenFolderDialog(
            callback,
            userdata,
            window,
            box.defaultLocationCStr,
            allowMany
        )
    }

    public static func showOpenFolderDialog(
        window: OpaquePointer? = nil,
        defaultLocation: String? = nil,
        allowMany: Bool = false
    ) async -> [URL] {
        await withCheckedContinuation { continuation in
            showOpenFolderDialog(
                window: window,
                defaultLocation: defaultLocation,
                allowMany: allowMany
            ) { urls in
                continuation.resume(returning: urls)
            }
        }
    }

    public static func showOpenFileDialog(
        window: OpaquePointer? = nil,
        filters: [SDLDialogFilter] = [],
        defaultLocation: String? = nil,
        allowMany: Bool = false
    ) async -> [URL] {
        await withCheckedContinuation { continuation in
            showOpenFileDialog(
                window: window,
                filters: filters,
                defaultLocation: defaultLocation,
                allowMany: allowMany
            ) { urls in
                continuation.resume(returning: urls)
            }
        }
    }

    public static func showSaveFileDialog(
        window: OpaquePointer? = nil,
        filters: [SDLDialogFilter] = [],
        defaultLocation: String? = nil
    ) async -> [URL] {
        await withCheckedContinuation { continuation in
            showSaveFileDialog(
                window: window,
                filters: filters,
                defaultLocation: defaultLocation
            ) { urls in
                continuation.resume(returning: urls)
            }
        }
    }
}
