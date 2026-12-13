//
// SDLDialogTests.swift
// Fireblade Engine
//
// Copyright © 2018-2026 Fireblade Team. All rights reserved.
// Licensed under GNU General Public License v3.0. See LICENSE file for details.

import Foundation
@testable import SDL
import Testing

@Suite("SDL Dialog Extension Tests")
@MainActor
struct SDLDialogTests {
    @Test
    func testSDLDialogFilterInitialization() {
        let filter = SDLDialogFilter(name: "Fireblade Project", pattern: "frbproj")
        #expect(filter.name == "Fireblade Project")
        #expect(filter.pattern == "frbproj")
    }

    @Test
    func testSDLDialogHandlerBoxCFilterConversion() {
        let filters = [
            SDLDialogFilter(name: "Project Files", pattern: "frbproj"),
            SDLDialogFilter(name: "All Files", pattern: "*")
        ]
        let defaultLocation = "/tmp/test"
        final class ExecutionState: @unchecked Sendable {
            var executed = false
        }
        let state = ExecutionState()

        let box = SDLDialogHandlerBox(
            filters: filters,
            defaultLocation: defaultLocation
        ) { _ in
            state.executed = true
        }

        #expect(box.cFilters.count == 2)
        #expect(box.defaultLocationCStr != nil)
        if let defaultLoc = box.defaultLocationCStr {
            #expect(String(cString: defaultLoc) == "/tmp/test")
        }

        box.completion([])
        #expect(state.executed)
    }
}
