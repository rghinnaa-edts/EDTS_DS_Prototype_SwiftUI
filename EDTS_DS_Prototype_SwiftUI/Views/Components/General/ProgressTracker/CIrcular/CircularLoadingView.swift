//
//  CircularLoadingView.swift
//  EDTS_DS_Prototype_SwiftUI
//
//  Created by Yovita Handayiani on 23/12/26.
//

import SwiftUI
import EDTS_DS_SwiftUI

// MARK: - Config

private enum LoadingProduct: String, CaseIterable, Identifiable {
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

private struct LoadingConfig {
    var product: LoadingProduct

    // Progress
    var maxValue: Double = 100

    // Intermittent
    var isIntermittentState: Bool = false
    var intermittentAnimationType: EDTSIntermittentAnimationType = .stretch

    // Shape
    var lineCapStyle: CGLineCap = .round
    var doubleArcGap: Double = 4
    var trackSize: Double = 50
    var trackThickness: Double? = nil
    var trackPaddingTop: Double = 0
    var trackPaddingBottom: Double = 0

    // Fill (progress arc)
    var trackFillTintColor: Color? = nil
    var trackFillTintColorStart: Color? = nil
    var trackFillTintColorEnd: Color? = nil
    var trackFillColorOrientation: EDTSGradientOrientation? = nil

    // Track (background ring)
    var trackTintColor: Color? = nil
    var trackTintColorStart: Color? = nil
    var trackTintColorEnd: Color? = nil
    var trackColorOrientation: EDTSGradientOrientation? = nil

    // Inner shadow (nil = library default: opacity 0.10, radius 2, no offset)
    var trackInnerShadowOpacity: Double? = nil
    var trackInnerShadowRadius: Double? = nil
    var useCustomInnerShadowOffset: Bool = false
    var trackInnerShadowOffsetX: Double = 0
    var trackInnerShadowOffsetY: Double = 1
    var trackInnerShadowColor: Color? = nil

    // Track shadow
    var trackShadowOpacity: Double = 0
    var trackShadowRadius: Double = 0
    var trackShadowOffsetX: Double = 0
    var trackShadowOffsetY: Double = 0
    var trackShadowColor: Color? = nil

    init() {
        product = LoadingProduct(theme: EDTSColor.theme)
    }
}

private let loadingAnimationOptions: [(title: String, value: EDTSIntermittentAnimationType)] = [
    ("Stretch", .stretch),
    ("Fixed", .fixed),
    ("Double Arc", .doubleArc)
]

private let loadingLineCapOptions: [(title: String, value: CGLineCap)] = [
    ("Round", .round),
    ("Butt", .butt),
    ("Square", .square)
]

private let loadingOrientationOptions: [(title: String, value: EDTSGradientOrientation?)] = [
    ("Default", nil),
    ("Horizontal", .horizontal),
    ("Vertical", .vertical),
    ("Diagonal Up", .diagonalUp),
    ("Diagonal Down", .diagonalDown)
]

// MARK: - Screen

struct CircularLoadingView: View {

