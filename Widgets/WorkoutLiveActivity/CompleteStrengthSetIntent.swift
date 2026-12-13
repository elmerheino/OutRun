//
// joe's workout app, a modified version of OutRun by Tim Fraedrich
// Copyright (C) 2026 Tim Fraedrich
//
// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with this program. If not, see https://www.gnu.org/licenses/.
//

import AppIntents
import Foundation

/// Marks the next set of the strength training workout being recorded as done, from the button in the live activity. As a live activity
/// intent it is performed in the app, which provides the ``handler``; the widget extension only shows the button.
struct CompleteStrengthSetIntent: LiveActivityIntent {

    static let title: LocalizedStringResource = "live_activity_complete_set"
    static let isDiscoverable = false

    /// Marks the next set as done, set by the app when it launches.
    @MainActor static var handler: (@MainActor () async -> Void)?

    init() {}

    @MainActor
    func perform() async throws -> some IntentResult {
        await Self.handler?()
        return .result()
    }
}
