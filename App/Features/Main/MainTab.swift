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

import SwiftUI
import TFRouting

/// The tabs of the main scene, each hosted in a branch of the root router node.
enum MainTab: RouteProtocol, CaseIterable {
    
    case workouts
    case dashboard
    
    var defaultPresentation: RoutePresentation { .selection }
    
    var titleKey: LocalizedStringKey {
        switch self {
        case .workouts: "workouts"
        case .dashboard: "dashboard"
        }
    }
    
    var systemImage: String {
        switch self {
        case .workouts: "list.bullet.rectangle.portrait"
        case .dashboard: "square.grid.2x2"
        }
    }
    
    func content(in context: RouteContext) -> some View {
        switch self {
        case .workouts: WorkoutsTabScene()
        case .dashboard: DashboardScene()
        }
    }
    
    func scope() -> (any RoutingScope)? {
        MainTabRoutingScope(tab: self)
    }
}

/// Pushes the routes belonging to a tab onto its navigation stack and passes everything else on to ``MainRoutingScope``, so routes
/// shared by all tabs are presented the same way from each of them.
struct MainTabRoutingScope: RoutingScope {
    
    let tab: MainTab
    
    func decide(_ route: any RouteProtocol, in node: RouterNodeSnapshot) -> RoutingDecision {
        switch (tab, route) {
        case (.dashboard, is DistanceCalendarRoute),
            (.dashboard, is RoutesMapRoute),
            (.dashboard, is TrainingLoadRoute),
            (.dashboard, is WorkoutSelectionRoute):
                .present(.push)
        default:
                .pass
        }
    }
}
