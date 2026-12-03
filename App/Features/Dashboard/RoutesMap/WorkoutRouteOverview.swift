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

/// A point of a route, kept as plain values so routes can be prepared in the background.
struct RoutePoint: Hashable, Sendable {
    
    let latitude: Double
    let longitude: Double
    
    var coordinate: CLLocationCoordinate2D { .init(latitude: latitude, longitude: longitude) }
    var mapPoint: MKMapPoint { .init(coordinate) }
}

/// The route of a workout reduced to what is needed to show many routes on one map.
struct WorkoutRouteOverview: Identifiable, Sendable {
    
    let id: Workout.ID
    let type: WorkoutType
    let startDate: Date
    /// The distance of the workout in metres.
    let distance: Double
    /// The duration of the workout without its pauses.
    let activeDuration: TimeInterval
    /// The route thinned out to points at least a few metres apart.
    let points: [RoutePoint]
    /// The bounds of the route in map points, as minimum x, minimum y, maximum x and maximum y.
    private let bounds: (minX: Double, minY: Double, maxX: Double, maxY: Double)
    /// The northernmost point of the route, where a callout above the route is attached.
    let topPoint: RoutePoint
    
    var coordinates: [CLLocationCoordinate2D] { points.map(\.coordinate) }
    
    var boundingRect: MKMapRect {
        MKMapRect(x: bounds.minX, y: bounds.minY, width: bounds.maxX - bounds.minX, height: bounds.maxY - bounds.minY)
    }
    
    init(id: Workout.ID, type: WorkoutType, startDate: Date, distance: Double, activeDuration: TimeInterval, points: [RoutePoint]) {
        self.id = id
        self.type = type
        self.startDate = startDate
        self.distance = distance
        self.activeDuration = activeDuration
        self.points = points
        self.topPoint = points.max { $0.latitude < $1.latitude } ?? RoutePoint(latitude: 0, longitude: 0)
        let mapPoints = points.map(\.mapPoint)
        self.bounds = (
            minX: mapPoints.map(\.x).min() ?? 0,
            minY: mapPoints.map(\.y).min() ?? 0,
            maxX: mapPoints.map(\.x).max() ?? 0,
            maxY: mapPoints.map(\.y).max() ?? 0
        )
    }
}

/// Loads the routes of all workouts in the background and keeps them, so the routes widget and map share them and only reload once
/// workouts change.
@MainActor
@Observable
final class WorkoutRouteOverviewStore {
    
    static let shared = WorkoutRouteOverviewStore()
    
    /// The distance in metres a point of a route needs to have to the previous one to be kept.
    nonisolated static let minimumPointDistance: CLLocationDistance = 20
    /// The radius in metres around the latest route within which routes count as the usual area of the user.
    nonisolated static let homeRadius: CLLocationDistance = 20_000
    
    private(set) var overviews: [WorkoutRouteOverview] = []
    /// The area of the routes around the most recent route, as an overview of where the user usually works out. Routes far away, e.g.
    /// from a holiday, would otherwise make the map zoom out too far.
    private(set) var homeRect: MKMapRect?
    private(set) var isLoading = false
    @ObservationIgnored private var loadedSignature: Int?
    @ObservationIgnored private var loadTask: Task<Void, Never>?
    
    private static func calculateHomeRect(of overviews: [WorkoutRouteOverview]) -> MKMapRect? {
        guard let latest = overviews.max(by: { $0.startDate < $1.startDate }), let center = latest.points.first?.mapPoint else { return nil }
        let rect = overviews
            .filter { overview in
                guard let start = overview.points.first?.mapPoint else { return false }
                return start.distance(to: center) <= Self.homeRadius
            }
            .reduce(MKMapRect.null) { $0.union($1.boundingRect) }
        guard !rect.isNull else { return nil }
        let padding = max(rect.width, rect.height) * 0.1
        return rect.insetBy(dx: -padding, dy: -padding)
    }
    
    private init() {}
    
    /// Loads the routes unless they were already loaded for the provided state of the workouts.
    /// - parameter signature: Identifies the state of the workouts, so the routes are reloaded when it changes.
    func load(from container: ModelContainer, signature: Int) {
        guard signature != loadedSignature else { return }
        loadedSignature = signature
        loadTask?.cancel()
        isLoading = true
        loadTask = Task {
            let overviews = await Task.detached(priority: .userInitiated) {
                Self.fetchOverviews(from: container)
            }.value
            guard !Task.isCancelled else { return }
            self.overviews = overviews
            self.homeRect = Self.calculateHomeRect(of: overviews)
            self.isLoading = false
        }
    }
    
    /// - returns: A value identifying the state of the provided workouts, changing when one is added, deleted or edited.
    static func signature(of workouts: [Workout]) -> Int {
        var hasher = Hasher()
        for workout in workouts {
            hasher.combine(workout.id)
            hasher.combine(workout.lastEditDate)
        }
        return hasher.finalize()
    }
    
    // MARK: Loading
    
    private nonisolated static func fetchOverviews(from container: ModelContainer) -> [WorkoutRouteOverview] {
        let context = ModelContext(container)
        var workoutDescriptor = FetchDescriptor<Workout>(
            predicate: #Predicate<Workout> { $0.endDate != nil },
            sortBy: [SortDescriptor(\.startDate, order: .forward)]
        )
        workoutDescriptor.propertiesToFetch = [\.id, \.rawType, \.startDate, \.endDate, \.distance]
        guard let workouts = try? context.fetch(workoutDescriptor) else { return [] }
        var overviews: [WorkoutRouteOverview] = []
        for workout in workouts {
            guard !Task.isCancelled else { return [] }
            let id = workout.id
            var sampleDescriptor = FetchDescriptor<WorkoutRouteDataSample>(
                predicate: #Predicate { $0.workout?.id == id },
                sortBy: [SortDescriptor(\.timestamp, order: .forward)]
            )
            sampleDescriptor.propertiesToFetch = [\.timestamp, \.latitude, \.longitude]
            guard let samples = try? context.fetch(sampleDescriptor), samples.count > 1 else { continue }
            let points = thinned(samples.map { RoutePoint(latitude: $0.latitude, longitude: $0.longitude) })
            guard points.count > 1 else { continue }
            let pausedDuration = workout.pauses.reduce(0) { $0 + $1.endDate.timeIntervalSince($1.startDate) }
            let activeDuration = max((workout.endDate ?? workout.startDate).timeIntervalSince(workout.startDate) - pausedDuration, 0)
            overviews.append(.init(
                id: id,
                type: workout.type,
                startDate: workout.startDate,
                distance: workout.distance,
                activeDuration: activeDuration,
                points: points
            ))
        }
        return overviews
    }
    
    /// Keeps only points at least ``minimumPointDistance`` apart, as well as the last point, which keeps the shape of a route while
    /// reducing the number of points drawn considerably.
    nonisolated static func thinned(_ points: [RoutePoint]) -> [RoutePoint] {
        guard var lastKept = points.first else { return [] }
        var result = [lastKept]
        for point in points.dropFirst() where point.mapPoint.distance(to: lastKept.mapPoint) >= minimumPointDistance {
            result.append(point)
            lastKept = point
        }
        if let last = points.last, last != lastKept {
            result.append(last)
        }
        return result
    }
}
