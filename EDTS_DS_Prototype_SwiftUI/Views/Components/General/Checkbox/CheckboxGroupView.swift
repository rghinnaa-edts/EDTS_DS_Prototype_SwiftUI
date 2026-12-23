//
//  CheckboxGroupView.swift
//  EDTS_DS_Prototype_SwiftUI
//
//  Created by Yovita Handayiani on 15/12/26.
//

import SwiftUI
import EDTS_DS_SwiftUI

// MARK: - Config

private enum CheckboxGroupProduct: String, CaseIterable, Identifiable {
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

private enum GroupDisplayModeOption: String, CaseIterable {
    case vertical = "Vertical"
    case horizontal = "Horizontal"
    case spanGrid = "Span Grid"
}

private enum GroupFontStyleOption: String, CaseIterable {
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

private let defaultGroupItems = "Fashion, Electronics, Groceries, Home & Living, Beauty, Sports, Books, Automotive, Toys"

private struct CheckboxGroupConfig: Equatable {
    var product: CheckboxGroupProduct

    // Data
    var itemsText: String = defaultGroupItems
    var useAttributed: Bool = false

    // Layout
    var displayMode: GroupDisplayModeOption = .vertical
    var gridColumns: Double = 2
    var horizontalSpacing: Double = 8
    var verticalSpacing: Double = 8

    // Checkbox: variant
    var checkboxState: EDTSSelectionState = .default
    var checkboxType: EDTSCheckboxType = .checked

    // Checkbox: title
    var titleFontStyle: GroupFontStyleOption = .none
    var titleFontName: String = ""
    var titleFontSize: Double = 0
    var titleFontWeight: String? = nil
    var titleColorActive: Color? = nil
    var titleColorInactive: Color? = nil

    // Checkbox: icon
    var iconTintColorActive: Color? = nil
    var iconTintColorInactive: Color? = nil

    // Checkbox: box
    var boxBgColorActive: Color? = nil
    var boxBgColorInactive: Color? = nil
    var boxCornerRadius: Double? = nil
    var boxSize: Double? = nil

    // Checkbox: spacing
    var spacing: Double? = nil

    // Checkbox: border
    var borderWidth: Double? = nil
    var borderColorActive: Color? = nil
    var borderColorInactive: Color? = nil

    // Checkbox: padding
    var paddingTop: Double = 0
    var paddingBottom: Double = 0
    var paddingLeading: Double? = nil
    var paddingTrailing: Double = 0

    init() {
        product = CheckboxGroupProduct(theme: EDTSColor.theme)
    }

