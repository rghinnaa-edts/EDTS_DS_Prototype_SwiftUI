//
//  SkeletonView.swift
//  EDTS_DS_Prototype_SwiftUI
//
//  Created by Rizka Ghinna Auliya on 25/11/26.
//

import SwiftUI
import EDTS_DS_SwiftUI

// MARK: - Config

private enum SkeletonProduct: String, CaseIterable, Identifiable {
    case klik = "Klik"
    case poinku = "Poinku"

    var id: String { rawValue }

    var theme: EDTSColorTheme {
        switch self {
        case .klik: return .klikIDM
        case .poinku: return .poinku
        }
    }

    init(theme: EDTSColorTheme) {
        self = (theme == .poinku) ? .poinku : .klik
    }
}

private enum SkeletonPreviewMode: String, CaseIterable, Identifiable {
    case block = "Block"
    case list = "List Item"
    case modifier = "Modifier"

    var id: String { rawValue }
}

private struct SkeletonConfig: Equatable {
    var product: SkeletonProduct
    var mode: SkeletonPreviewMode = .block

    // Size (Block mode)
    var width: Double = 0
    var height: Double = 60

    // Shape
    var cornerRadius: Double
    var useCustomCorner: Bool = false
    var cornerRadiusTopLeft: Double
    var cornerRadiusTopRight: Double
    var cornerRadiusBottomLeft: Double
    var cornerRadiusBottomRight: Double

    // Colors
    var baseColor: Color? = nil
    var highlightColor: Color? = nil

    // Animation
    var duration: Double
    var isActive: Bool

    init() {
        let library = EDTSSkeleton()

        product = SkeletonProduct(theme: EDTSColor.theme)
        cornerRadius = Double(library.cornerRadius)
        cornerRadiusTopLeft = Double(library.cornerRadius)
        cornerRadiusTopRight = Double(library.cornerRadius)
        cornerRadiusBottomLeft = Double(library.cornerRadius)
        cornerRadiusBottomRight = Double(library.cornerRadius)
        duration = library.duration
        isActive = library.isActive
    }
}

// MARK: - Screen

struct SkeletonView: View {

    @State private var config = SkeletonConfig()
    @State private var showConfig = false
    @State private var reloadID = UUID()

