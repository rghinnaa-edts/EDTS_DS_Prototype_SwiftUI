//
//  ProgressTrackerView.swift
//  EDTS_DS_Prototype_SwiftUI
//
//  Created by Yovita Handayiani on 23/12/26.
//

import SwiftUI
import EDTS_DS_SwiftUI

// MARK: - Config

private enum TrackerProduct: String, CaseIterable, Identifiable {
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

/// Maps to the tracker's `Bool?` flags: nil = follow the theme.
private enum TrackerTriState: String, CaseIterable {
    case themeDefault = "Theme Default"
    case on = "On"
    case off = "Off"

    var value: Bool? {
        switch self {
        case .themeDefault: return nil
        case .on: return true
        case .off: return false
        }
    }
}

private enum TrackerBadgeFontStyleOption: String, CaseIterable {
    case none = "None (name/size/weight)"
    case title = "Title"
    case headline = "Headline"
    case body = "Body"
    case caption = "Caption"

    var font: Font? {
        switch self {
        case .none: return nil
        case .title: return .title
        case .headline: return .headline
        case .body: return .body
        case .caption: return .caption
        }
    }
}

private var sampleTrackerBadgeAttributed: AttributedString {
    var text = AttributedString("x2")
    text.font = .system(size: 10, weight: .heavy)
    text.underlineStyle = .single
    return text
}

private struct TrackerConfig {
    var product: TrackerProduct

    // Progress
    var maxValue: Double = 100
    var limitValue: Double? = nil

    // Mode
    var isLoadingState: Bool = false
    var isIntermittentState: Bool = false
    var intermittentAnimationType: EDTSIntermittentAnimationType = .stretch

    // Fill
    var trackFillTintColor: Color? = nil
    var trackFillTintColorStart: Color? = nil
    var trackFillTintColorEnd: Color? = nil
    var trackFillColorOrientation: EDTSGradientOrientation? = nil

    // Full track
    var trackFullTintColor: Color? = nil
    var trackFullTintColorStart: Color? = nil
    var trackFullTintColorEnd: Color? = nil
    var trackFullColorOrientation: EDTSGradientOrientation? = nil

    // Track
    var trackTintColor: Color? = nil
    var trackTintColorStart: Color? = nil
    var trackTintColorEnd: Color? = nil
    var trackColorOrientation: EDTSGradientOrientation? = nil
    var trackHeight: Double? = nil
    var trackCornerRadius: Double? = nil
    var trackPaddingTop: Double? = nil
    var trackPaddingBottom: Double? = nil
    var trackPaddingLeading: Double? = nil
    var trackPaddingTrailing: Double? = nil

    // Indicator
    var hasIndicator: TrackerTriState = .themeDefault
    var indicatorTintColor: Color? = nil
    var indicatorTintColorStart: Color? = nil
    var indicatorTintColorEnd: Color? = nil
    var indicatorColorOrientation: EDTSGradientOrientation? = nil
    var indicatorSize: Double = 8
    var indicatorCornerRadius: Double? = nil

    // Badge
    var hasBadge: TrackerTriState = .themeDefault
    var badgeLabel: String = ""
    var useBadgeAttributed: Bool = false
    var badgeLabelColor: Color? = nil
    var badgeFontStyle: TrackerBadgeFontStyleOption = .none
    var badgeFontName: String = ""
    var badgeFontSize: Double = 8
    var badgeFontWeight: Font.Weight = .bold
    var badgeTintColor: Color? = nil
    var badgeTintColorStart: Color? = nil
    var badgeTintColorEnd: Color? = nil
    var badgeColorOrientation: EDTSGradientOrientation? = nil
    var badgeSize: Double = 16
    var badgeCornerRadius: Double? = nil
    var badgePaddingTop: Double = 2
    var badgePaddingBottom: Double = 2
    var badgePaddingLeading: Double = 4
    var badgePaddingTrailing: Double = 4

    // Inner shadow (all nil = theme default)
    var trackInnerShadowOpacity: Double? = nil
    var trackInnerShadowRadius: Double? = nil
    var useCustomInnerShadowOffset: Bool = false
    var trackInnerShadowOffsetX: Double = 0
    var trackInnerShadowOffsetY: Double = 1
    var trackInnerShadowColor: Color? = nil

    // Track shadow
    var trackShadowOpacity: Double = 0
    var trackShadowRadius: Double = 3
    var trackShadowOffsetX: Double = 0
    var trackShadowOffsetY: Double = -3
    var trackShadowColor: Color? = nil

