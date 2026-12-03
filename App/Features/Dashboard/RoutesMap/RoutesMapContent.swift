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
import SwiftUI

/// The routes of many workouts drawn on a map in the colours of their sports, with an optionally highlighted route on top.
struct RoutesMapContent: MapContent {
    
    let overviews: [WorkoutRouteOverview]
    var selectedID: WorkoutRouteOverview.ID? = nil
    var lineWidth: CGFloat = 3
    
    var body: some MapContent {
        ForEach(overviews.filter { $0.id != selectedID }) { overview in
            MapPolyline(coordinates: overview.coordinates)
                .stroke(overview.type.color.opacity(selectedID == nil ? 0.8 : 0.4), lineWidth: lineWidth)
        }
        if let selected = overviews.first(where: { $0.id == selectedID }) {
            MapPolyline(coordinates: selected.coordinates)
                .stroke(.white, lineWidth: lineWidth * 3)
            MapPolyline(coordinates: selected.coordinates)
                .stroke(selected.type.color, lineWidth: lineWidth * 2)
        }
    }
}