    @State private var config = LoadingConfig()
    @State private var value: Double = 65
    @State private var showConfig = false

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 32) {
                    loading
                        .padding(.top, 24)

                    if !config.isIntermittentState {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Value")
                                    .font(.subheadline)
                                Spacer()
                                Text(String(format: "%.0f / %.0f", value, config.maxValue))
                                    .font(.footnote.monospacedDigit())
                                    .foregroundColor(.secondary)
                            }
                            Slider(value: $value, in: 0...config.maxValue)
                        }
                        .padding(.horizontal, 16)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(16)
            }
        }
        .navigationTitle("Circular Loading")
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
            LoadingConfigTray(config: $config, value: $value)
                .configureTraySheetStyle()
        }
    }

    private var loading: some View {
        EDTSCircularLoading(
            value: value,
            maxValue: config.maxValue,
            lineCapStyle: config.lineCapStyle,
            doubleArcGap: config.doubleArcGap,
            trackFillTintColor: config.trackFillTintColor,
            trackFillTintColorStart: config.trackFillTintColorStart,
            trackFillTintColorEnd: config.trackFillTintColorEnd,
            trackFillColorOrientation: config.trackFillColorOrientation,
            trackSize: config.trackSize,
            trackThickness: config.trackThickness ?? -1,
            trackTintColor: config.trackTintColor,
            trackTintColorStart: config.trackTintColorStart,
            trackTintColorEnd: config.trackTintColorEnd,
            trackColorOrientation: config.trackColorOrientation,
            trackPaddingTop: config.trackPaddingTop,
            trackPaddingBottom: config.trackPaddingBottom,
            trackInnerShadowOpacity: config.trackInnerShadowOpacity,
            trackInnerShadowRadius: config.trackInnerShadowRadius,
            trackInnerShadowOffset: config.useCustomInnerShadowOffset
                ? CGSize(width: config.trackInnerShadowOffsetX, height: config.trackInnerShadowOffsetY)
                : nil,
            trackInnerShadowColor: config.trackInnerShadowColor,
            trackShadowOpacity: config.trackShadowOpacity,
            trackShadowRadius: config.trackShadowRadius,
            trackShadowOffset: CGSize(width: config.trackShadowOffsetX, height: config.trackShadowOffsetY),
            trackShadowColor: config.trackShadowColor,
            isIntermittentState: config.isIntermittentState,
            intermittentAnimationType: config.intermittentAnimationType
        )
    }
}

// MARK: - Reusable controls

/// Slider for an optional value: off = nil (library default), on = custom value.
private struct LoadingOptionalSlider: View {

    let title: String
    @Binding var value: Double?
    let range: ClosedRange<Double>
    let fallback: Double
    var step: Double = 1
    var decimals: Int = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ConfigureToggle("Custom \(title)", isOn: Binding(
                get: { value != nil },
                set: { value = $0 ? fallback : nil }
            ))

            if value != nil {
                ConfigureSlider(title, value: Binding(
                    get: { value ?? fallback },
                    set: { value = $0 }
                ), range: range, step: step, decimals: decimals)
            }
        }
    }
}

// MARK: - Config Tray

private struct LoadingConfigTray: View {

    @Binding var config: LoadingConfig
    @Binding var value: Double

    var body: some View {
        ConfigureTray(title: "Configure Circular Loading") {
            themeAndProgress
            animationSection
            shapeSection
            colorSections
            shadowSections

            ConfigureButton("Reset to default") {
                config = LoadingConfig()
                value = 65
            }
        }
    }

    // MARK: Theme & progress

    @ViewBuilder
    private var themeAndProgress: some View {
        ConfigureSection("Theme") {
            ConfigureChipRow(
                LoadingProduct.allCases,
                title: { $0.rawValue },
                isSelected: { $0 == config.product }
            ) { product in
                EDTSColor.theme = product.theme
                config.product = product
            }
        }

        ConfigureSection("Progress") {
            ConfigureCaption("Ignored while intermittent is on. Values above max are clamped.")
            ConfigureSlider("Max Value", value: $config.maxValue, range: 1...200)
            ConfigureSlider("Value", value: $value, range: 0...config.maxValue)
        }
    }

    // MARK: Animation

    @ViewBuilder
    private var animationSection: some View {
        ConfigureSection("Intermittent") {
            ConfigureToggle("Intermittent (indeterminate)", isOn: $config.isIntermittentState)

            Group {
                ConfigureCaption("Animation Type")
                ConfigureChipRow(
                    loadingAnimationOptions,
                    title: { $0.title },
                    isSelected: { $0.value == config.intermittentAnimationType }
                ) { config.intermittentAnimationType = $0.value }

                if config.intermittentAnimationType == .doubleArc {
                    ConfigureSlider("Double Arc Gap", value: $config.doubleArcGap, range: 0...16)
                    ConfigureCaption("Double arc hides the track and inner shadow; the inner arc disappears if the ring is too small")
                }
            }
            .disabled(!config.isIntermittentState)
            .opacity(config.isIntermittentState ? 1 : 0.4)
        }
    }

