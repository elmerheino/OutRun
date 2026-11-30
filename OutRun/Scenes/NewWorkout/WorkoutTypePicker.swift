//
//  WorkoutTypePicker.swift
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
import UIKit

/// A labelled button displaying the selected workout type, opening a wheel picker to change it.
struct WorkoutTypeSelector: View {

    let selection: Workout.WorkoutType
    var isEnabled: Bool = true
    let onSelect: (Workout.WorkoutType) -> Void

    @State private var isShowingPicker = false

    var body: some View {
        Button {
            isShowingPicker = true
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                Text(LS["Workout.Type"].uppercased())
                    .font(.footnote.bold())
                    .foregroundColor(.secondary)
                HStack(spacing: Constants.UI.Padding.small / 2) {
                    Image(systemName: selection.systemImageName)
                    Text(selection.description)
                    if isEnabled {
                        Image(systemName: "chevron.down")
                            .font(.subheadline.bold())
                    }
                }
                .font(.title2.weight(.heavy))
                .foregroundColor(.primary)
            }
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .sheet(isPresented: $isShowingPicker) {
            WorkoutTypePickerSheet(initialSelection: selection) { type in
                onSelect(type)
            }
            .presentationDetents([.height(320)])
        }
    }
}

/// A bottom sheet with a wheel picker to choose a workout type.
struct WorkoutTypePickerSheet: View {

    let onAccept: (Workout.WorkoutType) -> Void

    @State private var selection: Workout.WorkoutType
    @Environment(\.dismiss) private var dismiss
    private let feedbackGenerator = UISelectionFeedbackGenerator()

    init(initialSelection: Workout.WorkoutType, onAccept: @escaping (Workout.WorkoutType) -> Void) {
        let selectable = Workout.WorkoutType.selectableCases
        self._selection = State(initialValue: selectable.contains(initialSelection) ? initialSelection : selectable[0])
        self.onAccept = onAccept
    }

    var body: some View {
        VStack(spacing: Constants.UI.Padding.small) {
            Text(LS["NewWorkoutAlert.Title"])
                .font(.headline)
                .padding(.top, Constants.UI.Padding.big)
            Picker(LS["Workout.Type"], selection: $selection) {
                ForEach(Workout.WorkoutType.selectableCases, id: \.self) { type in
                    Label(type.description, systemImage: type.systemImageName)
                        .tag(type)
                }
            }
            .pickerStyle(.wheel)
            .onChange(of: selection) { _ in feedbackGenerator.selectionChanged() }
            HStack(spacing: Constants.UI.Padding.normal) {
                Button {
                    dismiss()
                } label: {
                    Text(LS["Cancel"])
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(Color(UIColor.systemGray5))
                        .cornerRadius(10)
                }
                Button {
                    onAccept(selection)
                    dismiss()
                } label: {
                    Text(LS["Accept"])
                        .bold()
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(Color.accentColor)
                        .cornerRadius(10)
                }
            }
            .buttonStyle(.plain)
            .padding(.horizontal, Constants.UI.Padding.big)
            .padding(.bottom, Constants.UI.Padding.small)
        }
        .onAppear { feedbackGenerator.prepare() }
    }
}