    init() {
        product = TrackerProduct(theme: EDTSColor.theme)
    }
}

private let trackerAnimationOptions: [(title: String, value: EDTSIntermittentAnimationType)] = [
    ("Stretch", .stretch),
    ("Fixed", .fixed),
    ("Double Arc", .doubleArc)
]

private let trackerOrientationOptions: [(title: String, value: EDTSGradientOrientation?)] = [
    ("Default", nil),
    ("Horizontal", .horizontal),
    ("Diagonal Up", .diagonalUp)
]

private let trackerBadgeWeightOptions: [(title: String, value: Font.Weight)] = [
    ("Regular", .regular),
    ("Medium", .medium),
    ("Semibold", .semibold),
    ("Bold", .bold),
    ("Heavy", .heavy)
]

// MARK: - Screen

struct ProgressTrackerView: View {

    @State private var config = TrackerConfig()
    @State private var value: Double = 40
    @State private var showConfig = false

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 24) {
                    tracker
                        .padding(.top, 24)

                    if !config.isIntermittentState {
                        VStack(spacing: 12) {
                            Text("Value: \(Int(value))")
                                .font(.footnote.monospacedDigit())
                                .foregroundColor(.secondary)

                            HStack(spacing: 8) {
                                ConfigureButton("-25") { value = max(value - 25, 0) }
                                ConfigureButton("+25") { value += 25 }
                                ConfigureButton("+100") { value += 100 }
                                ConfigureButton("Reset") { value = 0 }
                            }
                        }
                    }
                }
                .padding(16)
            }
        }
        .navigationTitle("Progress Tracker")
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
            TrackerConfigTray(config: $config, value: $value)
                .configureTraySheetStyle()
        }
    }

    private var tracker: some View {
        EDTSProgressTracker(
            trackFillTintColor: config.trackFillTintColor,
            trackFillTintColorStart: config.trackFillTintColorStart,
            trackFillTintColorEnd: config.trackFillTintColorEnd,
            trackFillColorOrientation: config.trackFillColorOrientation,
            trackFullTintColor: config.trackFullTintColor,
            trackFullTintColorStart: config.trackFullTintColorStart,
            trackFullTintColorEnd: config.trackFullTintColorEnd,
            trackFullColorOrientation: config.trackFullColorOrientation,
            value: value,
            maxValue: config.maxValue,
            limitValue: config.limitValue,
            indicatorTintColor: config.indicatorTintColor,
            indicatorTintColorStart: config.indicatorTintColorStart,
            indicatorTintColorEnd: config.indicatorTintColorEnd,
            indicatorColorOrientation: config.indicatorColorOrientation,
            indicatorSize: config.indicatorSize,
            indicatorCornerRadius: config.indicatorCornerRadius ?? -1,
            badgeLabel: config.badgeLabel.isEmpty ? nil : config.badgeLabel,
            badgeLabelAttributed: config.useBadgeAttributed ? sampleTrackerBadgeAttributed : nil,
            badgeLabelColor: config.badgeLabelColor,
            badgeFontStyle: config.badgeFontStyle.font,
            badgeFontName: config.badgeFontName,
            badgeFontSize: config.badgeFontSize,
            badgeFontWeight: config.badgeFontWeight,
            badgeTintColor: config.badgeTintColor,
            badgeTintColorStart: config.badgeTintColorStart,
            badgeTintColorEnd: config.badgeTintColorEnd,
            badgeColorOrientation: config.badgeColorOrientation,
            badgeSize: config.badgeSize,
            badgeCornerRadius: config.badgeCornerRadius ?? -1,
            badgePaddingTop: config.badgePaddingTop,
            badgePaddingBottom: config.badgePaddingBottom,
            badgePaddingLeading: config.badgePaddingLeading,
            badgePaddingTrailing: config.badgePaddingTrailing,
            trackTintColor: config.trackTintColor,
            trackTintColorStart: config.trackTintColorStart,
            trackTintColorEnd: config.trackTintColorEnd,
            trackColorOrientation: config.trackColorOrientation,
            trackHeight: config.trackHeight ?? -1,
            trackCornerRadius: config.trackCornerRadius ?? -1,
            trackPaddingTop: config.trackPaddingTop ?? -1,
            trackPaddingBottom: config.trackPaddingBottom ?? -1,
            trackPaddingLeading: config.trackPaddingLeading ?? -1,
            trackPaddingTrailing: config.trackPaddingTrailing ?? -1,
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
            isHasIndicator: config.hasIndicator.value,
            isHasBadge: config.hasBadge.value,
            isLoadingState: config.isLoadingState,
            isIntermittentState: config.isIntermittentState,
            intermittentAnimationType: config.intermittentAnimationType
        )
    }
}