    var items: [String] {
        itemsText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    var attributedItems: [AttributedString] {
        items.map { item in
            var text = AttributedString(item)
            text.font = .system(size: 14, weight: .bold)
            text.underlineStyle = .single
            return text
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

private let groupDisplayModeOptions = GroupDisplayModeOption.allCases

private let groupStateOptions: [(title: String, value: EDTSSelectionState)] = [
    ("Default", .default),
    ("Disabled", .disabled)
]

private let groupTypeOptions: [(title: String, value: EDTSCheckboxType)] = [
    ("Checked", .checked),
    ("Indeterminate", .indeterminated)
]

private let groupFontWeightOptions: [(title: String, value: String?)] = [
    ("Default", nil),
    ("Light", "light"),
    ("Regular", "regular"),
    ("Medium", "medium"),
    ("Semibold", "semibold"),
    ("Bold", "bold")
]

// MARK: - Screen

struct CheckboxGroupView: View {

    @State private var config = CheckboxGroupConfig()
    @State private var selectedIndices: Set<Int> = [0]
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
        .navigationTitle("Checkbox Group")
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
            CheckboxGroupConfigTray(config: $config, selectedIndices: $selectedIndices)
                .configureTraySheetStyle()
        }
        .onChange(of: config) { _ in reloadID = UUID() }
    }

    @ViewBuilder
    private var group: some View {
        if config.useAttributed {
            EDTSCheckboxGroup(
                dataAttributed: config.attributedItems,
                selectedIndices: $selectedIndices,
                displayMode: config.resolvedDisplayMode,
                horizontalSpacing: CGFloat(config.horizontalSpacing),
                verticalSpacing: CGFloat(config.verticalSpacing)
            )
            .configureCheckbox { applyStyle(to: &$0) }
        } else {
            EDTSCheckboxGroup(
                data: config.items,
                selectedIndices: $selectedIndices,
                displayMode: config.resolvedDisplayMode,
                horizontalSpacing: CGFloat(config.horizontalSpacing),
                verticalSpacing: CGFloat(config.verticalSpacing)
            )
            .configureCheckbox { applyStyle(to: &$0) }
        }
    }

    /// Applies every style property that EDTSCheckboxGroup lets callers change on each checkbox.
    private func applyStyle(to checkbox: inout EDTSCheckbox) {
        checkbox.checkboxState = config.checkboxState
        checkbox.checkboxType = config.checkboxType

        checkbox.titleFontStyle = config.titleFontStyle.font
        checkbox.titleFontName = config.titleFontName
        checkbox.titleFontSize = config.titleFontSize
        checkbox.titleFontWeight = config.titleFontWeight
        checkbox.titleColorActive = config.titleColorActive
        checkbox.titleColorInactive = config.titleColorInactive

        checkbox.iconTintColorActive = config.iconTintColorActive
        checkbox.iconTintColorInactive = config.iconTintColorInactive

        checkbox.boxBgColorActive = config.boxBgColorActive
        checkbox.boxBgColorInactive = config.boxBgColorInactive
        checkbox.boxCornerRadius = config.boxCornerRadius
        checkbox.boxSize = config.boxSize

        checkbox.spacing = config.spacing

        checkbox.borderWidth = config.borderWidth
        checkbox.borderColorActive = config.borderColorActive
        checkbox.borderColorInactive = config.borderColorInactive

        checkbox.paddingTop = config.paddingTop
        checkbox.paddingBottom = config.paddingBottom
        checkbox.paddingLeading = config.paddingLeading
        checkbox.paddingTrailing = config.paddingTrailing
    }
}

// MARK: - Reusable controls

/// Slider for an optional value: off = nil (library default), on = custom value.
private struct GroupOptionalSlider: View {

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

private struct CheckboxGroupConfigTray: View {

    @Binding var config: CheckboxGroupConfig
    @Binding var selectedIndices: Set<Int>

    var body: some View {
        ConfigureTray(title: "Configure Checkbox Group") {
            themeSection
            dataSection
            layoutSection
            checkboxVariantSection
            titleSection
            iconSection
            boxSection
            borderSection
            paddingSection

            ConfigureButton("Reset to default") {
                config = CheckboxGroupConfig()
                selectedIndices = [0]
            }
        }
    }

    // MARK: Theme

    @ViewBuilder
    private var themeSection: some View {
        ConfigureSection("Theme") {
            ConfigureChipRow(
                CheckboxGroupProduct.allCases,
                title: { $0.rawValue },
                isSelected: { $0 == config.product }
            ) { product in
                EDTSColor.theme = product.theme
                config.product = product
            }
        }
    }

    // MARK: Data

    @ViewBuilder
    private var dataSection: some View {
        ConfigureSection("Data") {
            ConfigureTextField("Items (comma separated)", placeholder: defaultGroupItems, text: $config.itemsText)
            ConfigureToggle("Use Attributed Data", isOn: $config.useAttributed)

            ConfigureCaption("Selection (\(selectedIndices.count) of \(config.items.count))")
            HStack(spacing: 12) {
                ConfigureButton("Select all") {
                    selectedIndices = Set(0..<config.items.count)
                }
                ConfigureButton("Clear") {
                    selectedIndices = []
                }
            }
        }
    }

    // MARK: Layout

    @ViewBuilder
    private var layoutSection: some View {
        ConfigureSection("Layout") {
            ConfigureCaption("Display Mode")
            ConfigureChipRow(
                groupDisplayModeOptions,
                title: { $0.rawValue },
                isSelected: { $0 == config.displayMode }
            ) { config.displayMode = $0 }

            if config.displayMode == .spanGrid {
                ConfigureSlider("Columns", value: $config.gridColumns, range: 1...4)
            }

            ConfigureSlider("Horizontal Spacing", value: $config.horizontalSpacing, range: 0...32)
            ConfigureSlider("Vertical Spacing", value: $config.verticalSpacing, range: 0...32)
        }
    }

    // MARK: Checkbox variant

    @ViewBuilder
    private var checkboxVariantSection: some View {
        ConfigureSection("Checkbox State & Type") {
            ConfigureCaption("State (Disabled ignores all color overrides)")
            ConfigureChipRow(
                groupStateOptions,
                title: { $0.title },
                isSelected: { $0.value == config.checkboxState }
            ) { config.checkboxState = $0.value }

            ConfigureCaption("Type")
            ConfigureChipRow(
                groupTypeOptions,
                title: { $0.title },
                isSelected: { $0.value == config.checkboxType }
            ) { config.checkboxType = $0.value }
        }
    }

    // MARK: Title

    @ViewBuilder
    private var titleSection: some View {
        ConfigureSection("Title") {
            ConfigureColorRow("Title Color (Active)", selection: $config.titleColorActive)
            ConfigureColorRow("Title Color (Inactive)", selection: $config.titleColorInactive)

            ConfigureCaption("Font Style (overrides name, size & weight)")
            ConfigureChipRow(
                GroupFontStyleOption.allCases,
                title: { $0.rawValue },
                isSelected: { $0 == config.titleFontStyle }
            ) { config.titleFontStyle = $0 }

            ConfigureTextField("Font name", text: $config.titleFontName)
            ConfigureSlider("Font Size (0 = default)", value: $config.titleFontSize, range: 0...32)
            ConfigureCaption("Font Weight")
            ConfigureChipRow(
                groupFontWeightOptions,
                title: { $0.title },
                isSelected: { $0.value == config.titleFontWeight }
            ) { config.titleFontWeight = $0.value }
        }
    }

    // MARK: Icon

    @ViewBuilder
    private var iconSection: some View {
        ConfigureSection("Icon") {
            ConfigureColorRow("Icon Tint (Active)", selection: $config.iconTintColorActive)
            ConfigureColorRow("Icon Tint (Inactive)", selection: $config.iconTintColorInactive)
        }
    }

    // MARK: Box

    @ViewBuilder
    private var boxSection: some View {
        ConfigureSection("Box") {
            ConfigureColorRow("Box Background (Active)", selection: $config.boxBgColorActive)
            ConfigureColorRow("Box Background (Inactive)", selection: $config.boxBgColorInactive)
            GroupOptionalSlider(title: "Corner Radius", value: $config.boxCornerRadius, range: 0...20, fallback: 4)
            GroupOptionalSlider(title: "Box Size", value: $config.boxSize, range: 12...64, fallback: 20)
            GroupOptionalSlider(title: "Box to Text Spacing", value: $config.spacing, range: 0...32, fallback: 8)
        }
    }

    // MARK: Border

    @ViewBuilder
    private var borderSection: some View {
        ConfigureSection("Border") {
            GroupOptionalSlider(title: "Border Width", value: $config.borderWidth, range: 0...8, fallback: 1)
            ConfigureColorRow("Border Color (Active)", selection: $config.borderColorActive)
            ConfigureColorRow("Border Color (Inactive)", selection: $config.borderColorInactive)
        }
    }

    // MARK: Padding

    @ViewBuilder
    private var paddingSection: some View {
        ConfigureSection("Checkbox Padding") {
            ConfigureSlider("Top", value: $config.paddingTop, range: 0...48)
            ConfigureSlider("Bottom", value: $config.paddingBottom, range: 0...48)
            GroupOptionalSlider(title: "Leading", value: $config.paddingLeading, range: 0...48, fallback: 2)
            ConfigureSlider("Trailing", value: $config.paddingTrailing, range: 0...48)
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationView {
        CheckboxGroupView()
    }
    .navigationViewStyle(.stack)
}
