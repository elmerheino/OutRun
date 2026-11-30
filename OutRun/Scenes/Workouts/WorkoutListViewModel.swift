//
//  WorkoutListViewModel.swift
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
import CoreStore

/// The view model of the `WorkoutListView` observing all saved workouts and grouping them by month.
final class WorkoutListViewModel: ObservableObject, ListObserver {

    typealias ListEntityType = Workout

    /// A section of workouts recorded in the same month.
    struct Section: Identifiable {
        let id: String
        let title: String
        let cards: [WorkoutCardModel]
    }

    @Published private(set) var sections: [Section] = []

    /// The card models are cached so map images do not have to be requested again on every database change.
    private var cardCache: [String: WorkoutCardModel] = [:]

    private static let sectionFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.setLocalizedDateFormatFromTemplate("MMMMyyyy")
        return formatter
    }()

    init() {
        DataManager.workoutMonitor.addObserver(self)
        reload(from: DataManager.workoutMonitor)
    }

    deinit {
        DataManager.workoutMonitor.removeObserver(self)
    }

    // MARK: - Actions

    /// Deletes the provided workout, optionally removing it from Apple Health as well.
    func delete(_ workout: Workout, alsoFromAppleHealth: Bool) {
        WorkoutActions.delete(workout, alsoFromAppleHealth: alsoFromAppleHealth)
    }

    // MARK: - Loading

    private func reload(from monitor: ListMonitor<Workout>) {
        let workouts = monitor.objectsInAllSections()
        let calendar = Calendar.current

        var newCache: [String: WorkoutCardModel] = [:]
        var sections: [Section] = []

        for workout in workouts {
            let cached = workout.uuid.flatMap { cardCache[$0.uuidString] }
            let card = cached ?? WorkoutCardModel(workout: workout)
            newCache[card.id] = card

            let components = calendar.dateComponents([.year, .month], from: workout.startDate)
            let sectionID = "\(components.year ?? 0)-\(components.month ?? 0)"

            if sections.last?.id == sectionID, let last = sections.popLast() {
                sections.append(Section(id: last.id, title: last.title, cards: last.cards + [card]))
            } else {
                let title = WorkoutListViewModel.sectionFormatter.string(from: workout.startDate)
                sections.append(Section(id: sectionID, title: title, cards: [card]))
            }
        }

        cardCache = newCache
        self.sections = sections
    }

    // MARK: - ListObserver

    func listMonitorDidChange(_ monitor: ListMonitor<Workout>) {
        reload(from: monitor)
    }

    func listMonitorDidRefetch(_ monitor: ListMonitor<Workout>) {
        reload(from: monitor)
    }
}
