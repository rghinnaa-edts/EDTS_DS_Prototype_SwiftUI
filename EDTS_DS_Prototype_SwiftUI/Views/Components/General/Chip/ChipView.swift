//
//  ChipView.swift
//  EDTS_DS_Prototype_SwiftUI
//
//  Created by Yovita Handayiani on 15/12/26.
//

import SwiftUI
import EDTS_DS_SwiftUI

// MARK: - Config

private enum ChipProduct: String, CaseIterable, Identifiable {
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

private enum ChipFontStyleOption: String, CaseIterable {
    case none = "Default"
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

private var sampleChipAttributedText: AttributedString {
    var text = AttributedString("Attributed Chip")
    if let range = text.range(of: "Chip") {
        text[range].font = .system(size: 14, weight: .bold)
        text[range].underlineStyle = .single
    }
    return text
}

private struct ChipConfig: Equatable {
    var product: ChipProduct

    // Text
    var text: String = "Chip"
    var useAttributedText: Bool = false
    var textColor: Color? = nil
    var textColorActive: Color? = nil

    // Font
    var fontStyle: ChipFontStyleOption = .none
    var fontName: String = ""
    var fontSize: Double = 0
    var fontWeight: String = ""

    // Background (inactive)
    var bgColor: Color? = nil
    var bgColorStart: Color? = nil
    var bgColorEnd: Color? = nil
    var bgColorOrientation: Orientation? = nil

    // Background (active)
    var bgColorActive: Color? = nil
    var bgColorActiveStart: Color? = nil
    var bgColorActiveEnd: Color? = nil
    var bgColorActiveOrientation: Orientation? = nil

    // Leading icon
    var iconLeading: String? = nil
    var iconTintColorLeading: Color? = nil
    var iconTintColorLeadingActive: Color? = nil
    var iconBgColorLeading: Color? = nil
    var iconBgColorLeadingActive: Color? = nil
    var leadingIconTappable: Bool = false

    // Trailing icon
    var iconTrailing: String? = nil
    var iconTintColorTrailing: Color? = nil
    var iconTintColorTrailingActive: Color? = nil
    var iconBgColorTrailing: Color? = nil
    var iconBgColorTrailingActive: Color? = nil
    var trailingIconTappable: Bool = false

    // Icon general
    var iconSize: Double = 0
    var iconSpacing: Double = 0
    var iconPadding: Double = 0

    // Border
    var borderWidth: Double = 0
    var borderWidthActive: Double = 0
    var borderColor: Color? = nil
    var borderColorActive: Color? = nil

    // Container
    var cornerRadius: Double = 0

    // Shadow (inactive)
    var shadowOpacity: Double = 0
    var shadowRadius: Double = 0
    var shadowOffsetX: Double = 0
    var shadowOffsetY: Double = 0
    var shadowColor: Color? = nil

    // Shadow (active)
    var shadowOpacityActive: Double = 0
    var shadowRadiusActive: Double = 0
    var shadowOffsetActiveX: Double = 0
    var shadowOffsetActiveY: Double = 0
    var shadowColorActive: Color? = nil

    // Padding
    var paddingTop: Double? = nil
    var paddingBottom: Double? = nil
    var paddingLeading: Double? = nil
    var paddingTrailing: Double? = nil

    init() {
        product = ChipProduct(theme: EDTSColor.theme)
    }
}

private let chipFontWeightOptions: [(title: String, value: String)] = [
    ("Default", ""),
    ("Regular", "regular"),
    ("Medium", "medium"),
    ("Semibold", "semibold"),
    ("Bold", "bold")
]

private let chipOrientationOptions: [(title: String, value: Orientation?)] = [
    ("Default", nil),
    ("Vertical", .vertical),
    ("Horizontal", .horizontal)
]

private let chipIconOptions: [(title: String, value: String?)] = [
    ("None", nil),
    ("Star", "star.fill"),
    ("Heart", "heart.fill"),
    ("Plus", "plus"),
    ("Xmark", "xmark"),
    ("Bell", "bell.fill")
]

// MARK: - Screen

struct ChipView: View {

