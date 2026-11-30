//
//  WorkoutListView.swift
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

/// The timeline of all saved workouts, grouped by month.
struct WorkoutListView: View {

    @StateObject private var viewModel = WorkoutListViewModel()

    /// The workout the user asked to delete, awaiting confirmation.
    @State private var workoutPendingDeletion: Workout?

    var body: some View {
        Group {
            if viewModel.sections.isEmpty {
                emptyView
            } else {
                list
            }
        }
        .navigationTitle(LS["WorkoutListViewController.Headline"])
        .confirmationDialog(
            LS["WorkoutDeletion.Title"],
            isPresented: Binding(
                get: { workoutPendingDeletion != nil },
                set: { if !$0 { workoutPendingDeletion = nil } }
            ),
            titleVisibility: .visible,
            presenting: workoutPendingDeletion
        ) { workout in
            if workout.healthKitUUID != nil {
                Button(LS["WorkoutDeletion.DeleteEverywhere"], role: .destructive) {
                    viewModel.delete(workout, alsoFromAppleHealth: true)
                }
                Button(LS["WorkoutDeletion.DeleteOnlyHere"], role: .destructive) {
                    viewModel.delete(workout, alsoFromAppleHealth: false)
                }
            } else {
                Button(LS["Delete"], role: .destructive) {
                    viewModel.delete(workout, alsoFromAppleHealth: false)
                }
            }
            Button(LS["Cancel"], role: .cancel) {}
        } message: { workout in
            Text(workout.healthKitUUID != nil ? LS["WorkoutDeletion.AppleHealth.Message"] : LS["WorkoutDeletion.Message"])
        }
    }

    private var list: some View {
        List {
            ForEach(viewModel.sections) { section in
                Section(section.title) {
                    ForEach(section.cards) { card in
                        WorkoutCard(viewModel: card)
                            .background(
                                NavigationLink("", destination: WorkoutDetailView(workout: card.workout))
                                    .opacity(0)
                            )
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(
                                top: Constants.UI.Padding.small / 2,
                                leading: Constants.UI.Padding.normal,
                                bottom: Constants.UI.Padding.small / 2,
                                trailing: Constants.UI.Padding.normal
                            ))
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    workoutPendingDeletion = card.workout
                                } label: {
                                    Label(LS["Delete"], systemImage: "trash")
                                }
                            }
                    }
                }
            }
            // leaves room for the floating action button
            Color.clear
                .frame(height: 72)
                .listRowSeparator(.hidden)
        }
        .listStyle(.plain)
    }

    private var emptyView: some View {
        VStack(spacing: Constants.UI.Padding.normal) {
            Image(systemName: "figure.run.circle")
                .font(.system(size: 64))
                .foregroundColor(.secondary)
            Text(LS["NoDataAvailable"])
                .font(.title3)
                .bold()
            Text(LS["NoData.Message"])
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(Constants.UI.Padding.big)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
