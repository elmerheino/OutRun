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
import PhotosUI
import SwiftUI

/// Creates an image of a workout to share: either a square card with the route on a map, or a photo taken with the camera with the
/// route and figures drawn onto it.
struct WorkoutShareScene: View {

    enum Mode: String, CaseIterable, Identifiable {
        case map
        case photo

        var id: String { rawValue }

        var titleKey: LocalizedStringKey {
            switch self {
            case .map: "share_image_mode_map"
            case .photo: "share_image_mode_photo"
            }
        }
    }

    @Environment(UserPreferences.self) private var userPreferences
    @Environment(\.locale) private var locale

    let workout: any WorkoutProtocol
    @State private var mode: Mode
    @State private var content: WorkoutShareContent?
    @State private var mapCard: UIImage?
    @State private var isRenderingMapCard = false
    @State private var photo: UIImage?
    @State private var photoImage: UIImage?
    @State private var showCamera = false
    @State private var pickedPhoto: PhotosPickerItem?

    init(workout: any WorkoutProtocol, mode: Mode) {
        self.workout = workout
        self._mode = State(initialValue: mode)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Picker("share_image_title", selection: $mode) {
                    ForEach(Mode.allCases) { mode in
                        Text(mode.titleKey).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                switch mode {
                case .map: mapPage
                case .photo: photoPage
                }
            }
            .padding()
            .frame(maxHeight: .infinity, alignment: .top)
            .background(Color(.systemGroupedBackground))
            .navigationTitle("share_image_title")
            .navigationBarTitleDisplayMode(.inline)
            .closeToolbarItem()
        }
        .fullScreenCover(isPresented: $showCamera) {
            CameraPicker { image in
                showCamera = false
                usePhoto(image)
            } onCancel: {
                showCamera = false
            }
            .ignoresSafeArea()
        }
        .onChange(of: pickedPhoto) {
            guard let pickedPhoto else { return }
            Task {
                if let data = try? await pickedPhoto.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                    usePhoto(image)
                }
                self.pickedPhoto = nil
            }
        }
        .task {
            let content = WorkoutShareContent(workout: workout, distanceUnit: userPreferences.safeDistanceUnit(for: locale))
            self.content = content
            await renderMapCard(for: content)
        }
    }

    // MARK: Map card

    @ViewBuilder private var mapPage: some View {
        preview(mapCard, aspectRatio: 1)
        if let mapCard {
            shareButton(for: mapCard)
        }
    }

    private func renderMapCard(for content: WorkoutShareContent) async {
        isRenderingMapCard = true
        defer { isRenderingMapCard = false }
        let side = WorkoutMapShareCard.side
        var mapImage: UIImage?
        if content.hasRoute {
            do {
                mapImage = try await StaticWorkoutMapService.generateImage(
                    for: content.workoutID,
                    coordinates: content.coordinates,
                    size: CGSize(width: side, height: side),
                    insets: WorkoutMapShareCard.mapInsets,
                    colorScheme: .dark,
                    tintColor: UIColor(content.type.color).cgColor
                )
            } catch {
                mapImage = nil // the card falls back to the route on a plain background
            }
        }
        mapCard = WorkoutShareRenderer.render(rendered(WorkoutMapShareCard(content: content, mapImage: mapImage)))
    }

    // MARK: Photo

    @ViewBuilder private var photoPage: some View {
        if let photoImage {
            preview(photoImage, aspectRatio: photoImage.size.width / max(photoImage.size.height, 1))
            shareButton(for: photoImage)
            photoButtons(prominent: false)
        } else {
            VStack(spacing: 16) {
                Image(systemName: "camera.viewfinder")
                    .font(.system(size: 56))
                    .foregroundStyle(.tint)
                Text("share_image_photo_hint")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            photoButtons(prominent: true)
        }
    }

    @ViewBuilder
    private func photoButtons(prominent: Bool) -> some View {
        HStack(spacing: 12) {
            if CameraPicker.isAvailable {
                let titleKey: LocalizedStringKey = photo == nil ? "share_image_take_photo" : "share_image_retake_photo"
                ActionButton(titleKey, systemImage: "camera", prominent: prominent) {
                    showCamera = true
                }
            }
            PhotosPicker(selection: $pickedPhoto, matching: .images) {
                Label("share_image_choose_photo", systemImage: "photo.on.rectangle")
                    .frame(maxWidth: .infinity)
                    .bold()
            }
            .buttonStyle(.action)
            .controlSize(.large)
        }
    }

    private func usePhoto(_ image: UIImage) {
        let prepared = image.preparedForSharing()
        photo = prepared
        guard let content else { return }
        photoImage = WorkoutShareRenderer.render(rendered(WorkoutPhotoShareImage(content: content, photo: prepared)))
    }

    // MARK: Helpers

    /// Provides the environment the rendered views need, which they don't inherit from the scene.
    private func rendered(_ view: some View) -> some View {
        view
            .environment(userPreferences)
            .environment(\.locale, locale)
    }

    @ViewBuilder
    private func preview(_ image: UIImage?, aspectRatio: CGFloat) -> some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            } else {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.secondarySystemGroupedBackground))
                    .aspectRatio(aspectRatio, contentMode: .fit)
                    .overlay {
                        if isRenderingMapCard {
                            ProgressView()
                        }
                    }
            }
        }
        .clipShape(.rect(cornerRadius: 20))
        .shadow(color: .black.opacity(0.15), radius: 12, y: 4)
        .frame(maxHeight: .infinity)
    }

    private func shareButton(for image: UIImage) -> some View {
        let title = Text(verbatim: workout.type.description)
        return ShareLink(item: Image(uiImage: image), preview: SharePreview(title, image: Image(uiImage: image))) {
            Label("share", systemImage: "square.and.arrow.up")
                .frame(maxWidth: .infinity)
                .bold()
                .foregroundStyle(.white)
        }
        .buttonStyle(.actionProminent)
        .controlSize(.large)
    }
}
