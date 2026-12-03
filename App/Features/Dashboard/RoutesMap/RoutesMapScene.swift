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
import TFRouting

/// Shows the routes of all workouts on one map. Tapping a route shows the core details of its workout in a card at the bottom.
struct RoutesMapScene: View {
    
    /// The distance in points around a tap within which a route is selected.
    private static let tapTolerance: CGFloat = 24
    /// The closest the camera may get to the ground in meters, which allows zooming in to street level. There is no maximum
    /// distance, so the map can be zoomed out to the whole globe.
    private static let minimumCameraDistance: Double = 50
    /// The summary of the workouts in view is shown once the visible area is at most this wide in metres.
    private static let summaryMaximumVisibleWidth: CLLocationDistance = 50_000
    
    @Environment(\.modelContext) private var modelContext
    @Environment(RouterNode.self) private var node
    @Query private var workouts: [Workout]
    
    @State private var position: MapCameraPosition = .automatic
    @State private var didPositionCamera = false
    @State private var selectedWorkout: Workout?
    @State private var mapWidth: CGFloat = 0
    /// The number of map points per point on screen at the end of the last camera change.
    @State private var mapPointsPerPoint: Double?
    /// The visible area and its width in metres at the end of the last camera change.
    @State private var visibleArea: (rect: MKMapRect, width: CLLocationDistance)?
    @State private var isSummaryExpanded = false
    /// The workout currently browsed to in the summary card.
    @State private var scrubbedID: WorkoutRouteOverview.ID?
    
    private let store = WorkoutRouteOverviewStore.shared
    
    var body: some View {
        let currentLayout = layout
        let visibleWorkouts = workoutsInView(of: currentLayout)
        MapReader { proxy in
            Map(position: $position, bounds: MapCameraBounds(minimumDistance: Self.minimumCameraDistance)) {
                RoutesMapContent(overviews: currentLayout.routes, selectedID: highlightedID)
                ForEach(currentLayout.clusters) { cluster in
                    Annotation("", coordinate: cluster.coordinate, anchor: .center) {
                        Button {
                            zoom(to: cluster)
                        } label: {
                            RouteClusterBubble(count: cluster.count, color: cluster.type.color)
                        }
                        .buttonStyle(.plain)
                    }
                    .annotationTitles(.hidden)
                }
                if let scrubbed = visibleWorkouts.first(where: { $0.id == scrubbedID }) {
                    Annotation("", coordinate: scrubbed.topPoint.coordinate, anchor: .bottom) {
                        WorkoutRouteCallout(workout: scrubbed)
                    }
                    .annotationTitles(.hidden)
                }
                UserAnnotation()
            }
            // Realistic elevation turns the map into a 3D globe when zoomed out far enough.
            .mapStyle(.standard(elevation: .realistic, pointsOfInterest: .excludingAll))
            .mapControls {
                MapUserLocationButton()
                MapCompass()
                MapPitchToggle()
                MapScaleView()
            }
            .onTapGesture { location in
                selectRoute(at: location, with: proxy)
            }
            .onMapCameraChange(frequency: .onEnd) { context in
                guard mapWidth > 0 else { return }
                mapPointsPerPoint = context.rect.width / mapWidth
                visibleArea = (context.rect, context.rect.width / MKMapPointsPerMeterAtLatitude(context.region.center.latitude))
            }
        }
        .onGeometryChange(for: CGFloat.self) { proxy in proxy.size.width } action: { mapWidth = $0 }
        .overlay {
            if store.isLoading, store.overviews.isEmpty {
                ProgressView()
            }
        }
        .overlay(alignment: .bottom) {
            if selectedWorkout != nil {
                selectedWorkoutCard
            } else if !visibleWorkouts.isEmpty {
                RoutesMapSummaryCard(
                    workouts: visibleWorkouts,
                    isExpanded: $isSummaryExpanded,
                    scrubbedID: $scrubbedID,
                    select: { select($0) }
                )
                .padding(.regular)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.default, value: selectedWorkout?.id)
        .animation(.default, value: visibleWorkouts.isEmpty)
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
    
    // MARK: Clusters
    
    /// The workout whose route is highlighted: the one browsed to in the summary, otherwise the selected one.
    private var highlightedID: WorkoutRouteOverview.ID? {
        scrubbedID ?? selectedWorkout?.id
    }
    
    /// The routes to draw and the bubbles for routes too small to see at the current zoom level.
    private var layout: RoutesMapLayout {
        RoutesMapLayout(overviews: store.overviews, mapPointsPerPoint: mapPointsPerPoint, keeping: highlightedID)
    }
    
    /// The workouts whose routes are drawn in the visible area, oldest first, once the map is zoomed in far enough.
    private func workoutsInView(of layout: RoutesMapLayout) -> [WorkoutRouteOverview] {
        guard let visibleArea, visibleArea.width <= Self.summaryMaximumVisibleWidth else { return [] }
        return layout.routes
            .filter { $0.boundingRect.intersects(visibleArea.rect) }
            .sorted { $0.startDate < $1.startDate }
    }
    
    /// Zooms the map so the routes in the cluster become visible.
    private func zoom(to cluster: RouteCluster) {
        let padding = max(cluster.rect.width, cluster.rect.height) * 0.2
        withAnimation {
            position = .rect(cluster.rect.insetBy(dx: -padding, dy: -padding))
        }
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
        for overview in layout.routes {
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
        select(id)
    }
    
    /// Selects the workout, which highlights its route and shows its card.
    private func select(_ id: Workout.ID) {
        scrubbedID = nil
        isSummaryExpanded = false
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