// MARK: - Reusable controls

/// Slider for an optional value: off = nil (library default), on = custom value.
private struct TrackerOptionalSlider: View {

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

/// Solid color + gradient start / end / orientation, repeated for fill, full track, track, indicator, badge.
private struct TrackerColorGroup: View {

    @Binding var solid: Color?
    @Binding var start: Color?
    @Binding var end: Color?
    @Binding var orientation: EDTSGradientOrientation?

    var body: some View {
        ConfigureColorRow("Solid Color", selection: $solid)
        ConfigureColorRow("Gradient Start", selection: $start)
        ConfigureColorRow("Gradient End", selection: $end)
        ConfigureCaption("Gradient Orientation")
        ConfigureChipRow(
            trackerOrientationOptions,
            title: { $0.title },
            isSelected: { $0.value == orientation }
        ) { orientation = $0.value }
    }
}

// MARK: - Config Tray

private struct TrackerConfigTray: View {

    @Binding var config: TrackerConfig
    @Binding var value: Double

    var body: some View {
        ConfigureTray(title: "Configure Progress Tracker") {
            themeAndProgress
            modeSection
            trackSections
            fillSections
            indicatorSection
            badgeSection
            shadowSections

            ConfigureButton("Reset to default") {
                config = TrackerConfig()
                value = 40
            }
        }
    }

    // MARK: Theme & progress

    @ViewBuilder
    private var themeAndProgress: some View {
        ConfigureSection("Theme") {
            ConfigureChipRow(
                TrackerProduct.allCases,
                title: { $0.rawValue },
                isSelected: { $0 == config.product }
            ) { product in
                EDTSColor.theme = product.theme
                config.product = product
            }
            ConfigureCaption("Poinku hides the indicator and badge and removes track padding by default")
        }

        ConfigureSection("Progress") {
            ConfigureSlider("Value", value: $value, range: 0...1000)
            ConfigureSlider("Max Value (one lap)", value: $config.maxValue, range: 1...200)
            TrackerOptionalSlider(title: "Limit Value", value: $config.limitValue, range: 1...1000, fallback: 300)
            ConfigureCaption("Limit defaults to max value. Above max, the bar laps and the badge counts x2, x3 …")
        }
    }

    // MARK: Mode

    @ViewBuilder
    private var modeSection: some View {
        ConfigureSection("Mode") {
            ConfigureToggle("Loading State", isOn: $config.isLoadingState)
            ConfigureCaption("Single lap, interruptible, and the value is capped at max value")

            ConfigureToggle("Intermittent (indeterminate)", isOn: $config.isIntermittentState)
            Group {
                ConfigureCaption("Animation Type")
                ConfigureChipRow(
                    trackerAnimationOptions,
                    title: { $0.title },
                    isSelected: { $0.value == config.intermittentAnimationType }
                ) { config.intermittentAnimationType = $0.value }
                ConfigureCaption("Double Arc is for the circular loader; the bar shows its normal fill instead")
            }
            .disabled(!config.isIntermittentState)
            .opacity(config.isIntermittentState ? 1 : 0.4)
        }
    }

    // MARK: Track

    @ViewBuilder
    private var trackSections: some View {
        ConfigureSection("Track (Background)") {
            ConfigureCaption("Default is grey20 in Klik, white in Poinku")
            TrackerColorGroup(
                solid: $config.trackTintColor,
                start: $config.trackTintColorStart,
                end: $config.trackTintColorEnd,
                orientation: $config.trackColorOrientation
            )
        }

        ConfigureSection("Track Shape") {
            TrackerOptionalSlider(title: "Height", value: $config.trackHeight, range: 2...32, fallback: 6)
            TrackerOptionalSlider(title: "Corner Radius", value: $config.trackCornerRadius, range: 0...16, fallback: 3)
            ConfigureCaption("Without a custom radius the ends are fully rounded")
            TrackerOptionalSlider(title: "Padding Top", value: $config.trackPaddingTop, range: 0...8, fallback: 1)
            TrackerOptionalSlider(title: "Padding Bottom", value: $config.trackPaddingBottom, range: 0...8, fallback: 1)
            TrackerOptionalSlider(title: "Padding Leading", value: $config.trackPaddingLeading, range: 0...16, fallback: 1)
            TrackerOptionalSlider(title: "Padding Trailing", value: $config.trackPaddingTrailing, range: 0...16, fallback: 1)
        }
    }

    // MARK: Fill

