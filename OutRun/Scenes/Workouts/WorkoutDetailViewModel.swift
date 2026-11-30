//
//  WorkoutDetailViewModel.swift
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

import Foundation
import Combine
import CoreLocation

/// A single value of a chart plotted over the duration of a workout.
struct WorkoutChartPoint: Identifiable {
    let id: Int
    /// Seconds since the start of the workout.
    let time: TimeInterval
    let value: Double
    /// Index of the continuous segment this point belongs to; segments are separated by pauses.
    let segment: Int
    let isPaused: Bool
}

/// A metric plotted over the duration of a workout.
struct WorkoutChartData: Identifiable {
    let id: String
    let title: String
    let unitSymbol: String
    let points: [WorkoutChartPoint]

    init<Sample>(title: String, unitSymbol: String, series: WorkoutStatsSeries<Bool, Double, Sample>) {
        self.id = title
        self.title = title
        self.unitSymbol = unitSymbol
        var index = 0
        var points: [WorkoutChartPoint] = []
        for (segment, section) in series.sections.enumerated() {
            for dataPoint in section.data where dataPoint.value.isFinite {
                points.append(WorkoutChartPoint(id: index, time: dataPoint.timestamp, value: dataPoint.value, segment: segment, isPaused: section.sectionValue))
                index += 1
            }
        }
        self.points = points
    }
}

/// The view model of the `WorkoutDetailView`.
final class WorkoutDetailViewModel: ObservableObject {

    struct Metric: Identifiable {
        var id: String { title }
        let title: String
        let value: String
    }

    struct MetricGroup: Identifiable {
        var id: String { title }
        let title: String
        let metrics: [Metric]
    }

    let workout: Workout
    let title: String
    let subtitle: String
    let comment: String?
    let systemImageName: String

    @Published private(set) var metricGroups: [MetricGroup] = []
    @Published private(set) var charts: [WorkoutChartData] = []
    @Published private(set) var routeCoordinates: [CLLocationCoordinate2D] = []
    @Published private(set) var isInAppleHealth: Bool
    @Published private(set) var isPerformingAction = false
    @Published var errorMessage: String?
    @Published var exportedFiles: [URL]?

    private let stats: WorkoutStats
    private var cancellables: [AnyCancellable] = []

    init(workout: Workout) {
        self.workout = workout
        self.title = workout.workoutType.description
        var subtitle = CustomDateFormatting.fullDateString(forDate: workout.startDate)
        if workout.isRace {
            subtitle += " · " + LS["Workout.Race"]
        }
        self.subtitle = subtitle
        self.comment = workout.comment.flatMap { $0.isEmpty ? nil : $0 }
        self.systemImageName = workout.workoutType.systemImageName
        self.isInAppleHealth = workout.healthKitUUID != nil
        self.stats = WorkoutStats(workout: workout)

        bindMetrics()
        bindCharts()
        loadRoute()
    }

    // MARK: - Binding

