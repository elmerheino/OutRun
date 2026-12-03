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


import MapKit
import JoesWorkoutAppCore
import SwiftData
import SwiftUI

/// Shows a preview of the routes of all workouts on a map.
struct RoutesMapWidget: View {
    
    @Environment(\.modelContext) private var modelContext
    @Query private var workouts: [Workout]
    
    private let store = WorkoutRouteOverviewStore.shared
    private let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: .regular) {
                header
                map
                    .frame(height: 200)
                    .clipShape(.rect(cornerRadius: .small))
            }
            .padding(.regular)
            .background()
            .clipShape(.rect(cornerRadius: .regular))
            .contentShape(.rect(cornerRadius: .regular))
        }
        .buttonStyle(.plain)
        .task(id: WorkoutRouteOverviewStore.signature(of: workouts)) {
            store.load(from: modelContext.container, signature: WorkoutRouteOverviewStore.signature(of: workouts))
        }
    }
    
    @ViewBuilder private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: .extraSmall) {
                Text("dashboard_routes_widget_title")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
                Text(store.overviews.count, format: .number)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .monospacedDigit()
                    .contentTransition(.numericText())
            }
            Spacer()
            Image(systemName: "chevron.forward")
                .font(.footnote)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
        }
    }
    
    @ViewBuilder private var map: some View {
        ZStack {
            Rectangle().fill(.quaternary)
            if let homeRect = store.homeRect {
                Map(initialPosition: .rect(homeRect), interactionModes: []) {
                    RoutesMapContent(overviews: store.overviews, lineWidth: 2)
                }
                .mapStyle(.standard(pointsOfInterest: .excludingAll))
                // recreated with the routes, as the initial position is only applied once
                .id(store.overviews.count)
                .allowsHitTesting(false)
            } else if store.isLoading {
                ProgressView()
            } else {
                Text("dashboard_routes_widget_empty")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.regular)
            }
        }
    }
    
    init(action: @escaping () -> Void) {
        self.action = action
        var descriptor = FetchDescriptor<Workout>(predicate: #Predicate<Workout> { $0.endDate != nil })
        descriptor.propertiesToFetch = [\.id, \.lastEditDate]
        _workouts = Query(descriptor)
    }
}