    @State private var config = ChipConfig()
    @State private var isActive = false
    @State private var showConfig = false
    @State private var reloadID = UUID()

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                chip
                    .id(reloadID)
                    .padding(16)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 24)
            }
        }
        .navigationTitle("Chip")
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
            ChipConfigTray(config: $config, isActive: $isActive)
                .configureTraySheetStyle()
        }
        .onChange(of: config) { _ in reloadID = UUID() }
    }

    private var chip: some View {
        EDTSChip(
            text: config.text,
            textAttributed: config.useAttributedText ? sampleChipAttributedText : nil,
            textColor: config.textColor,
            textColorActive: config.textColorActive,
            fontStyle: config.fontStyle.font,
            fontName: config.fontName,
            fontSize: config.fontSize,
            fontWeight: config.fontWeight,
            bgColor: config.bgColor,
            bgColorStart: config.bgColorStart,
            bgColorEnd: config.bgColorEnd,
            bgColorOrientation: config.bgColorOrientation,
            bgColorActive: config.bgColorActive,
            bgColorActiveStart: config.bgColorActiveStart,
            bgColorActiveEnd: config.bgColorActiveEnd,
            bgColorActiveOrientation: config.bgColorActiveOrientation,
            iconLeading: config.iconLeading.map { Image(systemName: $0) },
            iconTintColorLeading: config.iconTintColorLeading,
            iconTintColorLeadingActive: config.iconTintColorLeadingActive,
            iconBgColorLeading: config.iconBgColorLeading,
            iconBgColorLeadingActive: config.iconBgColorLeadingActive,
            iconTrailing: config.iconTrailing.map { Image(systemName: $0) },
            iconTintColorTrailing: config.iconTintColorTrailing,
            iconTintColorTrailingActive: config.iconTintColorTrailingActive,
            iconBgColorTrailing: config.iconBgColorTrailing,
            iconBgColorTrailingActive: config.iconBgColorTrailingActive,
            iconSize: config.iconSize,
            iconSpacing: config.iconSpacing,
            iconPadding: config.iconPadding,
            cornerRadius: config.cornerRadius,
            borderWidth: config.borderWidth,
            borderWidthActive: config.borderWidthActive,
            borderColor: config.borderColor,
            borderColorActive: config.borderColorActive,
            shadowOpacity: config.shadowOpacity,
            shadowOpacityActive: config.shadowOpacityActive,
            shadowRadius: config.shadowRadius,
            shadowRadiusActive: config.shadowRadiusActive,
            shadowOffset: CGSize(width: config.shadowOffsetX, height: config.shadowOffsetY),
            shadowOffsetActive: CGSize(width: config.shadowOffsetActiveX, height: config.shadowOffsetActiveY),
            shadowColor: config.shadowColor,
            shadowColorActive: config.shadowColorActive,
            paddingTop: config.paddingTop,
            paddingBottom: config.paddingBottom,
            paddingLeading: config.paddingLeading,
            paddingTrailing: config.paddingTrailing,
            isActive: isActive,
            onTapChip: { isActive.toggle() },
            onTapLeadingIcon: config.leadingIconTappable ? { print("Leading icon tapped") } : nil,
            onTapTrailingIcon: config.trailingIconTappable ? { print("Trailing icon tapped") } : nil
        )
    }
}

// MARK: - Reusable controls

/// Slider for an optional value: off = nil (library default), on = custom value.
private struct ChipOptionalSlider: View {

    let title: String
    @Binding var value: Double?
    let range: ClosedRange<Double>
    let fallback: Double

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
                ), range: range)
            }
        }
    }
}

// MARK: - Config Tray

private struct ChipConfigTray: View {

    @Binding var config: ChipConfig
    @Binding var isActive: Bool

    var body: some View {
        ConfigureTray(title: "Configure Chip") {
            variantSection
            textSection
            fontSection
            backgroundSection
            backgroundActiveSection
            iconGeneralSection
            leadingIconSection
            trailingIconSection
            borderSection
            containerSection
            paddingSection
            shadowSection
            shadowActiveSection

            ConfigureButton("Reset to default") {
                config = ChipConfig()
                isActive = false
            }
        }
    }

