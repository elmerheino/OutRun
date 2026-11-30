//
//  RouteMapView.swift
//
//  OutRun
//  Copyright (C) 2026 Tim Fraedrich <timfraedrich@icloud.com> and contributors
//
//  This program is free software: you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation, either version 3 of the License, or
//  (at your option) any later version.
//
//  This program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License
//  along with this program.  If not, see <http://www.gnu.org/licenses/>.
//

import SwiftUI
import MapKit

/// A map displaying the route of a workout, zoomed to fit the route.
struct RouteMapView: UIViewRepresentable {

    let coordinates: [CLLocationCoordinate2D]
    var isInteractive: Bool = true

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.delegate = context.coordinator
        mapView.showsUserLocation = false
        mapView.pointOfInterestFilter = .excludingAll
        return mapView
    }

    func updateUIView(_ mapView: MKMapView, context: Context) {
        mapView.isScrollEnabled = isInteractive
        mapView.isZoomEnabled = isInteractive
        mapView.isRotateEnabled = isInteractive
        mapView.isPitchEnabled = isInteractive

        guard context.coordinator.displayedCount != coordinates.count else { return }
        context.coordinator.displayedCount = coordinates.count

        mapView.removeOverlays(mapView.overlays)
        mapView.removeAnnotations(mapView.annotations)
        guard coordinates.count > 1 else { return }

        let route = MKPolyline(coordinates: coordinates, count: coordinates.count)
        mapView.addOverlay(route)

        let start = MKPointAnnotation()
        start.coordinate = coordinates[0]
        let end = MKPointAnnotation()
        end.coordinate = coordinates[coordinates.count - 1]
        mapView.addAnnotations([start, end])
        context.coordinator.startAnnotation = start

        mapView.setVisibleMapRect(
            route.boundingMapRect,
            edgePadding: UIEdgeInsets(top: 32, left: 32, bottom: 32, right: 32),
            animated: false
        )
    }

    final class Coordinator: NSObject, MKMapViewDelegate {

        var displayedCount = -1
        weak var startAnnotation: MKPointAnnotation?

        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            let renderer = MKPolylineRenderer(overlay: overlay)
            renderer.strokeColor = .tintColor
            renderer.lineWidth = 4
            renderer.lineCap = .round
            renderer.lineJoin = .round
            return renderer
        }

        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            guard let point = annotation as? MKPointAnnotation else { return nil }
            let view = MKMarkerAnnotationView(annotation: point, reuseIdentifier: nil)
            let isStart = point === startAnnotation
            view.markerTintColor = isStart ? .systemGreen : .systemRed
            view.glyphImage = UIImage(systemName: isStart ? "play.fill" : "flag.checkered")
            view.displayPriority = .required
            return view
        }
    }
}
