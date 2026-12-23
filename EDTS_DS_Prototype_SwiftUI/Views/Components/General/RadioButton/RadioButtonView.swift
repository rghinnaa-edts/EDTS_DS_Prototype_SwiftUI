//
//  RadioButtonView.swift
//  EDTS_DS_Prototype_SwiftUI
//
//  Created by Yovita Handayiani on 23/12/26.
//

import SwiftUI
import EDTS_DS_SwiftUI

// MARK: - Config

private enum RadioProduct: String, CaseIterable, Identifiable {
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

private enum RadioFontStyleOption: String, CaseIterable {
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

private func sampleRadioAttributed(_ text: String, boldWord: String) -> AttributedString {
    var result = AttributedString(text)
    if let range = result.range(of: boldWord) {
        result[range].font = .system(size: 14, weight: .bold)
        result[range].underlineStyle = .single
    }
    return result
}

private struct RadioConfig: Equatable {
    var product: RadioProduct
    var state: EDTSSelectionState = .default

    // Title
    var title: String = "Title radio button"
    var useTitleAttributed: Bool = false
    var titleFontStyle: RadioFontStyleOption = .none
    var titleFontName: String = ""
    var titleFontSize: Double = 0
    var titleFontWeight: String? = nil
    var titleColorActive: Color? = nil
    var titleColorInactive: Color? = nil

    // Description
    var desc: String = "Body text goes here"
    var useDescAttributed: Bool = false
    var descFontStyle: RadioFontStyleOption = .none
    var descFontName: String = ""
    var descFontSize: Double = 0
    var descFontWeight: String? = nil
    var descColorActive: Color? = nil
    var descColorInactive: Color? = nil

    // Icon (nil on both = default bullet)
    var iconActive: String? = nil
    var iconInactive: String? = nil
    var iconTintColorActive: Color? = nil
    var iconTintColorInactive: Color? = nil
    var iconPadding: Double = 0

    // Box
    var iconBgColorActive: Color? = nil
    var iconBgColorInactive: Color? = nil
    var boxSize: Double? = nil

    // Spacing
    var spacing: Double? = nil
    var textSpacing: Double? = nil

    // Border
    var borderWidth: Double? = nil
    var borderColorActive: Color? = nil
    var borderColorInactive: Color? = nil

    // Padding
    var paddingTop: Double = 0
    var paddingBottom: Double = 0
    var paddingLeading: Double = 0
    var paddingTrailing: Double = 0

    init() {
        product = RadioProduct(theme: EDTSColor.theme)
    }
}

private let radioStateOptions: [(title: String, value: EDTSSelectionState)] = [
    ("Default", .default),
    ("Disabled", .disabled)
]

private let radioFontWeightOptions: [(title: String, value: String?)] = [
    ("Default", nil),
    ("Regular", "regular"),
    ("Medium", "medium"),
    ("Semibold", "semibold"),
    ("Bold", "bold")
]

private let radioActiveIconOptions: [(title: String, value: String?)] = [
    ("Bullet", nil),
    ("Star", "star.fill"),
    ("Heart", "heart.fill"),
    ("Check", "checkmark.circle.fill")
]

private let radioInactiveIconOptions: [(title: String, value: String?)] = [
    ("Bullet", nil),
    ("Star", "star"),
    ("Heart", "heart"),
    ("Circle", "circle")
]

// MARK: - Screen

struct RadioButtonView: View {

