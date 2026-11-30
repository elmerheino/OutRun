//
//  SettingsView.swift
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
import UniformTypeIdentifiers

/// The settings of the app.
struct SettingsView: View {

    @StateObject private var viewModel = SettingsViewModel()

    @State private var isImportingBackup = false
    @State private var isConfirmingDeleteAll = false
    @State private var isAskingToDeleteFromAppleHealth = false
    @FocusState private var focusedField: Field?

    private enum Field {
        case name, weight
    }

    var body: some View {
        Form {
            userSection
            unitSection
            recordingSection
            appleHealthSection
            dataSection
            supportSection
            appInfoSection
        }
        .navigationTitle(LS["Settings"])
        .disabled(viewModel.isBusy)
        .overlay {
            if viewModel.isBusy {
                ProgressView()
                    .padding(Constants.UI.Padding.big)
                    .background(.regularMaterial)
                    .cornerRadius(Constants.UI.CornerRadius.normal)
            }
        }
        .onChange(of: focusedField) { newValue in
            if newValue != .weight {
                viewModel.commitWeight()
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(LS["Done"]) { focusedField = nil }
            }
        }
        .alert(
            LS["Settings"],
            isPresented: Binding(
                get: { viewModel.alertMessage != nil },
                set: { if !$0 { viewModel.alertMessage = nil } }
            ),
            presenting: viewModel.alertMessage
        ) { _ in
            Button(LS["Okay"], role: .cancel) {}
        } message: { message in
            Text(message)
        }
        .sheet(item: Binding(
            get: { viewModel.exportedFiles.map { ShareItem(urls: $0) } },
            set: { if $0 == nil { viewModel.exportedFiles = nil } }
        )) { item in
            ShareSheet(urls: item.urls)
        }
        .fileImporter(isPresented: $isImportingBackup, allowedContentTypes: [.data, .json]) { result in
            if case .success(let url) = result {
                viewModel.importBackup(from: url)
            }
        }
    }

    // MARK: - Sections

    private var userSection: some View {
        Section {
            TextField(LS["Settings.Name"], text: $viewModel.name)
                .textContentType(.givenName)
                .focused($focusedField, equals: .name)
            HStack {
                Text(LS["Settings.Weight"])
                Spacer()
                TextField(LS["NotSet"], text: $viewModel.weightText)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .focused($focusedField, equals: .weight)
                    .onSubmit(viewModel.commitWeight)
                Text(viewModel.weightUnitSymbol)
                    .foregroundColor(.secondary)
            }
        } header: {
            Text(LS["Settings.UserSettings"])
        } footer: {
            Text(LS["Settings.UserSettings.Description"])
        }
    }

    private var unitSection: some View {
        Section {
            UnitPicker(title: LS["Settings.DistanceUnit"], preference: UserPreferences.distanceMeasurementType, onChange: viewModel.unitsDidChange)
            UnitPicker(title: LS["Settings.AltitudeUnit"], preference: UserPreferences.altitudeMeasurementType, onChange: viewModel.unitsDidChange)
            UnitPicker(title: LS["Settings.SpeedUnit"], preference: UserPreferences.speedMeasurementType, onChange: viewModel.unitsDidChange)
            UnitPicker(title: LS["Settings.EnergyUnit"], preference: UserPreferences.energyMeasurementType, onChange: viewModel.unitsDidChange)
            UnitPicker(title: LS["Settings.WeightUnit"], preference: UserPreferences.weightMeasurementType, onChange: viewModel.unitsDidChange)
        } header: {
            Text(LS["Settings.UnitPreferences"])
        } footer: {
            Text(LS["Settings.UnitPick.Message"])
        }
    }

    private var recordingSection: some View {
        Section {
            Picker(LS["Settings.StandardWorkoutType"], selection: $viewModel.standardWorkoutType) {
                ForEach(Workout.WorkoutType.selectableCases, id: \.self) { type in
                    Label(type.description, systemImage: type.systemImageName).tag(type)
                }
            }
            Toggle(LS["Settings.MapVisibility"], isOn: $viewModel.shouldShowMap)
            Picker(LS["Settings.GPSAccuracy"], selection: $viewModel.gpsAccuracy) {
                ForEach(viewModel.gpsAccuracyOptions, id: \.title) { option in
                    Text(option.title).tag(option.value)
                }
            }
            Toggle(LS["Settings.DisplayRollingSpeed"], isOn: $viewModel.displayRollingSpeed)
        } header: {
            Text(LS["Settings.RecordingPreferences"])
        } footer: {
            Text(LS["Settings.RecordingPreferences.Message"])
        }
    }

    private var appleHealthSection: some View {
        Section {
            Toggle(LS["Settings.SynchronizeWorkoutsWithAppleHealth"], isOn: Binding(
                get: { viewModel.synchronizeWorkouts },
                set: viewModel.setSynchronizeWorkouts
            ))
            Toggle(LS["Settings.SynchronizeWeightWithAppleHealth"], isOn: Binding(
                get: { viewModel.synchronizeWeight },
                set: viewModel.setSynchronizeWeight
            ))
            Toggle(LS["Settings.AutoImportHealthWorkouts"], isOn: Binding(
                get: { viewModel.automaticallyImportWorkouts },
                set: viewModel.setAutomaticallyImportWorkouts
            ))
            .disabled(!viewModel.synchronizeWorkouts)
            Button(LS["Settings.ImportFromAppleHealth"], action: viewModel.importFromAppleHealth)
            Button(LS["Settings.SyncAll"], action: viewModel.synchronizeAllWorkouts)
                .disabled(!viewModel.synchronizeWorkouts)
        } header: {
            Text(LS["Settings.AppleHealthPreferences"])
        } footer: {
            Text(LS["Settings.AppleHealthPreferences.Message"])
        }
    }