    @ViewBuilder
    private var fillSections: some View {
        ConfigureSection("Fill (Progress)") {
            ConfigureCaption("Default is a sky blue gradient")
            TrackerColorGroup(
                solid: $config.trackFillTintColor,
                start: $config.trackFillTintColorStart,
                end: $config.trackFillTintColorEnd,
                orientation: $config.trackFillColorOrientation
            )
        }

        ConfigureSection("Full Track (Completed Lap)") {
            ConfigureCaption("Shown behind the fill after a lap completes. Default is blue30 in Klik; Poinku uses blue10 only while a limit above max is set.")
            TrackerColorGroup(
                solid: $config.trackFullTintColor,
                start: $config.trackFullTintColorStart,
                end: $config.trackFullTintColorEnd,
                orientation: $config.trackFullColorOrientation
            )
        }
    }

    // MARK: Indicator

    @ViewBuilder
    private var indicatorSection: some View {
        ConfigureSection("Indicator") {
            ConfigureChipRow(
                TrackerTriState.allCases,
                title: { $0.rawValue },
                isSelected: { $0 == config.hasIndicator }
            ) { config.hasIndicator = $0 }

            ConfigureSlider("Size", value: $config.indicatorSize, range: 4...32)
            TrackerOptionalSlider(title: "Corner Radius", value: $config.indicatorCornerRadius, range: 0...16, fallback: 4)
            TrackerColorGroup(
                solid: $config.indicatorTintColor,
                start: $config.indicatorTintColorStart,
                end: $config.indicatorTintColorEnd,
                orientation: $config.indicatorColorOrientation
            )
        }
    }

    // MARK: Badge

    @ViewBuilder
    private var badgeSection: some View {
        ConfigureSection("Badge") {
            ConfigureChipRow(
                TrackerTriState.allCases,
                title: { $0.rawValue },
                isSelected: { $0 == config.hasBadge }
            ) { config.hasBadge = $0 }

            ConfigureCaption("Badge appears once a lap completes. Empty label shows x1, x2 …")
            ConfigureTextField("Label", placeholder: "x1", text: $config.badgeLabel)
                .disabled(config.useBadgeAttributed)
                .opacity(config.useBadgeAttributed ? 0.4 : 1)
            ConfigureToggle("Use Attributed Label", isOn: $config.useBadgeAttributed)
            ConfigureColorRow("Label Color", selection: $config.badgeLabelColor)

            ConfigureCaption("Font Style (name, size & weight only apply with \"None\")")
            ConfigureChipRow(
                TrackerBadgeFontStyleOption.allCases,
                title: { $0.rawValue },
                isSelected: { $0 == config.badgeFontStyle }
            ) { config.badgeFontStyle = $0 }
            ConfigureTextField("Font name", text: $config.badgeFontName)
            ConfigureSlider("Font Size", value: $config.badgeFontSize, range: 6...24)
            ConfigureCaption("Font Weight (ignored with a font name)")
            ConfigureChipRow(
                trackerBadgeWeightOptions,
                title: { $0.title },
                isSelected: { $0.value == config.badgeFontWeight }
            ) { config.badgeFontWeight = $0.value }

            ConfigureSlider("Size (min width & height)", value: $config.badgeSize, range: 8...40)
            TrackerOptionalSlider(title: "Corner Radius", value: $config.badgeCornerRadius, range: 0...20, fallback: 4)
            ConfigureSlider("Padding Top", value: $config.badgePaddingTop, range: 0...16)
            ConfigureSlider("Padding Bottom", value: $config.badgePaddingBottom, range: 0...16)
            ConfigureSlider("Padding Leading", value: $config.badgePaddingLeading, range: 0...16)
            ConfigureSlider("Padding Trailing", value: $config.badgePaddingTrailing, range: 0...16)

            TrackerColorGroup(
                solid: $config.badgeTintColor,
                start: $config.badgeTintColorStart,
                end: $config.badgeTintColorEnd,
                orientation: $config.badgeColorOrientation
            )
        }
    }

    // MARK: Shadows

    @ViewBuilder
    private var shadowSections: some View {
        ConfigureSection("Inner Shadow") {
            ConfigureCaption("Leave everything off for the theme default. Setting any value replaces it with a single inner shadow.")
            TrackerOptionalSlider(
                title: "Opacity",
                value: $config.trackInnerShadowOpacity,
                range: 0...1,
                fallback: 0.1,
                step: 0.05,
                decimals: 2
            )
            TrackerOptionalSlider(title: "Radius", value: $config.trackInnerShadowRadius, range: 0...20, fallback: 2)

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
        ProgressTrackerView()
    }
    .navigationViewStyle(.stack)
}
