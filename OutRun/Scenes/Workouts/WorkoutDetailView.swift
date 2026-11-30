//
//  WorkoutDetailView.swift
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

/// Displays all statistics, the route and charts of a saved workout.
struct WorkoutDetailView: View {

    @StateObject private var viewModel: WorkoutDetailViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var isConfirmingDeletion = false
    @State private var isShowingFullscreenMap = false

    private let columns = [
        GridItem(.flexible(), alignment: .topLeading),
        GridItem(.flexible(), alignment: .topLeading)
    ]

    init(workout: Workout) {
        _viewModel = StateObject(wrappedValue: WorkoutDetailViewModel(workout: workout))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Constants.UI.Padding.normal) {
                header

                if !viewModel.routeCoordinates.isEmpty {
                    RouteMapView(coordinates: viewModel.routeCoordinates, isInteractive: false)
                        .frame(height: 250)
                        .cornerRadius(Constants.UI.CornerRadius.normal)
                        .onTapGesture { isShowingFullscreenMap = true }
                        .overlay(alignment: .topTrailing) {
                            Image(systemName: "arrow.up.left.and.arrow.down.right")
                                .padding(Constants.UI.Padding.small)
                                .background(.regularMaterial)
                                .clipShape(Circle())
                                .padding(Constants.UI.Padding.small)
                                .allowsHitTesting(false)
                        }
                }

                ForEach(viewModel.metricGroups) { group in
                    VStack(alignment: .leading, spacing: Constants.UI.Padding.small) {
                        Text(group.title)
                            .font(.headline)
                        LazyVGrid(columns: columns, alignment: .leading, spacing: Constants.UI.Padding.normal) {
                            ForEach(group.metrics) { metric in
                                MetricView(viewModel: MetricViewModel(title: metric.title, value: metric.value, size: .small))
                            }
                        }
                    }
                    .padding(Constants.UI.Padding.normal)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.secondaryBackground)
                    .cornerRadius(Constants.UI.CornerRadius.normal)
                }

                ForEach(viewModel.charts) { chart in
                    WorkoutChartCard(data: chart)
                }

                if let comment = viewModel.comment {
                    VStack(alignment: .leading, spacing: Constants.UI.Padding.small) {
                        Text(LS["Workout.Comment"])
                            .font(.headline)
                        Text(comment)
                    }
                    .padding(Constants.UI.Padding.normal)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.secondaryBackground)
                    .cornerRadius(Constants.UI.CornerRadius.normal)
                }

                actions
            }
            .padding(Constants.UI.Padding.normal)
        }
        .navigationTitle(viewModel.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    ForEach(ExportManager.ExportTypes.allCases, id: \.self) { type in
                        Button(type.title) { viewModel.export(as: type) }
                    }
                } label: {
                    Image(systemName: "square.and.arrow.up")
                }
                .accessibilityLabel(LS["WorkoutShareAlert.Title"])
                .disabled(viewModel.isPerformingAction)
            }
        }
        .overlay {
            if viewModel.isPerformingAction {
                ProgressView()
                    .padding(Constants.UI.Padding.big)
                    .background(.regularMaterial)
                    .cornerRadius(Constants.UI.CornerRadius.normal)
            }
        }
        .sheet(item: Binding(
            get: { viewModel.exportedFiles.map { ShareItem(urls: $0) } },
            set: { if $0 == nil { viewModel.exportedFiles = nil } }
        )) { item in
            ShareSheet(urls: item.urls)
        }
        .fullScreenCover(isPresented: $isShowingFullscreenMap) {
            NavigationStack {
                RouteMapView(coordinates: viewModel.routeCoordinates)
                    .ignoresSafeArea(edges: .bottom)
                    .navigationTitle(LS["WorkoutStats.Route"])
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button(LS["Done"]) { isShowingFullscreenMap = false }
                        }
                    }
            }
        }
        .alert(
            LS["Error"],
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            ),
            presenting: viewModel.errorMessage
        ) { _ in
            Button(LS["Okay"], role: .cancel) {}
        } message: { message in
            Text(message)
        }
        .confirmationDialog(LS["WorkoutDeletion.Title"], isPresented: $isConfirmingDeletion, titleVisibility: .visible) {
            if viewModel.isInAppleHealth {
                Button(LS["WorkoutDeletion.DeleteEverywhere"], role: .destructive) { delete(alsoFromAppleHealth: true) }
                Button(LS["WorkoutDeletion.DeleteOnlyHere"], role: .destructive) { delete(alsoFromAppleHealth: false) }
            } else {
                Button(LS["Delete"], role: .destructive) { delete(alsoFromAppleHealth: false) }
            }
            Button(LS["Cancel"], role: .cancel) {}
        } message: {
            Text(viewModel.isInAppleHealth ? LS["WorkoutDeletion.AppleHealth.Message"] : LS["WorkoutDeletion.Message"])
        }
    }

    private var header: some View {
        HStack(spacing: Constants.UI.Padding.normal) {
            Image(systemName: viewModel.systemImageName)
                .font(.title)
                .foregroundColor(.accentColor)
                .frame(width: 44, height: 44)
                .background(Color.secondaryBackground)
                .clipShape(Circle())
            VStack(alignment: .leading) {
                Text(viewModel.subtitle.uppercased())
                    .font(.footnote.bold())
                    .foregroundColor(.secondary)
                Text(viewModel.title)
                    .font(.title.bold())
            }
        }
    }

    private var actions: some View {
        VStack(spacing: 0) {
            Button(action: viewModel.toggleAppleHealth) {
                Label(
                    viewModel.isInAppleHealth ? LS["AppleHealth.Remove"] : LS["AppleHealth.Add"],
                    systemImage: viewModel.isInAppleHealth ? "heart.slash" : "heart"
                )
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Constants.UI.Padding.normal)
            }
            Divider()
                .padding(.leading, Constants.UI.Padding.normal)
            Button(role: .destructive) {
                isConfirmingDeletion = true
            } label: {
                Label(LS["Delete"], systemImage: "trash")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Constants.UI.Padding.normal)
            }
        }
        .disabled(viewModel.isPerformingAction)
        .background(Color.secondaryBackground)
        .cornerRadius(Constants.UI.CornerRadius.normal)
    }

    private func delete(alsoFromAppleHealth: Bool) {
        viewModel.delete(alsoFromAppleHealth: alsoFromAppleHealth) {
            dismiss()
        }
    }
}