    // MARK: Shape

    @ViewBuilder
    private var shapeSection: some View {
        ConfigureSection("Shape") {
            ConfigureSlider("Size", value: $config.trackSize, range: 16...200)
            LoadingOptionalSlider(title: "Thickness", value: $config.trackThickness, range: 1...30, fallback: 6)

            ConfigureCaption("Line Cap")
            ConfigureChipRow(
                loadingLineCapOptions,
                title: { $0.title },
                isSelected: { $0.value == config.lineCapStyle }
            ) { config.lineCapStyle = $0.value }

            ConfigureSlider("Padding Top (outer edge inset)", value: $config.trackPaddingTop, range: 0...20)
            ConfigureSlider("Padding Bottom (inner edge inset)", value: $config.trackPaddingBottom, range: 0...20)
        }
    }

    // MARK: Colors

    @ViewBuilder
    private var colorSections: some View {
        ConfigureSection("Fill (Progress Arc)") {
            ConfigureCaption("Default is a sky blue gradient")
            ConfigureColorRow("Solid Color", selection: $config.trackFillTintColor)
            ConfigureColorRow("Gradient Start", selection: $config.trackFillTintColorStart)
            ConfigureColorRow("Gradient End", selection: $config.trackFillTintColorEnd)
            ConfigureCaption("Gradient Orientation")
            ConfigureChipRow(
                loadingOrientationOptions,
                title: { $0.title },
                isSelected: { $0.value == config.trackFillColorOrientation }
            ) { config.trackFillColorOrientation = $0.value }
        }

        ConfigureSection("Track (Background Ring)") {
            ConfigureCaption("Default is solid grey20")
            ConfigureColorRow("Solid Color", selection: $config.trackTintColor)
            ConfigureColorRow("Gradient Start", selection: $config.trackTintColorStart)
            ConfigureColorRow("Gradient End", selection: $config.trackTintColorEnd)
            ConfigureCaption("Gradient Orientation")
            ConfigureChipRow(
                loadingOrientationOptions,
                title: { $0.title },
                isSelected: { $0.value == config.trackColorOrientation }
            ) { config.trackColorOrientation = $0.value }
        }
    }

    // MARK: Shadows

    @ViewBuilder
    private var shadowSections: some View {
        ConfigureSection("Inner Shadow") {
            ConfigureCaption("Always on by default (opacity 0.10, radius 2). Set opacity to 0 to remove it.")
            LoadingOptionalSlider(
                title: "Opacity",
                value: $config.trackInnerShadowOpacity,
                range: 0...1,
                fallback: 0.1,
                step: 0.05,
                decimals: 2
            )
            LoadingOptionalSlider(title: "Radius", value: $config.trackInnerShadowRadius, range: 0...20, fallback: 2)

            ConfigureToggle("Custom Offset", isOn: $config.useCustomInnerShadowOffset)
            Group {
                ConfigureSlider("Offset X", value: $config.trackInnerShadowOffsetX, range: -10...10)
                ConfigureSlider("Offset Y", value: $config.trackInnerShadowOffsetY, range: -10...10)
            }
            .disabled(!config.useCustomInnerShadowOffset)
            .opacity(config.useCustomInnerShadowOffset ? 1 : 0.4)

            ConfigureColorRow("Color (default black)", selection: $config.trackInnerShadowColor)
        }

        ConfigureSection("Track Shadow") {
            ConfigureCaption("Opacity must be above 0 for the shadow to render; without a color it is clear")
            ConfigureSlider("Opacity", value: $config.trackShadowOpacity, range: 0...1, step: 0.05, decimals: 2)
            ConfigureSlider("Radius", value: $config.trackShadowRadius, range: 0...30)
            ConfigureSlider("Offset X", value: $config.trackShadowOffsetX, range: -20...20)
            ConfigureSlider("Offset Y", value: $config.trackShadowOffsetY, range: -20...20)
            ConfigureColorRow("Shadow Color", selection: $config.trackShadowColor)
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationView {
        CircularLoadingView()
    }
    .navigationViewStyle(.stack)
}
