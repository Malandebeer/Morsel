import PhotosUI
import SwiftUI
import UIKit

struct CaptureView: View {
    @Environment(AppModel.self) private var app
    @State private var pickerItem: PhotosPickerItem?
    @State private var showCamera = false
    @State private var isEstimating = false
    @State private var previewImage: UIImage?
    @State private var status = "Point at a plate. Estimates stay on device."

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text("Snap")
                    .font(.system(size: 40, weight: .semibold, design: .serif))
                    .foregroundStyle(MorselTheme.parchment)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 12)

                ZStack {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(MorselTheme.moss.opacity(0.35))
                        .overlay {
                            RoundedRectangle(cornerRadius: 28, style: .continuous)
                                .strokeBorder(MorselTheme.parchment.opacity(0.12), lineWidth: 1)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 360)

                    if let previewImage {
                        Image(uiImage: previewImage)
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: .infinity)
                            .frame(height: 360)
                            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                    } else {
                        VStack(spacing: 12) {
                            Image(systemName: "viewfinder")
                                .font(.system(size: 44, weight: .light))
                                .foregroundStyle(MorselTheme.leaf)
                            Text("Frame the meal")
                                .font(MorselTheme.title)
                                .foregroundStyle(MorselTheme.parchment)
                            Text(status)
                                .font(MorselTheme.body)
                                .foregroundStyle(MorselTheme.stone)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 28)
                        }
                    }

                    if isEstimating {
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .fill(.black.opacity(0.45))
                            .overlay {
                                VStack(spacing: 12) {
                                    ProgressView()
                                        .tint(MorselTheme.parchment)
                                    Text("Estimating on device…")
                                        .font(MorselTheme.body)
                                        .foregroundStyle(MorselTheme.parchment)
                                }
                            }
                            .frame(height: 360)
                    }
                }

                HStack(spacing: 12) {
                    Button {
                        showCamera = true
                    } label: {
                        Label("Camera", systemImage: "camera.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(MorselPrimaryButtonStyle())

                    PhotosPicker(selection: $pickerItem, matching: .images) {
                        Label("Library", systemImage: "photo.on.rectangle")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(MorselSecondaryButtonStyle())
                }

                Text("No cloud vision. Vision + local USDA-style library. Accuracy varies — always review.")
                    .font(MorselTheme.caption)
                    .foregroundStyle(MorselTheme.stone)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Spacer(minLength: 0)
            }
            .morselScreenPadding()
            .navigationBarHidden(true)
            .fullScreenCover(isPresented: $showCamera) {
                CameraPicker { image in
                    showCamera = false
                    if let image {
                        Task { await runEstimate(image) }
                    }
                }
                .ignoresSafeArea()
            }
            .onChange(of: pickerItem) { _, item in
                guard let item else { return }
                Task {
                    if let data = try? await item.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        await runEstimate(image)
                    }
                }
            }
        }
    }

    private func runEstimate(_ image: UIImage) async {
        previewImage = image
        if !app.purchases.isUnlocked {
            status = "Unlock Morsel to save estimates — preview still runs."
            app.showPaywall = true
        }
        isEstimating = true
        status = "Reading the plate…"
        let result = await app.estimator.estimate(image: image, database: app.nutrition)
        isEstimating = false
        app.captureImage = image
        app.pendingEstimate = result
        status = result.confidenceLabel
    }
}