    @State private var config = RadioConfig()
    @State private var isActive = false
    @State private var showConfig = false
    @State private var reloadID = UUID()

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                radioButton
                    .id(reloadID)
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 24)
            }
        }
        .navigationTitle("Radio Button")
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
            RadioConfigTray(config: $config, isActive: $isActive)
                .configureTraySheetStyle()
        }
        .onChange(of: config) { _ in reloadID = UUID() }
    }

    private var radioButton: some View {
        EDTSRadioButton(
            radioButtonState: config.state,
            title: config.title,
            titleAttributed: config.useTitleAttributed
                ? sampleRadioAttributed("Attributed Title", boldWord: "Title") : nil,
            titleFontStyle: config.titleFontStyle.font,
            titleFontName: config.titleFontName,
            titleFontSize: config.titleFontSize,
            titleFontWeight: config.titleFontWeight,
            titleColorActive: config.titleColorActive,
            titleColorInactive: config.titleColorInactive,
            desc: config.desc,
            descAttributed: config.useDescAttributed
                ? sampleRadioAttributed("Attributed body text", boldWord: "body") : nil,
            descFontStyle: config.descFontStyle.font,
            descFontName: config.descFontName,
            descFontSize: config.descFontSize,
            descFontWeight: config.descFontWeight,
            descColorActive: config.descColorActive,
            descColorInactive: config.descColorInactive,
            iconActive: config.iconActive.map { Image(systemName: $0) },
            iconInactive: config.iconInactive.map { Image(systemName: $0) },
            iconTintColorActive: config.iconTintColorActive,
            iconTintColorInactive: config.iconTintColorInactive,
            iconPadding: config.iconPadding,
            iconBgColorActive: config.iconBgColorActive,
            iconBgColorInactive: config.iconBgColorInactive,
            boxSize: config.boxSize,
            spacing: config.spacing,
            textSpacing: config.textSpacing,
            borderWidth: config.borderWidth,
            borderColorActive: config.borderColorActive,
            borderColorInactive: config.borderColorInactive,
            paddingTop: config.paddingTop,
            paddingBottom: config.paddingBottom,
            paddingLeading: config.paddingLeading,
            paddingTrailing: config.paddingTrailing,
            isActive: isActive,
            onTapRadioButton: { isActive.toggle() }
        )
    }
}

// MARK: - Reusable controls

/// Slider for an optional value: off = nil (library default), on = custom value.
private struct RadioOptionalSlider: View {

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

/// Font style / name / size / weight, shared by title and description.
private struct RadioFontControls: View {

    @Binding var style: RadioFontStyleOption
    @Binding var name: String
    @Binding var size: Double
    @Binding var weight: String?

    var body: some View {
        ConfigureCaption("Font Style (overrides name, size & weight)")
        ConfigureChipRow(
            RadioFontStyleOption.allCases,
            title: { $0.rawValue },
            isSelected: { $0 == style }
        ) { style = $0 }

        ConfigureTextField("Font name", text: $name)
        ConfigureSlider("Font Size (0 = default)", value: $size, range: 0...32)
        ConfigureCaption("Font Weight")
        ConfigureChipRow(
            radioFontWeightOptions,
            title: { $0.title },
            isSelected: { $0.value == weight }
        ) { weight = $0.value }
    }
}

// MARK: - Config Tray

private struct RadioConfigTray: View {

    @Binding var config: RadioConfig
    @Binding var isActive: Bool

    var body: some View {
        ConfigureTray(title: "Configure Radio Button") {
            variantSection
            titleSection
            descriptionSection
            iconSection
            boxSection
            borderSection
            spacingSection
            paddingSection

            ConfigureButton("Reset to default") {
                config = RadioConfig()
                isActive = false
            }
        }
    }

    // MARK: Variant

    @ViewBuilder
    private var variantSection: some View {
        ConfigureSection("Theme") {
            ConfigureChipRow(
                RadioProduct.allCases,
                title: { $0.rawValue },
                isSelected: { $0 == config.product }
            ) { product in
                EDTSColor.theme = product.theme
                config.product = product
            }
        }

        ConfigureSection("State") {
            ConfigureCaption("Disabled ignores all color overrides and blocks taps")
            ConfigureChipRow(
                radioStateOptions,
                title: { $0.title },
                isSelected: { $0.value == config.state }
            ) { config.state = $0.value }

            ConfigureToggle("Active (selected)", isOn: $isActive)
        }
    }

    // MARK: Title

    @ViewBuilder
    private var titleSection: some View {
        ConfigureSection("Title") {
            ConfigureCaption("Leave text empty to hide the title")
            ConfigureTextField("Title", placeholder: "Title radio button", text: $config.title)
                .disabled(config.useTitleAttributed)
                .opacity(config.useTitleAttributed ? 0.4 : 1)
            ConfigureToggle("Use Attributed Title", isOn: $config.useTitleAttributed)
            ConfigureColorRow("Title Color (Active)", selection: $config.titleColorActive)
            ConfigureColorRow("Title Color (Inactive)", selection: $config.titleColorInactive)

            RadioFontControls(
                style: $config.titleFontStyle,
                name: $config.titleFontName,
                size: $config.titleFontSize,
                weight: $config.titleFontWeight
            )
        }
    }

