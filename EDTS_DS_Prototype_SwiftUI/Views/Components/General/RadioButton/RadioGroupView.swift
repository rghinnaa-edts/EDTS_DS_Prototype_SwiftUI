//
//  RadioGroupView.swift
//  EDTS_DS_Prototype_SwiftUI
//
//  Created by Yovita Handayiani on 23/12/26.
//

import SwiftUI
import EDTS_DS_SwiftUI

// MARK: - Config

private enum RadioGroupProduct: String, CaseIterable, Identifiable {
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

private enum RadioGroupDisplayModeOption: String, CaseIterable {
    case vertical = "Vertical"
    case horizontal = "Horizontal"
    case spanGrid = "Span Grid"
}

private enum RadioGroupFontStyleOption: String, CaseIterable {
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

private let defaultRadioGroupItems =
    "Regular|3-5 business days, Express|1-2 business days, Same day|Delivered today, Pickup, Locker"

private struct RadioGroupConfig: Equatable {
    var product: RadioGroupProduct

    // Data ("Title|Description" separated by commas)
    var itemsText: String = defaultRadioGroupItems
    var useAttributed: Bool = false

    // Layout
    var displayMode: RadioGroupDisplayModeOption = .vertical
    var gridColumns: Double = 2
    var horizontalSpacing: Double = 8
    var verticalSpacing: Double = 8

    // Group padding (nil = ripple bleed of the radio box)
    var groupPaddingTop: Double? = nil
    var groupPaddingBottom: Double? = nil
    var groupPaddingLeading: Double? = nil
    var groupPaddingTrailing: Double? = nil

    // Radio: state
    var radioState: EDTSSelectionState = .default

    // Radio: title
    var titleFontStyle: RadioGroupFontStyleOption = .none
    var titleFontName: String = ""
    var titleFontSize: Double = 0
    var titleFontWeight: String? = nil
    var titleColorActive: Color? = nil
    var titleColorInactive: Color? = nil

    // Radio: description
    var descFontStyle: RadioGroupFontStyleOption = .none
    var descFontName: String = ""
    var descFontSize: Double = 0
    var descFontWeight: String? = nil
    var descColorActive: Color? = nil
    var descColorInactive: Color? = nil

    // Radio: bullet / box
    var iconTintColorActive: Color? = nil
    var iconTintColorInactive: Color? = nil
    var iconBgColorActive: Color? = nil
    var iconBgColorInactive: Color? = nil
    var boxSize: Double? = nil

    // Radio: spacing
    var spacing: Double? = nil
    var textSpacing: Double? = nil

    // Radio: border
    var borderWidth: Double? = nil
    var borderColorActive: Color? = nil
    var borderColorInactive: Color? = nil

    // Radio: padding
    var paddingTop: Double = 0
    var paddingBottom: Double = 0
    var paddingLeading: Double = 0
    var paddingTrailing: Double = 0

    init() {
        product = RadioGroupProduct(theme: EDTSColor.theme)
    }

    var rows: [[String]] {
        itemsText
            .split(separator: ",")
            .map { entry in
                entry.split(separator: "|", maxSplits: 1, omittingEmptySubsequences: false)
                    .map { $0.trimmingCharacters(in: .whitespaces) }
            }
            .filter { !($0.first ?? "").isEmpty }
    }

    var attributedRows: [[AttributedString]] {
        rows.map { row in
            var title = AttributedString(row.first ?? "")
            title.font = .system(size: 14, weight: .bold)
            title.underlineStyle = .single
            if row.count > 1 {
                return [title, AttributedString(row[1])]
            }
            return [title]
        }
    }

    var resolvedDisplayMode: EDTSSelectionDisplayMode {
        switch displayMode {
        case .vertical: return .vertical
        case .horizontal: return .horizontal
        case .spanGrid: return .spanGrid(Int(gridColumns))
        }
    }
}

private let radioGroupStateOptions: [(title: String, value: EDTSSelectionState)] = [
    ("Default", .default),
    ("Disabled", .disabled)
]

private let radioGroupFontWeightOptions: [(title: String, value: String?)] = [
    ("Default", nil),
    ("Light", "light"),
    ("Regular", "regular"),
    ("Medium", "medium"),
    ("Semibold", "semibold"),
    ("Bold", "bold")
]

// MARK: - Screen

struct RadioGroupView: View {