    var body: some View {
        ScrollView {
            preview
                .id(reloadID)
                .padding(16)
                .padding(.top, 24)
        }
        .navigationTitle("Skeleton")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showConfig = true
                } label: {
                    Image(systemName: "gearshape.fill")
                        .foregroundColor(.primary)
                }
            }
        }
        .sheet(isPresented: $showConfig) {
            SkeletonConfigTray(config: $config)
                .configureTraySheetStyle()
        }
        // Restarts the shimmer so duration changes take effect.
        .onChange(of: config) { _ in reloadID = UUID() }
    }

    // MARK: Preview

    @ViewBuilder
    private var preview: some View {
        switch config.mode {
        case .block:
            blockPreview
        case .list:
            listPreview
        case .modifier:
            modifierPreview
        }
    }

    private var blockPreview: some View {
        HStack {
            skeleton
                .frame(
                    width: config.width > 0 ? CGFloat(config.width) : nil,
                    height: CGFloat(config.height)
                )
            if config.width > 0 { Spacer(minLength: 0) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var listPreview: some View {
        VStack(spacing: 20) {
            ForEach(0..<4, id: \.self) { _ in
                HStack(spacing: 12) {
                    skeleton
                        .frame(width: 48, height: 48)
                    VStack(alignment: .leading, spacing: 8) {
                        skeleton
                            .frame(height: 14)
                        skeleton
                            .frame(width: 120, height: 14)
                    }
                }
            }
        }
    }

    private var modifierPreview: some View {
        let defaults = EDTSSkeleton()

        return VStack(alignment: .leading, spacing: 12) {
            ConfigureCaption("Content wrapped with .edtsSkeleton(active:)")

            Text("Loaded content")
                .font(.headline)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(RoundedRectangle(cornerRadius: 8).fill(EDTSColor.blue20))
                .edtsSkeleton(
                    active: config.isActive,
                    cornerRadius: CGFloat(config.cornerRadius),
                    cornerRadiusTopLeft: config.useCustomCorner ? CGFloat(config.cornerRadiusTopLeft) : nil,
                    cornerRadiusTopRight: config.useCustomCorner ? CGFloat(config.cornerRadiusTopRight) : nil,
                    cornerRadiusBottomLeft: config.useCustomCorner ? CGFloat(config.cornerRadiusBottomLeft) : nil,
                    cornerRadiusBottomRight: config.useCustomCorner ? CGFloat(config.cornerRadiusBottomRight) : nil,
                    baseColor: config.baseColor ?? defaults.baseColor,
                    highlightColor: config.highlightColor ?? defaults.highlightColor,
                    duration: config.duration
                )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var skeleton: EDTSSkeleton {
        // Library defaults, so unset (nil) overrides fall back to the theme values.
        let defaults = EDTSSkeleton()

        return EDTSSkeleton(
            cornerRadius: CGFloat(config.cornerRadius),
            cornerRadiusTopLeft: config.useCustomCorner ? CGFloat(config.cornerRadiusTopLeft) : nil,
            cornerRadiusTopRight: config.useCustomCorner ? CGFloat(config.cornerRadiusTopRight) : nil,
            cornerRadiusBottomLeft: config.useCustomCorner ? CGFloat(config.cornerRadiusBottomLeft) : nil,
            cornerRadiusBottomRight: config.useCustomCorner ? CGFloat(config.cornerRadiusBottomRight) : nil,
            baseColor: config.baseColor ?? defaults.baseColor,
            highlightColor: config.highlightColor ?? defaults.highlightColor,
            duration: config.duration,
            isActive: config.isActive
        )
    }
}

// MARK: - Config Tray

private struct SkeletonConfigTray: View {

    @Binding var config: SkeletonConfig

    var body: some View {
        ConfigureTray(title: "Configure Skeleton") {
            ConfigureSection("Theme") {
                ConfigureChipRow(
                    SkeletonProduct.allCases,
                    title: { $0.rawValue },
                    isSelected: { $0 == config.product }
                ) { product in
                    EDTSColor.theme = product.theme
                    config.product = product
                }
            }

            ConfigureSection("Preview") {
                ConfigureChipRow(
                    SkeletonPreviewMode.allCases,
                    title: { $0.rawValue },
                    isSelected: { $0 == config.mode }
                ) { mode in
                    config.mode = mode
                }
                ConfigureToggle("Active", isOn: $config.isActive)
            }

            ConfigureSection("Size") {
                ConfigureSlider("Width (0 = full width)", value: $config.width, range: 0...400)
                    .disabled(config.mode != .block)
                ConfigureSlider("Height", value: $config.height, range: 8...200)
                    .disabled(config.mode != .block)
                ConfigureCaption("Size applies to Block mode only.")
            }

            ConfigureSection("Corner Radius") {
                ConfigureSlider("Corner Radius", value: $config.cornerRadius, range: 0...32)
                    .disabled(config.useCustomCorner)
                    .opacity(config.useCustomCorner ? 0.4 : 1)
                ConfigureToggle("Custom Corners", isOn: $config.useCustomCorner)
                Group {
                    ConfigureSlider("Top Left", value: $config.cornerRadiusTopLeft, range: 0...32)
                    ConfigureSlider("Top Right", value: $config.cornerRadiusTopRight, range: 0...32)
                    ConfigureSlider("Bottom Left", value: $config.cornerRadiusBottomLeft, range: 0...32)
                    ConfigureSlider("Bottom Right", value: $config.cornerRadiusBottomRight, range: 0...32)
                }
                .disabled(!config.useCustomCorner)
                .opacity(config.useCustomCorner ? 1 : 0.4)
            }

            ConfigureSection("Colors") {
                ConfigureColorRow("Base Color", selection: $config.baseColor)
                ConfigureColorRow("Highlight Color", selection: $config.highlightColor)
            }

            ConfigureSection("Animation") {
                ConfigureSlider("Duration (s)", value: $config.duration, range: 0.5...5, step: 0.1, decimals: 1)
            }

            ConfigureButton("Reset to default") {
                config = SkeletonConfig()
            }
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationView {
        SkeletonView()
    }
    .navigationViewStyle(.stack)
}
