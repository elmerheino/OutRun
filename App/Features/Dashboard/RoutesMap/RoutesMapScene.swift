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
import OutRunCore
import SwiftData
import SwiftUI
import TFRouting

/// Shows the routes of all workouts on one map. Tapping a route shows the core details of its workout in a card at the bottom.
struct RoutesMapScene: View {
    
    /// The distance in points around a tap within which a route is selected.
    private static let tapTolerance: CGFloat = 24
    /// The closest the camera may get to the ground in meters, which allows zooming in to street level. There is no maximum
    /// distance, so the map can be zoomed out to the whole globe.
    private static let minimumCameraDistance: Double = 50
    
    @Environment(\.modelContext) private var modelContext
    @Environment(RouterNode.self) private var node
    @Query private var workouts: [Workout]
    
    @State private var position: MapCameraPosition = .automatic
    @State private var didPositionCamera = false
    @State private var selectedWorkout: Workout?
    
    private let store = WorkoutRouteOverviewStore.shared
    
    var body: some View {
        MapReader { proxy in
            Map(position: $position) {
                RoutesMapContent(overviews: store.overviews, selectedID: selectedWorkout?.id)
                UserAnnotation()
            }
            // Realistic elevation turns the map into a 3D globe when zoomed out far enough.
            .mapStyle(.standard(elevation: .realistic, pointsOfInterest: .excludingAll))
            .mapCameraBounds(MapCameraBounds(minimumDistance: Self.minimumCameraDistance))
            .mapControls {
                MapUserLocationButton()
                MapCompass()
                MapPitchToggle()
                MapScaleView()
            }
            .onTapGesture { location in
                selectRoute(at: location, with: proxy)
            }
        }
        .overlay {
            if store.isLoading, store.overviews.isEmpty {
                ProgressView()
            }
        }
        .overlay(alignment: .bottom) {
            selectedWorkoutCard
        }
        .animation(.default, value: selectedWorkout?.id)
        .navigationTitle("routes_map_title")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackgroundVisibility(.visible, for: .navigationBar)
        .task(id: WorkoutRouteOverviewStore.signature(of: workouts)) {
            store.load(from: modelContext.container, signature: WorkoutRouteOverviewStore.signature(of: workouts))
        }
        .onChange(of: store.overviews.count, initial: true) {
            guard !didPositionCamera, let homeRect = store.homeRect else { return }
            position = .rect(homeRect)
            didPositionCamera = true
        }
    }
    
    @ViewBuilder private var selectedWorkoutCard: some View {
        if let selectedWorkout {
            Button {
                node.route(WorkoutDetailRoute(id: selectedWorkout.id))
            } label: {
                WorkoutCard(workout: selectedWorkout)
            }
            .buttonStyle(.plain)
            .backgroundStyle(Color(.secondarySystemGroupedBackground))
            .shadow(color: .black.opacity(0.2), radius: 12, y: 4)
            .padding(.regular)
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }
    
    init() {
        var descriptor = FetchDescriptor<Workout>(predicate: #Predicate<Workout> { $0.endDate != nil })
        descriptor.propertiesToFetch = [\.id, \.lastEditDate]
        _workouts = Query(descriptor)
    }
    
    // MARK: Selection
    
    /// Selects the route closest to the tapped location if it lies within ``tapTolerance``, otherwise clears the selection.
    private func selectRoute(at location: CGPoint, with proxy: MapProxy) {
        guard let coordinate = proxy.convert(location, from: .local),
              let toleranceCoordinate = proxy.convert(CGPoint(x: location.x + Self.tapTolerance, y: location.y), from: .local)
        else { return }
        let tapPoint = MKMapPoint(coordinate)
        let tolerance = tapPoint.distance(to: MKMapPoint(toleranceCoordinate)) * MKMapPointsPerMeterAtLatitude(coordinate.latitude)
        var closest: (id: Workout.ID, distance: Double)?
        for overview in store.overviews {
            guard overview.boundingRect.insetBy(dx: -tolerance, dy: -tolerance).contains(tapPoint) else { continue }
            for (start, end) in zip(overview.points, overview.points.dropFirst()) {
                let distance = Self.distance(from: tapPoint, toSegmentFrom: start.mapPoint, to: end.mapPoint)
                if distance <= tolerance, distance < closest?.distance ?? .infinity {
                    closest = (overview.id, distance)
                }
            }
        }
        guard let id = closest?.id else {
            selectedWorkout = nil
            return
        }
        var descriptor = FetchDescriptor<Workout>(predicate: #Predicate { $0.id == id })
        descriptor.fetchLimit = 1
        selectedWorkout = try? modelContext.fetch(descriptor).first
    }
    
    /// - returns: The distance in map points between a point and a line segment.
    private static func distance(from point: MKMapPoint, toSegmentFrom start: MKMapPoint, to end: MKMapPoint) -> Double {
        let dx = end.x - start.x
        let dy = end.y - start.y
        let lengthSquared = dx * dx + dy * dy
        let progress = lengthSquared > 0 ? min(max(((point.x - start.x) * dx + (point.y - start.y) * dy) / lengthSquared, 0), 1) : 0
        return hypot(point.x - (start.x + progress * dx), point.y - (start.y + progress * dy))
    }
}

struct RoutesMapRoute: RouteProtocol {
    
    func content(in context: RouteContext) -> some View {
        RoutesMapScene()
    }
}
