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

/// Analyses the development of fitness, fatigue and form over a selectable period, following the performance management chart.
struct TrainingLoadScene: View {

    @Environment(\.calendar) private var calendar
    @Query private var workouts: [Workout]

    @State private var entries: [TrainingStressEntry] = []
    @State private var days: [TrainingLoadDay] = []
    @State private var metric: TrainingLoadMetric = .trend
    @State private var period: TrainingLoadPeriod = .threeMonths
    @State private var sport: WorkoutType?
    @State private var selectedDate: Date?

    /// The sports that were recorded, to filter by.
    private var sports: [WorkoutType] {
        Set(entries.map(\.type)).sorted { $0.description < $1.description }
    }

    private var filteredEntries: [TrainingStressEntry] {
        guard let sport else { return entries }
        return entries.filter { $0.type == sport }
    }

    private var periodStartDate: Date? {
        period.startDate(endingOn: .now, in: calendar)
    }

    /// The days within the selected period.
    private var periodDays: [TrainingLoadDay] {
        guard let periodStartDate else { return days }
        return days.filter { $0.date >= periodStartDate }
    }

    private var selectedDay: TrainingLoadDay? {
        guard let selectedDate else { return nil }
        let day = calendar.startOfDay(for: selectedDate)
        return periodDays.last { $0.date <= day } ?? periodDays.first
    }