    // MARK: Variant

    @ViewBuilder
    private var variantSection: some View {
        ConfigureSection("Theme") {
            ConfigureChipRow(
                ChipProduct.allCases,
                title: { $0.rawValue },
                isSelected: { $0 == config.product }
            ) { product in
                EDTSColor.theme = product.theme
                config.product = product
            }
        }

        ConfigureSection("State") {
            ConfigureToggle("Active", isOn: $isActive)
            ConfigureCaption("Tapping the chip in the preview also toggles this")
        }
    }

    // MARK: Text

    @ViewBuilder
    private var textSection: some View {
        ConfigureSection("Text") {
            ConfigureTextField("Text", placeholder: "Chip", text: $config.text)
                .disabled(config.useAttributedText)
                .opacity(config.useAttributedText ? 0.4 : 1)
            ConfigureToggle("Use Attributed Text", isOn: $config.useAttributedText)
            ConfigureColorRow("Text Color", selection: $config.textColor)
            ConfigureColorRow("Text Color (Active)", selection: $config.textColorActive)
        }
    }

    // MARK: Font

    @ViewBuilder
    private var fontSection: some View {
        ConfigureSection("Font") {
            ConfigureCaption("Font Style (overrides name, size & weight)")
            ConfigureChipRow(
                ChipFontStyleOption.allCases,
                title: { $0.rawValue },
                isSelected: { $0 == config.fontStyle }
            ) { config.fontStyle = $0 }

            ConfigureTextField("Font name", text: $config.fontName)
            ConfigureSlider("Font Size (0 = default)", value: $config.fontSize, range: 0...32)
            ConfigureCaption("Font Weight")
            ConfigureChipRow(
                chipFontWeightOptions,
                title: { $0.title },
                isSelected: { $0.value == config.fontWeight }
            ) { config.fontWeight = $0.value }
        }
    }

    // MARK: Background

    @ViewBuilder
    private var backgroundSection: some View {
        ConfigureSection("Background (Inactive)") {
            ConfigureColorRow("Background Color", selection: $config.bgColor)
            ConfigureCaption("Gradient replaces the solid background")
            ConfigureColorRow("Gradient Start", selection: $config.bgColorStart)
            ConfigureColorRow("Gradient End", selection: $config.bgColorEnd)
            ConfigureCaption("Gradient Orientation (default is horizontal)")
            ConfigureChipRow(
                chipOrientationOptions,
                title: { $0.title },
                isSelected: { $0.value == config.bgColorOrientation }
            ) { config.bgColorOrientation = $0.value }
        }
    }

    @ViewBuilder
    private var backgroundActiveSection: some View {
        ConfigureSection("Background (Active)") {
            ConfigureColorRow("Background Color", selection: $config.bgColorActive)
            ConfigureCaption("Gradient replaces the solid background")
            ConfigureColorRow("Gradient Start", selection: $config.bgColorActiveStart)
            ConfigureColorRow("Gradient End", selection: $config.bgColorActiveEnd)
            ConfigureCaption("Gradient Orientation (default is horizontal)")
            ConfigureChipRow(
                chipOrientationOptions,
                title: { $0.title },
                isSelected: { $0.value == config.bgColorActiveOrientation }
            ) { config.bgColorActiveOrientation = $0.value }
        }
    }

    // MARK: Icons

    @ViewBuilder
    private var iconGeneralSection: some View {
        ConfigureSection("Icon") {
            ConfigureSlider("Icon Size (0 = default)", value: $config.iconSize, range: 0...48)
            ConfigureSlider("Icon Spacing (0 = default)", value: $config.iconSpacing, range: 0...32)
            ConfigureSlider("Icon Padding (0 = default)", value: $config.iconPadding, range: 0...16)
        }
    }