    private var dataSection: some View {
        Section {
            Button(LS["Settings.CreateBackup"], action: viewModel.createBackup)
            Button(LS["Settings.ImportBackupData"]) { isImportingBackup = true }
            Button(LS["Settings.DeleteAllData"], role: .destructive) { isConfirmingDeleteAll = true }
                .confirmationDialog(LS["Settings.DeleteAll.Confirmation.Title"], isPresented: $isConfirmingDeleteAll, titleVisibility: .visible) {
                    Button(LS["Delete"], role: .destructive) {
                        if viewModel.synchronizeWorkouts || viewModel.synchronizeWeight {
                            isAskingToDeleteFromAppleHealth = true
                        } else {
                            viewModel.deleteAllData(alsoFromAppleHealth: false)
                        }
                    }
                    Button(LS["Cancel"], role: .cancel) {}
                } message: {
                    Text(LS["Settings.DeleteAll.Confirmation.Message"])
                }
                .alert(LS["Settings.DeleteAll.AppleHealth.Title"], isPresented: $isAskingToDeleteFromAppleHealth) {
                    Button(LS["Delete"], role: .destructive) { viewModel.deleteAllData(alsoFromAppleHealth: true) }
                    Button(LS["Keep"], role: .cancel) { viewModel.deleteAllData(alsoFromAppleHealth: false) }
                } message: {
                    Text(LS["Settings.DeleteAll.AppleHealth.Message"])
                }
        } header: {
            Text(LS["Settings.DataPreferences"])
        } footer: {
            Text(LS["Settings.DataPreferences.Message"])
        }
    }

    private var supportSection: some View {
        Section(LS["Settings.Support"]) {
            NavigationLink(LS["Settings.TermsOfService"]) {
                PolicyView(type: .termsOfService)
            }
            NavigationLink(LS["Settings.PrivacyPolicy"]) {
                PolicyView(type: .privacyPolicy)
            }
            if let url = URL(string: "mailto:outrun@tadris.de?subject=OutRun") {
                Link(destination: url) {
                    LabeledContent(LS["Settings.Email"], value: "outrun@tadris.de")
                }
            }
        }
    }

    private var appInfoSection: some View {
        Section {
            NavigationLink(LS["Settings.Contribution"]) {
                ContributorsView()
            }
            if let url = URL(string: "https://github.com/timfraedrich/OutRun") {
                Link(destination: url) {
                    LabeledContent(LS["Settings.SourceCode"], value: "github.com")
                }
            }
            LabeledContent(LS["Settings.AppVersion"], value: Config.version)
            LabeledContent(LS["Settings.ReleaseStatus"], value: Config.releaseStatus.rawValue)
        } header: {
            Text(LS["Settings.AppInfo"])
        } footer: {
            Text("ⓒ 2020 Tim Fraedrich")
        }
    }
}

// MARK: - UnitPicker

/// A picker for the unit stored in a `MeasurementUserPreference`, offering the locale's standard unit as default.
private struct UnitPicker<UnitType: Unit>: View {

    let title: String
    let preference: MeasurementUserPreference<UnitType>
    let onChange: () -> Void

    @State private var selectedIndex: Int

    init(title: String, preference: MeasurementUserPreference<UnitType>, onChange: @escaping () -> Void) {
        self.title = title
        self.preference = preference
        self.onChange = onChange
        let index = preference.value.flatMap { value in preference.possibleValues.firstIndex(of: value) } ?? -1
        self._selectedIndex = State(initialValue: index)
    }

    var body: some View {
        Picker(title, selection: $selectedIndex) {
            if let standard = preference.standardLocalValue {
                Text(LS["Standard"] + " (\(standard.symbol))").tag(-1)
            }
            ForEach(Array(preference.possibleValues.enumerated()), id: \.offset) { index, unit in
                Text(MeasurementFormatter().string(from: unit)).tag(index)
            }
        }
        .onChange(of: selectedIndex) { index in
            preference.value = preference.possibleValues.indices.contains(index) ? preference.possibleValues[index] : nil
            onChange()
        }
    }
}

// MARK: - PolicyView

/// Displays the terms of service or the privacy policy as loaded from the server.
private struct PolicyView: View {

    let type: PolicyManager.PolicyType
    @State private var text: String?
    @State private var didFail = false

    var body: some View {
        ScrollView {
            if let text {
                Text(text)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Constants.UI.Padding.normal)
            } else if didFail {
                Text(LS["NoData.Message"])
                    .foregroundColor(.secondary)
                    .padding(Constants.UI.Padding.big)
            } else {
                ProgressView()
                    .padding(Constants.UI.Padding.big)
            }
        }
        .navigationTitle(type.title)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            guard text == nil else { return }
            PolicyManager.query(for: type) { success, _, result in
                if success, let result {
                    text = result
                } else {
                    didFail = true
                }
            }
        }
    }
}

// MARK: - ContributorsView

/// Lists all people who contributed to the app.
private struct ContributorsView: View {

    var body: some View {
        List {
            section(LS["Settings.Contribution.Maintainers"], Contribution.maintainers)
            section(LS["Settings.Contribution.CodeContributors"], Contribution.contributors)
            section(LS["Settings.Contribution.Translators"], Contribution.translators)
        }
        .navigationTitle(LS["Settings.Contribution"])
    }

    @ViewBuilder
    private func section(_ title: String, _ contributors: [Contribution.Contributor]) -> some View {
        if !contributors.isEmpty {
            Section(title) {
                ForEach(contributors, id: \.name) { contributor in
                    if let url = URL(string: contributor.url) {
                        Link(contributor.name, destination: url)
                    } else {
                        Text(contributor.name)
                    }
                }
            }
        }
    }
}