    // MARK: Description

    @ViewBuilder
    private var descriptionSection: some View {
        ConfigureSection("Description") {
            ConfigureCaption("Leave text empty to hide the description")
            ConfigureTextField("Description", placeholder: "Body text goes here", text: $config.desc)
                .disabled(config.useDescAttributed)
                .opacity(config.useDescAttributed ? 0.4 : 1)
            ConfigureToggle("Use Attributed Description", isOn: $config.useDescAttributed)
            ConfigureColorRow("Description Color (Active)", selection: $config.descColorActive)
            ConfigureColorRow("Description Color (Inactive)", selection: $config.descColorInactive)

            RadioFontControls(
                style: $config.descFontStyle,
                name: $config.descFontName,
                size: $config.descFontSize,
                weight: $config.descFontWeight
            )
        }
    }

    // MARK: Icon

    @ViewBuilder
    private var iconSection: some View {
        ConfigureSection("Icon") {
            ConfigureCaption("Bullet on both = the default dot. Setting either icon switches to custom icons, and a state with no icon shows nothing.")

            ConfigureCaption("Active Icon")
            ConfigureChipRow(
                radioActiveIconOptions,
                title: { $0.title },
                isSelected: { $0.value == config.iconActive }
            ) { config.iconActive = $0.value }

            ConfigureCaption("Inactive Icon")
            ConfigureChipRow(
                radioInactiveIconOptions,
                title: { $0.title },
                isSelected: { $0.value == config.iconInactive }
            ) { config.iconInactive = $0.value }

            ConfigureSlider("Icon Padding (custom icons only)", value: $config.iconPadding, range: 0...10)
            ConfigureColorRow("Icon / Bullet Tint (Active)", selection: $config.iconTintColorActive)
            ConfigureColorRow("Icon / Bullet Tint (Inactive)", selection: $config.iconTintColorInactive)
        }
    }

    // MARK: Box

    @ViewBuilder
    private var boxSection: some View {
        ConfigureSection("Box") {
            ConfigureColorRow("Box Background (Active)", selection: $config.iconBgColorActive)
            ConfigureColorRow("Box Background (Inactive)", selection: $config.iconBgColorInactive)
            RadioOptionalSlider(title: "Box Size", value: $config.boxSize, range: 12...64, fallback: 20)
        }
    }

    // MARK: Border

    @ViewBuilder
    private var borderSection: some View {
        ConfigureSection("Border") {
            RadioOptionalSlider(title: "Border Width", value: $config.borderWidth, range: 0...8, fallback: 1)
            ConfigureColorRow("Border Color (Active)", selection: $config.borderColorActive)
            ConfigureColorRow("Border Color (Inactive)", selection: $config.borderColorInactive)
        }
    }

    // MARK: Spacing

    @ViewBuilder
    private var spacingSection: some View {
        ConfigureSection("Spacing") {
            RadioOptionalSlider(title: "Box to Text Spacing", value: $config.spacing, range: 0...32, fallback: 8)
            RadioOptionalSlider(title: "Title to Description Spacing", value: $config.textSpacing, range: 0...32, fallback: 4)
        }
    }

    // MARK: Padding

    @ViewBuilder
    private var paddingSection: some View {
        ConfigureSection("Padding") {
            ConfigureCaption("Leading padding also moves the ripple center")
            ConfigureSlider("Top", value: $config.paddingTop, range: 0...48)
            ConfigureSlider("Bottom", value: $config.paddingBottom, range: 0...48)
            ConfigureSlider("Leading", value: $config.paddingLeading, range: 0...48)
            ConfigureSlider("Trailing", value: $config.paddingTrailing, range: 0...48)
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationView {
        RadioButtonView()
    }
    .navigationViewStyle(.stack)
}
