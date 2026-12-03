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

/// Workouts whose routes are too small to be seen at the current zoom level, grouped by where they took place.
struct RouteCluster: Identifiable, Sendable {

    struct ID: Hashable, Sendable {
        let x: Int
        let y: Int
    }

    let id: ID
    /// The number of workouts in the cluster.
    let count: Int
    /// The average centre of the routes in the cluster.
    let center: MKMapPoint
    /// The area covered by all routes in the cluster.
    let rect: MKMapRect
    /// The most common sport in the cluster.
    let type: WorkoutType

    var coordinate: CLLocationCoordinate2D { center.coordinate }
}

/// Decides which routes are drawn as lines and which are combined into ``RouteCluster`` bubbles for the current zoom level.
struct RoutesMapLayout: Sendable {

    /// Routes smaller than this many points on screen are shown in a cluster instead of being drawn.
    static let minimumRouteSize: Double = 16
    /// Clusters closer than this many points on screen are combined.
    static let clusterSpacing: Double = 56

    private(set) var routes: [WorkoutRouteOverview]
    private(set) var clusters: [RouteCluster]

    /// - parameter mapPointsPerPoint: The number of map points per point on screen. Without it, all routes are drawn.
    /// - parameter selectedID: The route of this workout is always drawn.
    init(overviews: [WorkoutRouteOverview], mapPointsPerPoint: Double?, keeping selectedID: WorkoutRouteOverview.ID?) {
        guard let mapPointsPerPoint, mapPointsPerPoint > 0 else {
            self.routes = overviews
            self.clusters = []
            return
        }
        let minimumSize = Self.minimumRouteSize * mapPointsPerPoint
        let spacing = Self.clusterSpacing * mapPointsPerPoint

        var routes: [WorkoutRouteOverview] = []
        var cells: [RouteCluster.ID: [WorkoutRouteOverview]] = [:]
        for overview in overviews {
            let rect = overview.boundingRect
            if overview.id == selectedID || max(rect.width, rect.height) >= minimumSize {
                routes.append(overview)
            } else {
                let id = RouteCluster.ID(x: Int((rect.midX / spacing).rounded(.down)), y: Int((rect.midY / spacing).rounded(.down)))
                cells[id, default: []].append(overview)
            }
        }
        self.routes = routes
        self.clusters = Self.merge(cells, closerThan: spacing)
    }

    /// Combines neighbouring grid cells whose centres are closer than `spacing`, so a group of workouts on a cell border
    /// shows as one bubble instead of two touching ones.
    private static func merge(_ cells: [RouteCluster.ID: [WorkoutRouteOverview]], closerThan spacing: Double) -> [RouteCluster] {
        typealias Group = (id: RouteCluster.ID, members: [WorkoutRouteOverview], center: MKMapPoint)
        // Larger groups first, so smaller ones are absorbed into them.
        let groups: [Group] = cells.map { (id: RouteCluster.ID, members: [WorkoutRouteOverview]) -> Group in
            (id: id, members: members, center: center(of: members))
        }
        let pending = groups.sorted { (lhs: Group, rhs: Group) -> Bool in
            if lhs.members.count != rhs.members.count { return lhs.members.count > rhs.members.count }
            return lhs.id.x != rhs.id.x ? lhs.id.x < rhs.id.x : lhs.id.y < rhs.id.y
        }
        var merged: [Group] = []
        var mergedIndexByCell: [RouteCluster.ID: Int] = [:]
        for group in pending {
            var neighbourIndices: [Int] = []
            for dx in -1...1 {
                for dy in -1...1 {
                    if let index = mergedIndexByCell[RouteCluster.ID(x: group.id.x + dx, y: group.id.y + dy)] {
                        neighbourIndices.append(index)
                    }
                }
            }
            if let index = neighbourIndices.first(where: { distance(merged[$0].center, group.center) < spacing }) {
                merged[index].members += group.members
                merged[index].center = center(of: merged[index].members)
                mergedIndexByCell[group.id] = index
            } else {
                mergedIndexByCell[group.id] = merged.count
                merged.append(group)
            }
        }
        return merged.map { group in
            var typeCounts: [WorkoutType: Int] = [:]
            for member in group.members {
                typeCounts[member.type, default: 0] += 1
            }
            let type = typeCounts.max { (lhs, rhs) -> Bool in
                lhs.value != rhs.value ? lhs.value < rhs.value : lhs.key.rawValue > rhs.key.rawValue
            }?.key ?? .running
            return RouteCluster(
                id: group.id,
                count: group.members.count,
                center: group.center,
                rect: group.members.map(\.boundingRect).reduce(MKMapRect.null) { $0.union($1) },
                type: type
            )
        }
    }

    /// - returns: The distance in map points, unlike `MKMapPoint.distance(to:)` which returns meters.
    private static func distance(_ a: MKMapPoint, _ b: MKMapPoint) -> Double {
        hypot(a.x - b.x, a.y - b.y)
    }
    
    private static func center(of overviews: [WorkoutRouteOverview]) -> MKMapPoint {
        let count = Double(max(overviews.count, 1))
        return MKMapPoint(
            x: overviews.reduce(0) { $0 + $1.boundingRect.midX } / count,
            y: overviews.reduce(0) { $0 + $1.boundingRect.midY } / count
        )
    }
}