    var body: some View {
        ScrollView {
            VStack(spacing: .regular) {
                Picker("training_load_period", selection: $period) {
                    ForEach(TrainingLoadPeriod.allCases) { period in
                        Text(period.titleKey).tag(period)
                    }
                }
                .pickerStyle(.segmented)

                if periodDays.isEmpty {
                    card {
                        Text(days.isEmpty ? "dashboard_training_widget_empty" : "training_load_period_empty")
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                } else {
                    chartCard
                    if !metric.zones.isEmpty {
                        zonesCard
                    }
                    summaryCard
                }
                methodCard
            }
            .padding(.regular)
        }
        .background(Color(.systemGroupedBackground))
        .backgroundStyle(Color(.secondarySystemGroupedBackground))
        .navigationTitle("training_load_title")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(content: toolbarContent)
        .task(id: TrainingStressEntry.signature(of: workouts)) {
            entries = workouts.compactMap(TrainingStressEntry.init)
            updateDays()
        }
        .onChange(of: sport) {
            updateDays()
        }
        .onChange(of: period) {
            selectedDate = nil
        }
        .sensoryFeedback(.selection, trigger: selectedDay?.date)
    }

    @ToolbarContentBuilder
    private func toolbarContent() -> some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            Menu {
                Picker("training_load_sport", selection: $sport) {
                    Text("training_load_all_sports").tag(WorkoutType?.none)
                    ForEach(sports, id: \.self) { type in
                        Text(verbatim: type.description).tag(Optional(type))
                    }
                }
            } label: {
                Label("training_load_sport", systemImage: sport == nil
                      ? "line.3.horizontal.decrease.circle"
                      : "line.3.horizontal.decrease.circle.fill")
            }
        }
    }

    // MARK: Chart

    @ViewBuilder private var chartCard: some View {
        card {
            chartHeader
            Picker("training_load_metric", selection: $metric) {
                ForEach(TrainingLoadMetric.allCases) { metric in
                    Text(metric.titleKey).tag(metric)
                }
            }
            .pickerStyle(.segmented)
            TrainingLoadChart(days: periodDays, metric: metric, selection: $selectedDate)
                .frame(height: 280)
            if metric == .fitness {
                HStack(spacing: .regular) {
                    legendItem("training_load_fitness", color: TrainingLoadChart.fitnessColor)
                    legendItem("training_load_fatigue", color: TrainingLoadChart.fatigueColor)
                    Spacer()
                }
            }
            Text(metric.descriptionKey)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// The values of the selected day, or of today if no day is selected.
    @ViewBuilder private var chartHeader: some View {
        if let day = selectedDay ?? periodDays.last {
            VStack(alignment: .leading, spacing: .small) {
                HStack(alignment: .firstTextBaseline) {
                    Label {
                        Text(day.trend.titleKey)
                    } icon: {
                        Image(systemName: day.trend.systemImage)
                            .foregroundStyle(day.trend.color)
                    }
                    .font(.title3)
                    .fontWeight(.bold)
                    Spacer()
                    Group {
                        if selectedDay != nil {
                            Text(day.date, format: .dateTime.weekday(.abbreviated).day().month(.abbreviated).year())
                        } else {
                            Text("training_load_today")
                        }
                    }
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                }
                HStack(spacing: .regular) {
                    TrainingLoadValue(titleKey: "training_load_fitness", value: day.fitness, color: TrainingLoadChart.fitnessColor)
                    TrainingLoadValue(titleKey: "training_load_fatigue", value: day.fatigue, color: TrainingLoadChart.fatigueColor)
                    TrainingLoadValue(titleKey: "training_load_form", value: day.form, showsSign: true, color: day.formZone.color)
                    TrainingLoadValue(titleKey: "training_load_ramp_rate", value: day.rampRate, showsSign: true, fractionDigits: 1, color: day.trend.color)
                }
                if selectedDay != nil {
                    LabeledContent("training_load_day_stress") {
                        Text(day.stressScore, format: .number.precision(.fractionLength(0)))
                            .monospacedDigit()
                    }
                    .font(.subheadline)
                }
            }
        }
    }

    private func legendItem(_ titleKey: LocalizedStringKey, color: Color) -> some View {
        HStack(spacing: .extraSmall) {
            Capsule().fill(color).frame(width: 12, height: 3)
            Text(titleKey)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: Zones

    /// How many days of the period fell into each zone of the metric.
    @ViewBuilder private var zonesCard: some View {
        let values = periodDays.compactMap(metric.value(of:))
        card {
            sectionTitle("training_load_zones_title")
            ZoneDistributionBar(zones: metric.zones, values: values)
                .frame(height: 10)
            ForEach(metric.zones.reversed()) { zone in
                let count = values.filter(zone.contains).count
                HStack(alignment: .firstTextBaseline, spacing: .small) {
                    Circle()
                        .fill(zone.color)
                        .frame(width: 10, height: 10)
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(zone.titleKey)
                                .font(.subheadline)
                                .fontWeight(.semibold)
                            Text(verbatim: rangeDescription(of: zone))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .monospacedDigit()
                            Spacer()
                            Text("training_load_zone_days \(count)")
                                .font(.subheadline)
                                .monospacedDigit()
                            Text(Double(count) / Double(max(values.count, 1)), format: .percent.precision(.fractionLength(0)))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .monospacedDigit()
                                .frame(minWidth: 40, alignment: .trailing)
                        }
                        Text(zone.descriptionKey)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
    }

    private func rangeDescription(of zone: TrainingLoadZone) -> String {
        let format: FloatingPointFormatStyle<Double> = .number.precision(.fractionLength(0)).sign(strategy: .always(includingZero: false))
        switch (zone.lowerBound, zone.upperBound) {
        case let (lower?, upper?): return "\(lower.formatted(format)) – \(upper.formatted(format))"
        case let (nil, upper?): return "< \(upper.formatted(format))"
        case let (lower?, nil): return "≥ \(lower.formatted(format))"
        case (nil, nil): return ""
        }
    }

    // MARK: Summary

    @ViewBuilder private var summaryCard: some View {
        if let first = periodDays.first, let last = periodDays.last {
            let totalStress = periodDays.reduce(0) { $0 + $1.stressScore }
            let weeks = max(Double(periodDays.count) / 7, 1)
            let workoutCount = filteredEntries.filter { $0.startDate >= first.date }.count
            let peak = periodDays.max { $0.fitness < $1.fitness } ?? last
            card {
                sectionTitle("training_load_summary_title")
                VStack(spacing: .small) {
                    summaryRow("training_load_summary_fitness_change") {
                        Text(verbatim: "\(first.fitness.formatted(.number.precision(.fractionLength(0)))) → \(last.fitness.formatted(.number.precision(.fractionLength(0))))")
                        Text(last.fitness - first.fitness, format: .number.precision(.fractionLength(1)).sign(strategy: .always(includingZero: false)))
                            .foregroundStyle(TrainingTrend(rampRate: (last.fitness - first.fitness) / weeks).color)
                    }
                    Divider()
                    summaryRow("training_load_summary_average_ramp_rate") {
                        Text((last.fitness - first.fitness) / weeks, format: .number.precision(.fractionLength(1)).sign(strategy: .always(includingZero: false)))
                    }
                    Divider()
                    summaryRow("training_load_summary_peak_fitness") {
                        Text(peak.date, format: .dateTime.day().month(.abbreviated).year())
                            .foregroundStyle(.secondary)
                        Text(peak.fitness, format: .number.precision(.fractionLength(0)))
                    }
                    Divider()
                    summaryRow("training_load_summary_total_stress") {
                        Text(totalStress, format: .number.precision(.fractionLength(0)))
                    }
                    Divider()
                    summaryRow("training_load_summary_weekly_stress") {
                        Text(totalStress / weeks, format: .number.precision(.fractionLength(0)))
                    }
                    Divider()
                    summaryRow("training_load_summary_workouts") {
                        Text(workoutCount, format: .number)
                    }
                }
            }
        }
    }

    private func summaryRow<Content: View>(_ titleKey: LocalizedStringKey, @ViewBuilder value: () -> Content) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: .small) {
            Text(titleKey)
            Spacer()
            value()
                .monospacedDigit()
        }
        .font(.subheadline)
    }

    // MARK: Method

    @ViewBuilder private var methodCard: some View {
        card {
            sectionTitle("training_load_method_title")
            Text("training_load_method_description")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Helpers

    private func card<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: .regular) {
            content()
        }
        .padding(.regular)
        .background()
        .clipShape(.rect(cornerRadius: .regular))
    }

    private func sectionTitle(_ titleKey: LocalizedStringKey) -> some View {
        Text(titleKey)
            .font(.subheadline)
            .fontWeight(.semibold)
            .foregroundStyle(.secondary)
    }

    private func updateDays() {
        days = TrainingStressEntry.trainingLoad(of: filteredEntries, in: calendar)
        if let sport, !sports.contains(sport) {
            self.sport = nil
        }
    }

    init() {
        var descriptor = FetchDescriptor<Workout>(
            predicate: #Predicate<Workout> { $0.endDate != nil },
            sortBy: [SortDescriptor(\.startDate, order: .forward)]
        )
        descriptor.propertiesToFetch = [\.id, \.rawType, \.startDate, \.endDate, \.distance, \.lastEditDate]
        descriptor.relationshipKeyPathsForPrefetching = [\.pauses]
        _workouts = Query(descriptor)
    }
}

/// Shows the share of values in each zone as a horizontal bar.
private struct ZoneDistributionBar: View {

    let zones: [TrainingLoadZone]
    let values: [Double]

    var body: some View {
        GeometryReader { proxy in
            HStack(spacing: 2) {
                ForEach(zones) { zone in
                    let share = Double(values.filter(zone.contains).count) / Double(max(values.count, 1))
                    if share > 0 {
                        Rectangle()
                            .fill(zone.color)
                            .frame(width: max((proxy.size.width - 2 * CGFloat(zones.count - 1)) * share, 2))
                    }
                }
            }
        }
        .clipShape(.capsule)
        .accessibilityHidden(true)
    }
}

struct TrainingLoadRoute: RouteProtocol {

    func content(in context: RouteContext) -> some View {
        TrainingLoadScene()
    }
}