    @ViewBuilder
    private var leadingIconSection: some View {
        ConfigureSection("Leading Icon") {
            ConfigureChipRow(
                chipIconOptions,
                title: { $0.title },
                isSelected: { $0.value == config.iconLeading }
            ) { config.iconLeading = $0.value }

            ConfigureToggle("Icon Tappable", isOn: $config.leadingIconTappable)
            ConfigureColorRow("Tint Color", selection: $config.iconTintColorLeading)
            ConfigureColorRow("Tint Color (Active)", selection: $config.iconTintColorLeadingActive)
            ConfigureColorRow("Badge Background", selection: $config.iconBgColorLeading)
            ConfigureColorRow("Badge Background (Active)", selection: $config.iconBgColorLeadingActive)
        }
    }

    @ViewBuilder
    private var trailingIconSection: some View {
        ConfigureSection("Trailing Icon") {
            ConfigureChipRow(
                chipIconOptions,
                title: { $0.title },
                isSelected: { $0.value == config.iconTrailing }
            ) { config.iconTrailing = $0.value }

            ConfigureToggle("Icon Tappable", isOn: $config.trailingIconTappable)
            ConfigureColorRow("Tint Color", selection: $config.iconTintColorTrailing)
            ConfigureColorRow("Tint Color (Active)", selection: $config.iconTintColorTrailingActive)
            ConfigureColorRow("Badge Background", selection: $config.iconBgColorTrailing)
            ConfigureColorRow("Badge Background (Active)", selection: $config.iconBgColorTrailingActive)
        }
    }

    // MARK: Border

    @ViewBuilder
    private var borderSection: some View {
        ConfigureSection("Border") {
            ConfigureSlider("Border Width (0 = default)", value: $config.borderWidth, range: 0...8)
            ConfigureSlider("Border Width Active (0 = default)", value: $config.borderWidthActive, range: 0...8)
            ConfigureColorRow("Border Color", selection: $config.borderColor)
            ConfigureColorRow("Border Color (Active)", selection: $config.borderColorActive)
        }
    }

    // MARK: Container

    @ViewBuilder
    private var containerSection: some View {
        ConfigureSection("Container") {
            ConfigureSlider("Corner Radius (0 = capsule)", value: $config.cornerRadius, range: 0...32)
        }
    }

    // MARK: Padding

    @ViewBuilder
    private var paddingSection: some View {
        ConfigureSection("Padding") {
            ChipOptionalSlider(title: "Top", value: $config.paddingTop, range: 0...32, fallback: 4)
            ChipOptionalSlider(title: "Bottom", value: $config.paddingBottom, range: 0...32, fallback: 4)
            ChipOptionalSlider(title: "Leading", value: $config.paddingLeading, range: 0...32, fallback: 8)
            ChipOptionalSlider(title: "Trailing", value: $config.paddingTrailing, range: 0...32, fallback: 8)
        }
    }

    // MARK: Shadow

    @ViewBuilder
    private var shadowSection: some View {
        ConfigureSection("Shadow (Inactive)") {
            ConfigureCaption("Shadow is only visible once a shadow color is selected")
            ConfigureSlider("Opacity", value: $config.shadowOpacity, range: 0...1, step: 0.05, decimals: 2)
            ConfigureSlider("Radius", value: $config.shadowRadius, range: 0...30)
            ConfigureSlider("Offset X", value: $config.shadowOffsetX, range: -20...20)
            ConfigureSlider("Offset Y", value: $config.shadowOffsetY, range: -20...20)
            ConfigureColorRow("Shadow Color", selection: $config.shadowColor)
        }
    }

    @ViewBuilder
    private var shadowActiveSection: some View {
        ConfigureSection("Shadow (Active)") {
            ConfigureCaption("0 or no color falls back to the inactive shadow values")
            ConfigureSlider("Opacity", value: $config.shadowOpacityActive, range: 0...1, step: 0.05, decimals: 2)
            ConfigureSlider("Radius", value: $config.shadowRadiusActive, range: 0...30)
            ConfigureSlider("Offset X", value: $config.shadowOffsetActiveX, range: -20...20)
            ConfigureSlider("Offset Y", value: $config.shadowOffsetActiveY, range: -20...20)
            ConfigureColorRow("Shadow Color", selection: $config.shadowColorActive)
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationView {
        ChipView()
    }
    .navigationViewStyle(.stack)
}
