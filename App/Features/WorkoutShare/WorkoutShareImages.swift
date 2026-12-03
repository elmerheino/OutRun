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

/// The square image of a workout: its route on a map, the key figures and the pace chart faintly along the bottom.
///
/// It is laid out at ``side`` points and rendered at a higher scale for sharing.
struct WorkoutMapShareCard: View {

    static let side: CGFloat = 360
    /// The parts of the card covered by the title and the figures, which the route is kept clear of on the map.
    static let mapInsets = EdgeInsets(top: 64, leading: 28, bottom: 132, trailing: 28)

    let content: WorkoutShareContent
    /// The map with the route drawn on it, at the size of the card. Without it the card shows the route on a plain background.
    let mapImage: UIImage?

    var body: some View {
        ZStack {
            background
            LinearGradient(colors: [.black.opacity(0.65), .clear], startPoint: .top, endPoint: UnitPoint(x: 0.5, y: 0.28))
            LinearGradient(colors: [.clear, .black.opacity(0.55), .black.opacity(0.9)], startPoint: UnitPoint(x: 0.5, y: 0.5), endPoint: .bottom)
            WorkoutShareChart(samples: content.chartSamples, color: content.type.color)
                .frame(height: 72)
                .opacity(0.4)
                .frame(maxHeight: .infinity, alignment: .bottom)
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top) {
                    WorkoutShareTitle(content: content)
                    Spacer()
                    WorkoutShareWordmark()
                }
                Spacer()
                figures
            }
            .padding(20)
        }
        .frame(width: Self.side, height: Self.side)
        .clipped()
        .environment(\.colorScheme, .dark)
    }

    @ViewBuilder private var background: some View {
        if let mapImage {
            Image(uiImage: mapImage)
                .resizable()
                .scaledToFill()
        } else {
            ZStack {
                LinearGradient(colors: [content.type.color.opacity(0.9), .black], startPoint: .topLeading, endPoint: .bottomTrailing)
                if content.hasRoute {
                    RouteShape(points: content.routeShape)
                        .stroke(.white, style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
                        .aspectRatio(content.routeAspectRatio, contentMode: .fit)
                        .padding(Self.mapInsets)
                }
            }
        }
    }

    private var figures: some View {
        let rate = content.primaryRate
        return VStack(alignment: .leading, spacing: 10) {
            WorkoutShareFigure(
                label: WorkoutMetric.distance.description(for: content.type),
                value: content.distance,
                valueFont: .system(size: 40, weight: .heavy, design: .rounded)
            )
            HStack(alignment: .top, spacing: 22) {
                WorkoutShareFigure(label: WorkoutMetric.activeDuration.description(for: content.type), value: content.duration)
                WorkoutShareFigure(label: rate.label, value: rate.value, suffix: rate.suffix)
                WorkoutShareFigure(label: WorkoutMetric.energy.description(for: content.type), value: content.energy)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// A photo with the shape of the workout's route drawn onto it and the pace and speed below the shape.
///
/// It is laid out at ``width`` points wide, as tall as the photo's proportions require, and rendered at a higher scale for sharing.
struct WorkoutPhotoShareImage: View {

    static let width: CGFloat = 360

    let content: WorkoutShareContent
    let photo: UIImage

    /// The height matching the photo's proportions, limited to between square and 9:16.
    static func height(for photo: UIImage) -> CGFloat {
        let aspectRatio: CGFloat = photo.size.height / max(photo.size.width, 1)
        let maximumAspectRatio: CGFloat = 16.0 / 9.0
        return width * min(max(aspectRatio, 1), maximumAspectRatio)
    }

    var body: some View {
        let height = Self.height(for: photo)
        ZStack {
            Image(uiImage: photo)
                .resizable()
                .scaledToFill()
                .frame(width: Self.width, height: height)
                .clipped()
            LinearGradient(colors: [.black.opacity(0.45), .clear], startPoint: .top, endPoint: UnitPoint(x: 0.5, y: 0.2))
            LinearGradient(colors: [.clear, .black.opacity(0.35), .black.opacity(0.75)], startPoint: UnitPoint(x: 0.5, y: 0.35), endPoint: .bottom)
            VStack(spacing: 18) {
                HStack(alignment: .top) {
                    WorkoutShareTitle(content: content)
                    Spacer()
                    WorkoutShareWordmark()
                }
                Spacer(minLength: 0)
                if content.hasRoute {
                    RouteShape(points: content.routeShape)
                        .stroke(.white, style: StrokeStyle(lineWidth: 4.5, lineCap: .round, lineJoin: .round))
                        .shadow(color: content.type.color.opacity(0.9), radius: 6)
                        .shadow(color: .black.opacity(0.5), radius: 2, y: 1)
                        .aspectRatio(content.routeAspectRatio, contentMode: .fit)
                        .frame(maxWidth: Self.width * 0.6, maxHeight: height * 0.32)
                }
                figures
            }
            .padding(20)
        }
        .frame(width: Self.width, height: height)
        .environment(\.colorScheme, .dark)
    }

    private var figures: some View {
        VStack(spacing: 12) {
            if let distance = content.distance {
                WorkoutMetricText(metricValue: distance)
                    .font(.system(size: 34, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.4), radius: 3)
            }
            HStack(alignment: .top, spacing: 26) {
                WorkoutShareFigure(label: WorkoutMetric.pace.description(for: content.type), value: content.pace, suffix: content.paceUnitSymbol)
                WorkoutShareFigure(label: WorkoutMetric.averageSpeed.description(for: content.type), value: content.speed)
                WorkoutShareFigure(label: WorkoutMetric.activeDuration.description(for: content.type), value: content.duration)
            }
        }
    }
}

// MARK: - Rendering

enum WorkoutShareRenderer {

    /// Renders a view laid out in points into an image, `scale` pixels per point.
    @MainActor
    static func render(_ view: some View, scale: CGFloat = 3) -> UIImage? {
        let renderer = ImageRenderer(content: view)
        renderer.scale = scale
        renderer.isOpaque = true
        return renderer.uiImage
    }
}

extension UIImage {

    /// The image redrawn upright and no larger than `maxDimension` pixels on its longer side.
    func preparedForSharing(maxDimension: CGFloat = 1800) -> UIImage {
        let longerSide: CGFloat = max(size.width, size.height)
        let factor: CGFloat = min(1, maxDimension / max(longerSide, 1))
        let targetSize = CGSize(width: (size.width * factor).rounded(), height: (size.height * factor).rounded())
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: targetSize, format: format).image { _ in
            draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }
}
