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
import SwiftData
import SwiftUI
import TFRouting

/// Shows the workouts and the distance covered per day, week, month or year in a calendar that can be swiped through.
struct DistanceCalendarScene: View {
    
    @Environment(\.calendar) private var calendar
    @Environment(RouterNode.self) private var node
    @Query private var workouts: [Workout]
    
    @State private var granularity: DistancePeriodGranularity = .month
    @State private var periods: [DistancePeriod] = []
    @State private var selectedPeriodID: DistancePeriod.ID?
    @State private var entriesByDay: [Date: [DistanceEntry]] = [:]
    
    private var selectedIndex: Int? {
        periods.firstIndex { $0.id == selectedPeriodID }
    }
    
    /// The date the selection should stay at when the granularity changes: today if it lies within the selected period, the start of the
    /// selected period otherwise.
    private var anchorDate: Date {
        guard let selectedIndex else { return .now }
        let interval = periods[selectedIndex].interval
        return interval.contains(.now) ? .now : interval.start
    }
    
    var body: some View {
        VStack(spacing: .zero) {
            Picker("distance_calendar_period", selection: $granularity) {
                ForEach(DistancePeriodGranularity.allCases) { granularity in
                    Text(granularity.titleKey).tag(granularity)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, .regular)
            .padding(.vertical, .small)
            
            ScrollView(.horizontal) {
                LazyHStack(spacing: .zero) {
                    ForEach(periods) { period in
                        DistancePeriodPage(
                            period: period,
                            granularity: granularity,
                            entriesByDay: entriesByDay,
                            selectDay: showWorkouts(on:),
                            selectMonth: showMonth(_:)
                        )
                        .containerRelativeFrame(.horizontal)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            .scrollPosition(id: $selectedPeriodID)
            .scrollIndicators(.hidden)
            .defaultScrollAnchor(.trailing)
        }
        .background(Color(.systemGroupedBackground))
        .backgroundStyle(Color(.secondarySystemGroupedBackground))
        .navigationTitle("distance_calendar_title")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(content: toolbarContent)
        .onChange(of: workouts, initial: true) {
            updateEntries()
            updatePeriods(keeping: anchorDate)
        }
        .onChange(of: granularity) {
            updatePeriods(keeping: anchorDate)
        }
    }
    
    @ToolbarContentBuilder
    private func toolbarContent() -> some ToolbarContent {
        ToolbarItemGroup(placement: .primaryAction) {
            Button("distance_calendar_previous", systemImage: "chevron.backward") { move(by: -1) }
                .disabled((selectedIndex ?? 0) <= 0)
            Button("distance_calendar_next", systemImage: "chevron.forward") { move(by: 1) }
                .disabled((selectedIndex ?? periods.count) >= periods.count - 1)
        }
    }
    
    init() {
        var descriptor = FetchDescriptor<Workout>(
            predicate: #Predicate<Workout> { $0.endDate != nil },
            sortBy: [SortDescriptor(\.startDate, order: .forward)]
        )
        descriptor.propertiesToFetch = [\.id, \.rawType, \.startDate, \.distance]
        _workouts = Query(descriptor)
    }
    
    // MARK: Updates
    
    private func updateEntries() {
        entriesByDay = Dictionary(grouping: workouts.map(DistanceEntry.init)) { entry in
            calendar.startOfDay(for: entry.startDate)
        }
    }
    
    /// Recalculates the periods for the current granularity and selects the one containing the provided date.
    private func updatePeriods(keeping date: Date) {
        let now = Date.now
        periods = granularity.periods(from: workouts.first?.startDate ?? now, to: now, in: calendar)
        let selectedPeriod = periods.last { $0.interval.start <= date } ?? periods.last
        selectedPeriodID = selectedPeriod?.id
    }
    
    // MARK: Actions
    
    private func move(by offset: Int) {
        guard let selectedIndex, let period = periods[safeIndex: selectedIndex + offset] else { return }
        withAnimation {
            selectedPeriodID = period.id
        }
    }
    
    private func showMonth(_ monthStart: Date) {
        granularity = .month
        updatePeriods(keeping: monthStart)
    }
    
    private func showWorkouts(on day: Date) {
        let entries = entriesByDay[day] ?? []
        if entries.count == 1, let entry = entries.first {
            node.route(WorkoutDetailRoute(id: entry.id))
        } else if !entries.isEmpty, let nextDay = calendar.date(byAdding: .day, value: 1, to: day) {
            node.route(WorkoutSelectionRoute(between: day, and: nextDay))
        }
    }
}
