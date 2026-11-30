import Foundation
import SwiftUI

/// The view model of a `WorkoutCard`, summarising a saved workout.
final class WorkoutCardModel: ObservableObject, Identifiable {

    let workout: Workout
    let titleMetric: MetricViewModel
    let metrics: [MetricViewModel]

    @Published var mapImage: UIImage?

    /// The color scheme the current map image was requested for.
    private var requestedColorScheme: ColorScheme?

    /// A stable identifier for the represented workout.
    let id: String

    init(workout: Workout) {
        self.workout = workout
        self.id = workout.uuid?.uuidString ?? String(describing: ObjectIdentifier(workout))

        var title = CustomDateFormatting.dayString(forDate: workout.startDate)
        if workout.isRace {
            title += " · " + LS["Workout.Race"]
        }
        self.titleMetric = MetricViewModel(title: title, value: workout.workoutType.description)
        self.metrics = [
            MetricViewModel(
                title: LS["Workout.Distance"],
                value: StatsHelper.string(for: workout.distance, unit: UnitLength.meters, type: .distance),
                size: .small
            ),
            MetricViewModel(
                title: LS["Workout.Duration"],
                value: StatsHelper.string(for: workout.activeDuration, unit: UnitDuration.seconds, type: .clock),
                size: .small
            )
        ]
    }

    func loadImage(colorScheme: ColorScheme) {
        guard requestedColorScheme != colorScheme else { return }
        requestedColorScheme = colorScheme

        let request = WorkoutMapImageRequest(workoutUUID: workout.uuid, size: .list) { [weak self] success, image in
            guard let self, self.requestedColorScheme == colorScheme else { return }
            self.mapImage = success ? image : nil
        }
        WorkoutMapImageManager.execute(request)
    }
}
