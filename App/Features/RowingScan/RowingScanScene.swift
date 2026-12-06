//
// joe's workout app, a modified version of OutRun by Tim Fraedrich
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

import PhotosUI
import SwiftUI

/// Adds an indoor rowing workout from a photo of the rowing machine's monitor: the figures are read from the photo and shown for
/// checking before they are filled into the form for a new workout.
struct RowingScanScene: View {

    private enum Phase {
        case waiting
        case scanning
        case read(RowingMonitorReading)
        case failed(Error)
    }

    /// Called with the values read from the photo once the user continues.
    let onScanned: (WorkoutDraft) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var phase: Phase = .waiting
    @State private var photo: UIImage?
    /// When the photo was taken, which is taken as the end of the workout.
    @State private var photoDate: Date = .now
    @State private var showCamera = false
    @State private var pickedPhoto: PhotosPickerItem?

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                content
                    .frame(maxHeight: .infinity)
                buttons
            }
            .padding()
            .background(Color(.systemGroupedBackground))
            .navigationTitle("rowing_scan_title")
            .navigationBarTitleDisplayMode(.inline)
            .closeToolbarItem()
        }
        .fullScreenCover(isPresented: $showCamera) {
            CameraPicker { image in
                showCamera = false
                scan(image, takenAt: .now)
            } onCancel: {
                showCamera = false
            }
            .ignoresSafeArea()
        }
        .onChange(of: pickedPhoto) {
            guard let pickedPhoto else { return }
            Task {
                if let data = try? await pickedPhoto.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                    scan(image, takenAt: RowingMonitorScanner.captureDate(of: data) ?? .now)
                } else {
                    phase = .failed(RowingMonitorScanner.ScanError.unreadableImage)
                }
                self.pickedPhoto = nil
            }
        }
    }

    // MARK: Content

    @ViewBuilder private var content: some View {
        switch phase {
        case .waiting:
            VStack(spacing: 16) {
                Image(systemName: "text.viewfinder")
                    .font(.system(size: 56))
                    .foregroundStyle(.tint)
                Text("rowing_scan_hint")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
            }
        case .scanning:
            VStack(spacing: 16) {
                photoPreview
                ProgressView("rowing_scan_reading")
            }
        case .read(let reading):
            VStack(spacing: 16) {
                photoPreview
                RowingReadingList(reading: reading)
            }
        case .failed(let error):
            VStack(spacing: 16) {
                photoPreview
                Label(error.localizedDescription, systemImage: "exclamationmark.triangle")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder private var photoPreview: some View {
        if let photo {
            Image(uiImage: photo)
                .resizable()
                .scaledToFit()
                .clipShape(.rect(cornerRadius: 16))
                .frame(maxHeight: 260)
        }
    }

    @ViewBuilder private var buttons: some View {
        VStack(spacing: 12) {
            if case .read(let reading) = phase {
                ActionButton("rowing_scan_continue") {
                    onScanned(WorkoutDraft(reading: reading, endingAt: photoDate))
                    dismiss()
                }
            }
            HStack(spacing: 12) {
                if CameraPicker.isAvailable {
                    let titleKey: LocalizedStringKey = photo == nil ? "rowing_scan_take_photo" : "rowing_scan_retake_photo"
                    ActionButton(titleKey, systemImage: "camera", prominent: photo == nil) {
                        showCamera = true
                    }
                }
                PhotosPicker(selection: $pickedPhoto, matching: .images) {
                    Label("rowing_scan_choose_photo", systemImage: "photo.on.rectangle")
                        .frame(maxWidth: .infinity)
                        .bold()
                }
                .buttonStyle(.action)
                .controlSize(.large)
            }
        }
        .disabled(isScanning)
    }

    private var isScanning: Bool {
        if case .scanning = phase { true } else { false }
    }

    // MARK: Scanning

    private func scan(_ image: UIImage, takenAt date: Date) {
        photo = image
        photoDate = date
        phase = .scanning
        Task {
            do {
                phase = .read(try await RowingMonitorScanner.scan(image))
            } catch {
                phase = .failed(error)
            }
        }
    }
}

/// The figures read from the monitor, for checking before they are used.
private struct RowingReadingList: View {

    let reading: RowingMonitorReading

    var body: some View {
        VStack(spacing: 8) {
            figures
            Text("rowing_scan_check_values")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    private var figures: some View {
        VStack(spacing: 0) {
            row("rowing_scan_time") {
                Text(Duration.seconds(reading.elapsedTime), format: .time(pattern: .hourMinuteSecond))
            }
            Divider()
            row("rowing_scan_distance") {
                Text(Measurement(value: reading.distance, unit: UnitLength.meters), format: .measurement(width: .abbreviated, usage: .asProvided))
            }
            if let averagePace = reading.averagePace {
                Divider()
                row("rowing_scan_average_pace") {
                    Text(verbatim: Duration.seconds(averagePace).formatted(.time(pattern: .minuteSecond(padMinuteToLength: 1, fractionalSecondsLength: 1))) + " /500 m")
                }
            }
            if let strokeRate = reading.strokeRate {
                Divider()
                row("rowing_scan_stroke_rate") {
                    Text("rowing_scan_stroke_rate_value_\(strokeRate)")
                }
            }
        }
        .padding(.horizontal, 16)
        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 16))
    }

    private func row(_ titleKey: LocalizedStringKey, @ViewBuilder value: () -> some View) -> some View {
        HStack {
            Text(titleKey)
            Spacer()
            value()
                .monospacedDigit()
                .fontWeight(.semibold)
        }
        .padding(.vertical, 12)
    }
}