    private func bindMetrics() {
        let stats = self.stats

        func metric(_ title: String, _ publisher: AnyPublisher<String?, Never>) -> AnyPublisher<Metric?, Never> {
            publisher.map { value in value.map { Metric(title: title, value: $0) } }.eraseToAnyPublisher()
        }
        func metric(_ title: String, _ publisher: AnyPublisher<String, Never>) -> AnyPublisher<Metric?, Never> {
            metric(title, publisher.map { Optional($0) }.eraseToAnyPublisher())
        }
        func group(_ title: String, _ metrics: [AnyPublisher<Metric?, Never>]) -> AnyPublisher<MetricGroup?, Never> {
            Publishers.MergeMany(metrics.enumerated().map { index, publisher in publisher.map { (index, $0) } })
                .collect()
                .map { values in
                    let metrics = values.sorted { $0.0 < $1.0 }.compactMap { $0.1 }.filter { $0.value != "--" }
                    return metrics.isEmpty ? nil : MetricGroup(title: title, metrics: metrics)
                }
                .eraseToAnyPublisher()
        }

        let groups: [AnyPublisher<MetricGroup?, Never>] = [
            group(LS["WorkoutStats.Distance"], [
                metric(LS["Workout.Distance"], stats.distance),
                metric(LS["Workout.Steps"], stats.hasSteps ? stats.steps : Just(nil).eraseToAnyPublisher()),
                metric(LS["WorkoutStats.AscendingAltitude"], stats.ascendingAltitude),
                metric(LS["WorkoutStats.DescendingAltitude"], stats.descendingAltitude)
            ]),
            group(LS["WorkoutStats.Time"], [
                metric(LS["WorkoutStats.StartTime"], stats.startDate),
                metric(LS["WorkoutStats.EndTime"], stats.endDate),
                metric(LS["Workout.ActiveDuration"], stats.activeDuration),
                metric(LS["Workout.PauseDuration"], stats.hasWorkoutPauses ? stats.pauseDuration : Just(nil).eraseToAnyPublisher())
            ]),
            group(LS["WorkoutStats.Speed"], [
                metric(LS["WorkoutStats.AverageSpeed"], stats.averageSpeed),
                metric(LS["WorkoutStats.TopSpeed"], stats.hasRouteSamples ? stats.topSpeed.map { Optional($0) }.eraseToAnyPublisher() : Just(nil).eraseToAnyPublisher())
            ]),
            group(LS["WorkoutStats.BurnedEnergy"], [
                metric(LS["WorkoutStats.TotalEnergy"], stats.hasEnergyValue ? stats.burnedEnergy : Just(nil).eraseToAnyPublisher()),
                metric(LS["WorkoutStats.EnergyPerMinute"], stats.hasEnergyValue ? stats.burnedEnergyPerMinute : Just(nil).eraseToAnyPublisher())
            ]),
            group(LS["WorkoutStats.HeartRate"], [
                metric(LS["WorkoutStats.AverageHeartRate"], stats.hasHeartRateData ? stats.averageHeartRate : Just(nil).eraseToAnyPublisher())
            ])
        ]

        Publishers.MergeMany(groups.enumerated().map { index, publisher in publisher.map { (index, $0) } })
            .collect()
            .map { values in values.sorted { $0.0 < $1.0 }.compactMap { $0.1 } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] groups in self?.metricGroups = groups }
            .store(in: &cancellables)
    }

    private func bindCharts() {
        let stats = self.stats
        var chartPublishers: [AnyPublisher<WorkoutChartData?, Never>] = []

        if stats.hasRouteSamples {
            let speedUnit = UserPreferences.speedMeasurementType.safeValue
            chartPublishers.append(
                stats.speedOverTime
                    .map { WorkoutChartData(title: LS["WorkoutStats.SpeedOverTime"], unitSymbol: speedUnit.symbol, series: $0) }
                    .map { $0.points.count > 1 ? $0 : nil }
                    .eraseToAnyPublisher()
            )
            let altitudeUnit = UserPreferences.altitudeMeasurementType.safeValue
            chartPublishers.append(
                stats.altitudeOverTime
                    .map { WorkoutChartData(title: LS["WorkoutStats.AltitudeOverTime"], unitSymbol: altitudeUnit.symbol, series: $0) }
                    .map { $0.points.count > 1 ? $0 : nil }
                    .eraseToAnyPublisher()
            )
        }
        if stats.hasHeartRateData {
            chartPublishers.append(
                stats.heartRateOverTime
                    .map { series in
                        WorkoutStatsSeries<Bool, Double, WorkoutHeartRateDataSample>(sections: series.sections.map { section in
                            (section.sectionValue, section.data.map { ($0.timestamp, Double($0.value), $0.object) })
                        })
                    }
                    .map { WorkoutChartData(title: LS["WorkoutStats.HeartRateOverTime"], unitSymbol: LS["WorkoutStats.BeatsPerMinute"], series: $0) }
                    .map { $0.points.count > 1 ? $0 : nil }
                    .eraseToAnyPublisher()
            )
        }

        guard !chartPublishers.isEmpty else { return }

        Publishers.MergeMany(chartPublishers.enumerated().map { index, publisher in publisher.map { (index, $0) } })
            .collect()
            .map { values in values.sorted { $0.0 < $1.0 }.compactMap { $0.1 } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] charts in self?.charts = charts }
            .store(in: &cancellables)
    }

    private func loadRoute() {
        guard stats.hasRouteSamples else { return }
        DataManager.asyncLocationCoordinatesQuery(for: workout) { [weak self] error, coordinates in
            DispatchQueue.main.async {
                guard error == nil else { return }
                self?.routeCoordinates = coordinates
            }
        }
    }

    // MARK: - Actions

    func toggleAppleHealth() {
        guard !isPerformingAction else { return }
        isPerformingAction = true
        let wasInAppleHealth = isInAppleHealth
        WorkoutActions.toggleAppleHealth(for: workout) { [weak self] errorMessage in
            guard let self else { return }
            self.isPerformingAction = false
            if let errorMessage {
                self.errorMessage = errorMessage
            } else {
                self.isInAppleHealth = !wasInAppleHealth
            }
        }
    }

    func export(as type: ExportManager.ExportTypes) {
        guard !isPerformingAction else { return }
        isPerformingAction = true
        WorkoutActions.export(workout, as: type) { [weak self] urls in
            guard let self else { return }
            self.isPerformingAction = false
            if urls.isEmpty {
                self.errorMessage = type == .gpx ? LS["ExportManager.GPXError"] : LS["ExportManager.BackupError"]
            } else {
                self.exportedFiles = urls
            }
        }
    }

    func delete(alsoFromAppleHealth: Bool, completion: @escaping () -> Void) {
        guard !isPerformingAction else { return }
        isPerformingAction = true
        WorkoutActions.delete(workout, alsoFromAppleHealth: alsoFromAppleHealth) { [weak self] errorMessage in
            self?.isPerformingAction = false
            if let errorMessage {
                self?.errorMessage = errorMessage
            } else {
                completion()
            }
        }
    }
}