    @State private var config = RadioGroupConfig()
    @State private var selectedIndex: Int? = 0
    @State private var showConfig = false
    @State private var reloadID = UUID()

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                group
                    .id(reloadID)
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 24)
            }
        }
        .navigationTitle("Radio Group")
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
            RadioGroupConfigTray(config: $config, selectedIndex: $selectedIndex)
                .configureTraySheetStyle()
        }
        .onChange(of: config) { _ in reloadID = UUID() }
    }

    @ViewBuilder
    private var group: some View {
        if config.useAttributed {
            EDTSRadioGroup(
                dataAttributed: config.attributedRows,
                selectedIndex: $selectedIndex,
                displayMode: config.resolvedDisplayMode,
                horizontalSpacing: CGFloat(config.horizontalSpacing),
                verticalSpacing: CGFloat(config.verticalSpacing),
                paddingTop: config.groupPaddingTop.map { CGFloat($0) },
                paddingBottom: config.groupPaddingBottom.map { CGFloat($0) },
                paddingLeading: config.groupPaddingLeading.map { CGFloat($0) },
                paddingTrailing: config.groupPaddingTrailing.map { CGFloat($0) }
            )
            .configureRadioButton { applyStyle(to: &$0) }
        } else {
            EDTSRadioGroup(
                data: config.rows,
                selectedIndex: $selectedIndex,
                displayMode: config.resolvedDisplayMode,
                horizontalSpacing: CGFloat(config.horizontalSpacing),
                verticalSpacing: CGFloat(config.verticalSpacing),
                paddingTop: config.groupPaddingTop.map { CGFloat($0) },
                paddingBottom: config.groupPaddingBottom.map { CGFloat($0) },
                paddingLeading: config.groupPaddingLeading.map { CGFloat($0) },
                paddingTrailing: config.groupPaddingTrailing.map { CGFloat($0) }
            )
            .configureRadioButton { applyStyle(to: &$0) }
        }
    }

    /// Applies every style property that EDTSRadioGroup lets callers change on each radio button.
    private func applyStyle(to radio: inout EDTSRadioButton) {
        radio.radioButtonState = config.radioState

        radio.titleFontStyle = config.titleFontStyle.font
        radio.titleFontName = config.titleFontName
        radio.titleFontSize = config.titleFontSize
        radio.titleFontWeight = config.titleFontWeight
        radio.titleColorActive = config.titleColorActive
        radio.titleColorInactive = config.titleColorInactive

        radio.descFontStyle = config.descFontStyle.font
        radio.descFontName = config.descFontName
        radio.descFontSize = config.descFontSize
        radio.descFontWeight = config.descFontWeight
        radio.descColorActive = config.descColorActive
        radio.descColorInactive = config.descColorInactive

        radio.iconTintColorActive = config.iconTintColorActive
        radio.iconTintColorInactive = config.iconTintColorInactive
        radio.iconBgColorActive = config.iconBgColorActive
        radio.iconBgColorInactive = config.iconBgColorInactive
        radio.boxSize = config.boxSize

        radio.spacing = config.spacing
        radio.textSpacing = config.textSpacing

        radio.borderWidth = config.borderWidth
        radio.borderColorActive = config.borderColorActive
        radio.borderColorInactive = config.borderColorInactive

        radio.paddingTop = config.paddingTop
        radio.paddingBottom = config.paddingBottom
        radio.paddingLeading = config.paddingLeading
        radio.paddingTrailing = config.paddingTrailing
    }
}

// MARK: - Reusable controls

/// Slider for an optional value: off = nil (library default), on = custom value.
private struct RadioGroupOptionalSlider: View {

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
private struct RadioGroupFontControls: View {

    @Binding var style: RadioGroupFontStyleOption
    @Binding var name: String
    @Binding var size: Double
    @Binding var weight: String?

    var body: some View {
        ConfigureCaption("Font Style (overrides name, size & weight)")
        ConfigureChipRow(
            RadioGroupFontStyleOption.allCases,
            title: { $0.rawValue },
            isSelected: { $0 == style }
        ) { style = $0 }

        ConfigureTextField("Font name", text: $name)
        ConfigureSlider("Font Size (0 = default)", value: $size, range: 0...32)
        ConfigureCaption("Font Weight")
        ConfigureChipRow(
            radioGroupFontWeightOptions,
            title: { $0.title },
            isSelected: { $0.value == weight }
        ) { weight = $0.value }
    }
}

// MARK: - Config Tray

private struct RadioGroupConfigTray: View {

    @Binding var config: RadioGroupConfig
    @Binding var selectedIndex: Int?

    var body: some View {
        ConfigureTray(title: "Configure Radio Group") {
            groupSettings
            textSections
            boxAndBorder
            spacingAndPadding

            ConfigureButton("Reset to default") {
                config = RadioGroupConfig()
                selectedIndex = 0
            }
        }
    }

    // MARK: Group settings

