//
// OutRun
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


import JoesWorkoutAppCore
import SwiftUI
import TFRouting

/// A tab with widgets summarising the workouts.
struct DashboardScene: View {
    
    @Environment(\.calendar) private var calendar
    @Environment(RouterNode.self) private var node
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: .regular) {
                if let year = calendar.dateInterval(of: .year, for: .now) {
                    YearDistanceWidget(year: year, action: showDistanceCalendar)
                }
                TrainingLoadWidget(action: showTrainingLoad)
                RoutesMapWidget(action: showRoutesMap)
            }
            .padding(.horizontal, .regular)
            .padding(.vertical, .regular)
        }
        .backgroundStyle(Color(.secondarySystemGroupedBackground))
        .background(Color(.systemGroupedBackground))
        .recordingBubble()
        .navigationTitle("dashboard")
        .navigationBarTitleDisplayMode(.large)
    }
    
    private func showDistanceCalendar() {
        node.route(DistanceCalendarRoute())
    }
    
    private func showTrainingLoad() {
        node.route(TrainingLoadRoute())
    }
    
    private func showRoutesMap() {
        node.route(RoutesMapRoute())
    }
}

struct DistanceCalendarRoute: RouteProtocol {
    
    func content(in context: RouteContext) -> some View {
        DistanceCalendarScene()
    }
}