    @ViewBuilder
    private var groupSettings: some View {
        ConfigureSection("Theme") {
            ConfigureChipRow(
                RadioGroupProduct.allCases,
                title: { $0.rawValue },
                isSelected: { $0 == config.product }
            ) { product in
                EDTSColor.theme = product.theme
                config.product = product
            }
        }

        ConfigureSection("Data") {
            ConfigureCaption("Items separated by commas. Use \"Title|Description\" for a description line.")
            ConfigureTextField("Items", placeholder: defaultRadioGroupItems, text: $config.itemsText)
            ConfigureToggle("Use Attributed Data", isOn: $config.useAttributed)

            ConfigureCaption("Selected index: \(selectedIndex.map(String.init) ?? "none")")
            ConfigureButton("Clear selection") {
                selectedIndex = nil
            }
        }

        ConfigureSection("Layout") {
            ConfigureCaption("Display Mode")
            ConfigureChipRow(
                RadioGroupDisplayModeOption.allCases,
                title: { $0.rawValue },
                isSelected: { $0 == config.displayMode }
            ) { config.displayMode = $0 }

            if config.displayMode == .spanGrid {
                ConfigureSlider("Columns", value: $config.gridColumns, range: 1...4)
            }

            ConfigureSlider("Horizontal Spacing", value: $config.horizontalSpacing, range: 0...32)
            ConfigureSlider("Vertical Spacing", value: $config.verticalSpacing, range: 0...32)
        }

        ConfigureSection("Radio State") {
            ConfigureCaption("Disabled ignores all color overrides and blocks taps")
            ConfigureChipRow(
                radioGroupStateOptions,
                title: { $0.title },
                isSelected: { $0.value == config.radioState }
            ) { config.radioState = $0.value }
        }
    }

    // MARK: Text

    @ViewBuilder
    private var textSections: some View {
        ConfigureSection("Radio Title") {
            ConfigureColorRow("Title Color (Active)", selection: $config.titleColorActive)
            ConfigureColorRow("Title Color (Inactive)", selection: $config.titleColorInactive)
            RadioGroupFontControls(
                style: $config.titleFontStyle,
                name: $config.titleFontName,
                size: $config.titleFontSize,
                weight: $config.titleFontWeight
            )
        }

        ConfigureSection("Radio Description") {
            ConfigureColorRow("Description Color (Active)", selection: $config.descColorActive)
            ConfigureColorRow("Description Color (Inactive)", selection: $config.descColorInactive)
            RadioGroupFontControls(
                style: $config.descFontStyle,
                name: $config.descFontName,
                size: $config.descFontSize,
                weight: $config.descFontWeight
            )
        }
    }

    // MARK: Box & border

    @ViewBuilder
    private var boxAndBorder: some View {
        ConfigureSection("Radio Box") {
            ConfigureColorRow("Bullet Tint (Active)", selection: $config.iconTintColorActive)
            ConfigureColorRow("Bullet Tint (Inactive)", selection: $config.iconTintColorInactive)
            ConfigureColorRow("Box Background (Active)", selection: $config.iconBgColorActive)
            ConfigureColorRow("Box Background (Inactive)", selection: $config.iconBgColorInactive)
            RadioGroupOptionalSlider(title: "Box Size", value: $config.boxSize, range: 12...64, fallback: 20)
        }

        ConfigureSection("Radio Border") {
            RadioGroupOptionalSlider(title: "Border Width", value: $config.borderWidth, range: 0...8, fallback: 1)
            ConfigureColorRow("Border Color (Active)", selection: $config.borderColorActive)
            ConfigureColorRow("Border Color (Inactive)", selection: $config.borderColorInactive)
        }
    }

    // MARK: Spacing & padding

    @ViewBuilder
    private var spacingAndPadding: some View {
        ConfigureSection("Radio Spacing") {
            RadioGroupOptionalSlider(title: "Box to Text Spacing", value: $config.spacing, range: 0...32, fallback: 8)
            RadioGroupOptionalSlider(title: "Title to Description Spacing", value: $config.textSpacing, range: 0...32, fallback: 4)
        }

        ConfigureSection("Radio Padding") {
            ConfigureCaption("Leading padding also moves the ripple center")
            ConfigureSlider("Top", value: $config.paddingTop, range: 0...48)
            ConfigureSlider("Bottom", value: $config.paddingBottom, range: 0...48)
            ConfigureSlider("Leading", value: $config.paddingLeading, range: 0...48)
            ConfigureSlider("Trailing", value: $config.paddingTrailing, range: 0...48)
        }

        ConfigureSection("Group Padding") {
            ConfigureCaption("Default leaves room for the ripple around the box (about 8pt for a 20pt box)")
            RadioGroupOptionalSlider(title: "Top", value: $config.groupPaddingTop, range: 0...32, fallback: 8)
            RadioGroupOptionalSlider(title: "Bottom", value: $config.groupPaddingBottom, range: 0...32, fallback: 8)
            RadioGroupOptionalSlider(title: "Leading", value: $config.groupPaddingLeading, range: 0...32, fallback: 8)
            RadioGroupOptionalSlider(title: "Trailing", value: $config.groupPaddingTrailing, range: 0...32, fallback: 8)
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationView {
        RadioGroupView()
    }
    .navigationViewStyle(.stack)
}
