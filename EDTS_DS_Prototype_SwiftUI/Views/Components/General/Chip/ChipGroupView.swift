//
//  ChipGroupView.swift
//  EDTS_DS_Prototype_SwiftUI
//
//  Created by Yovita Handayiani on 15/12/26.
//

import SwiftUI
import EDTS_DS_SwiftUI

// MARK: - Config

private enum ChipGroupProduct: String, CaseIterable, Identifiable {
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

private enum ChipGroupDisplayModeOption: String, CaseIterable {
    case vertical = "Vertical"
    case horizontal = "Horizontal"
    case autoGrid = "Auto Grid"
    case fixedGrid = "Fixed Grid"
}

private enum ChipGroupFontStyleOption: String, CaseIterable {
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

private let defaultChipGroupItems = "Fashion, Electronics, Groceries, Home & Living, Beauty, Sports, Books, Automotive, Toys"

private struct ChipGroupConfig: Equatable {
    var product: ChipGroupProduct

    // Data
    var itemsText: String = defaultChipGroupItems
    var useAttributed: Bool = false

    // Layout
    var displayMode: ChipGroupDisplayModeOption = .autoGrid
    var gridColumns: Double = 2
    var horizontalSpacing: Double = 8
    var verticalSpacing: Double = 8

    // Chip: text
    var textColor: Color? = nil
    var textColorActive: Color? = nil

    // Chip: font
    var fontStyle: ChipGroupFontStyleOption = .none
    var fontName: String = ""
    var fontSize: Double = 0
    var fontWeight: String = ""

    // Chip: background (inactive)
    var bgColor: Color? = nil
    var bgColorStart: Color? = nil
    var bgColorEnd: Color? = nil
    var bgColorOrientation: Orientation? = nil

    // Chip: background (active)
    var bgColorActive: Color? = nil
    var bgColorActiveStart: Color? = nil
    var bgColorActiveEnd: Color? = nil
    var bgColorActiveOrientation: Orientation? = nil

    // Chip: leading icon
    var iconLeading: String? = nil
    var iconTintColorLeading: Color? = nil
    var iconTintColorLeadingActive: Color? = nil
    var iconBgColorLeading: Color? = nil
    var iconBgColorLeadingActive: Color? = nil
    var leadingIconTappable: Bool = false

    // Chip: trailing icon
    var iconTrailing: String? = nil
    var iconTintColorTrailing: Color? = nil
    var iconTintColorTrailingActive: Color? = nil
    var iconBgColorTrailing: Color? = nil
    var iconBgColorTrailingActive: Color? = nil
    var trailingIconTappable: Bool = false

    // Chip: icon general
    var iconSize: Double = 0
    var iconSpacing: Double = 0
    var iconPadding: Double = 0

    // Chip: border
    var borderWidth: Double = 0
    var borderWidthActive: Double = 0
    var borderColor: Color? = nil
    var borderColorActive: Color? = nil

    // Chip: container
    var cornerRadius: Double = 0

    // Chip: shadow (inactive)
    var shadowOpacity: Double = 0
    var shadowRadius: Double = 0
    var shadowOffsetX: Double = 0
    var shadowOffsetY: Double = 0
    var shadowColor: Color? = nil

    // Chip: shadow (active)
    var shadowOpacityActive: Double = 0
    var shadowRadiusActive: Double = 0
    var shadowOffsetActiveX: Double = 0
    var shadowOffsetActiveY: Double = 0
    var shadowColorActive: Color? = nil

    // Chip: padding
    var paddingTop: Double? = nil
    var paddingBottom: Double? = nil
    var paddingLeading: Double? = nil
    var paddingTrailing: Double? = nil

    init() {
        product = ChipGroupProduct(theme: EDTSColor.theme)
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
        case .autoGrid: return .spanGrid()
        case .fixedGrid: return .spanGrid(Int(gridColumns))
        }
    }
}

private let chipGroupFontWeightOptions: [(title: String, value: String)] = [
    ("Default", ""),
    ("Regular", "regular"),
    ("Medium", "medium"),
    ("Semibold", "semibold"),
    ("Bold", "bold")
]

private let chipGroupOrientationOptions: [(title: String, value: Orientation?)] = [
    ("Default", nil),
    ("Vertical", .vertical),
    ("Horizontal", .horizontal)
]

private let chipGroupIconOptions: [(title: String, value: String?)] = [
    ("None", nil),
    ("Star", "star.fill"),
    ("Heart", "heart.fill"),
    ("Plus", "plus"),
    ("Xmark", "xmark"),
    ("Bell", "bell.fill")
]

// MARK: - Screen

struct ChipGroupView: View {

    @State private var config = ChipGroupConfig()
    @State private var selectedIndices: Set<Int> = [1, 3]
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
        .navigationTitle("Chip Group")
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
            ChipGroupConfigTray(config: $config, selectedIndices: $selectedIndices)
                .configureTraySheetStyle()
        }
        .onChange(of: config) { _ in reloadID = UUID() }
    }

    @ViewBuilder
    private var group: some View {
        if config.useAttributed {
            EDTSChipGroup(
                dataAttributed: config.attributedItems,
                selectedIndices: $selectedIndices,
                displayMode: config.resolvedDisplayMode,
                horizontalSpacing: CGFloat(config.horizontalSpacing),
                verticalSpacing: CGFloat(config.verticalSpacing)
            )
            .configureChip { applyStyle(to: &$0) }
        } else {
            EDTSChipGroup(
                data: config.items,
                selectedIndices: $selectedIndices,
                displayMode: config.resolvedDisplayMode,
                horizontalSpacing: CGFloat(config.horizontalSpacing),
                verticalSpacing: CGFloat(config.verticalSpacing)
            )
            .configureChip { applyStyle(to: &$0) }
        }
    }

    /// Applies every style property that EDTSChipGroup lets callers change on each chip.
    private func applyStyle(to chip: inout EDTSChip) {
        chip.textColor = config.textColor
        chip.textColorActive = config.textColorActive

        chip.fontStyle = config.fontStyle.font
        chip.fontName = config.fontName
        chip.fontSize = config.fontSize
        chip.fontWeight = config.fontWeight

        chip.bgColor = config.bgColor
        chip.bgColorStart = config.bgColorStart
        chip.bgColorEnd = config.bgColorEnd
        chip.bgColorOrientation = config.bgColorOrientation
        chip.bgColorActive = config.bgColorActive
        chip.bgColorActiveStart = config.bgColorActiveStart
        chip.bgColorActiveEnd = config.bgColorActiveEnd
        chip.bgColorActiveOrientation = config.bgColorActiveOrientation

        chip.iconLeading = config.iconLeading.map { Image(systemName: $0) }
        chip.iconTintColorLeading = config.iconTintColorLeading
        chip.iconTintColorLeadingActive = config.iconTintColorLeadingActive
        chip.iconBgColorLeading = config.iconBgColorLeading
        chip.iconBgColorLeadingActive = config.iconBgColorLeadingActive
        chip.onTapLeadingIcon = config.leadingIconTappable ? { print("Leading icon tapped") } : nil

        chip.iconTrailing = config.iconTrailing.map { Image(systemName: $0) }
        chip.iconTintColorTrailing = config.iconTintColorTrailing
        chip.iconTintColorTrailingActive = config.iconTintColorTrailingActive
        chip.iconBgColorTrailing = config.iconBgColorTrailing
        chip.iconBgColorTrailingActive = config.iconBgColorTrailingActive
        chip.onTapTrailingIcon = config.trailingIconTappable ? { print("Trailing icon tapped") } : nil

        chip.iconSize = config.iconSize
        chip.iconSpacing = config.iconSpacing
        chip.iconPadding = config.iconPadding

        chip.cornerRadius = config.cornerRadius
        chip.borderWidth = config.borderWidth
        chip.borderWidthActive = config.borderWidthActive
        chip.borderColor = config.borderColor
        chip.borderColorActive = config.borderColorActive

        chip.shadowOpacity = config.shadowOpacity
        chip.shadowOpacityActive = config.shadowOpacityActive
        chip.shadowRadius = config.shadowRadius
        chip.shadowRadiusActive = config.shadowRadiusActive
        chip.shadowOffset = CGSize(width: config.shadowOffsetX, height: config.shadowOffsetY)
        chip.shadowOffsetActive = CGSize(width: config.shadowOffsetActiveX, height: config.shadowOffsetActiveY)
        chip.shadowColor = config.shadowColor
        chip.shadowColorActive = config.shadowColorActive

        chip.paddingTop = config.paddingTop
        chip.paddingBottom = config.paddingBottom
        chip.paddingLeading = config.paddingLeading
        chip.paddingTrailing = config.paddingTrailing
    }
}

// MARK: - Reusable controls

/// Slider for an optional value: off = nil (library default), on = custom value.
private struct ChipGroupOptionalSlider: View {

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

private struct ChipGroupConfigTray: View {

    @Binding var config: ChipGroupConfig
    @Binding var selectedIndices: Set<Int>

    var body: some View {
        ConfigureTray(title: "Configure Chip Group") {
            groupSettings
            textAndFont
            backgrounds
            icons
            borderAndContainer
            shadows

            ConfigureButton("Reset to default") {
                config = ChipGroupConfig()
                selectedIndices = [1, 3]
            }
        }
    }

    // MARK: Group settings

    @ViewBuilder
    private var groupSettings: some View {
        ConfigureSection("Theme") {
            ConfigureChipRow(
                ChipGroupProduct.allCases,
                title: { $0.rawValue },
                isSelected: { $0 == config.product }
            ) { product in
                EDTSColor.theme = product.theme
                config.product = product
            }
        }

        ConfigureSection("Data") {
            ConfigureTextField("Items (comma separated)", placeholder: defaultChipGroupItems, text: $config.itemsText)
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

        ConfigureSection("Layout") {
            ConfigureCaption("Display Mode")
            ConfigureChipRow(
                ChipGroupDisplayModeOption.allCases,
                title: { $0.rawValue },
                isSelected: { $0 == config.displayMode }
            ) { config.displayMode = $0 }

            if config.displayMode == .fixedGrid {
                ConfigureSlider("Columns", value: $config.gridColumns, range: 1...4)
            }

            ConfigureSlider("Horizontal Spacing", value: $config.horizontalSpacing, range: 0...32)
            ConfigureSlider("Vertical Spacing", value: $config.verticalSpacing, range: 0...32)
        }
    }

    // MARK: Text & font & padding

    @ViewBuilder
    private var textAndFont: some View {
        ConfigureSection("Chip Text") {
            ConfigureColorRow("Text Color", selection: $config.textColor)
            ConfigureColorRow("Text Color (Active)", selection: $config.textColorActive)
        }

        ConfigureSection("Chip Font") {
            ConfigureCaption("Font Style (overrides name, size & weight)")
            ConfigureChipRow(
                ChipGroupFontStyleOption.allCases,
                title: { $0.rawValue },
                isSelected: { $0 == config.fontStyle }
            ) { config.fontStyle = $0 }

            ConfigureTextField("Font name", text: $config.fontName)
            ConfigureSlider("Font Size (0 = default)", value: $config.fontSize, range: 0...32)
            ConfigureCaption("Font Weight")
            ConfigureChipRow(
                chipGroupFontWeightOptions,
                title: { $0.title },
                isSelected: { $0.value == config.fontWeight }
            ) { config.fontWeight = $0.value }
        }

        ConfigureSection("Chip Padding") {
            ChipGroupOptionalSlider(title: "Top", value: $config.paddingTop, range: 0...32, fallback: 4)
            ChipGroupOptionalSlider(title: "Bottom", value: $config.paddingBottom, range: 0...32, fallback: 4)
            ChipGroupOptionalSlider(title: "Leading", value: $config.paddingLeading, range: 0...32, fallback: 8)
            ChipGroupOptionalSlider(title: "Trailing", value: $config.paddingTrailing, range: 0...32, fallback: 8)
        }
    }

    // MARK: Backgrounds

    @ViewBuilder
    private var backgrounds: some View {
        ConfigureSection("Chip Background (Inactive)") {
            ConfigureColorRow("Background Color", selection: $config.bgColor)
            ConfigureCaption("Gradient replaces the solid background")
            ConfigureColorRow("Gradient Start", selection: $config.bgColorStart)
            ConfigureColorRow("Gradient End", selection: $config.bgColorEnd)
            ConfigureCaption("Gradient Orientation (default is horizontal)")
            ConfigureChipRow(
                chipGroupOrientationOptions,
                title: { $0.title },
                isSelected: { $0.value == config.bgColorOrientation }
            ) { config.bgColorOrientation = $0.value }
        }

        ConfigureSection("Chip Background (Active)") {
            ConfigureColorRow("Background Color", selection: $config.bgColorActive)
            ConfigureCaption("Gradient replaces the solid background")
            ConfigureColorRow("Gradient Start", selection: $config.bgColorActiveStart)
            ConfigureColorRow("Gradient End", selection: $config.bgColorActiveEnd)
            ConfigureCaption("Gradient Orientation (default is horizontal)")
            ConfigureChipRow(
                chipGroupOrientationOptions,
                title: { $0.title },
                isSelected: { $0.value == config.bgColorActiveOrientation }
            ) { config.bgColorActiveOrientation = $0.value }
        }
    }

    // MARK: Icons

    @ViewBuilder
    private var icons: some View {
        ConfigureSection("Chip Icon") {
            ConfigureSlider("Icon Size (0 = default)", value: $config.iconSize, range: 0...48)
            ConfigureSlider("Icon Spacing (0 = default)", value: $config.iconSpacing, range: 0...32)
            ConfigureSlider("Icon Padding (0 = default)", value: $config.iconPadding, range: 0...16)
        }

        ConfigureSection("Leading Icon") {
            ConfigureChipRow(
                chipGroupIconOptions,
                title: { $0.title },
                isSelected: { $0.value == config.iconLeading }
            ) { config.iconLeading = $0.value }

            ConfigureToggle("Icon Tappable", isOn: $config.leadingIconTappable)
            ConfigureColorRow("Tint Color", selection: $config.iconTintColorLeading)
            ConfigureColorRow("Tint Color (Active)", selection: $config.iconTintColorLeadingActive)
            ConfigureColorRow("Badge Background", selection: $config.iconBgColorLeading)
            ConfigureColorRow("Badge Background (Active)", selection: $config.iconBgColorLeadingActive)
        }

        ConfigureSection("Trailing Icon") {
            ConfigureChipRow(
                chipGroupIconOptions,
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

    // MARK: Border & container

    @ViewBuilder
    private var borderAndContainer: some View {
        ConfigureSection("Chip Border") {
            ConfigureSlider("Border Width (0 = default)", value: $config.borderWidth, range: 0...8)
            ConfigureSlider("Border Width Active (0 = default)", value: $config.borderWidthActive, range: 0...8)
            ConfigureColorRow("Border Color", selection: $config.borderColor)
            ConfigureColorRow("Border Color (Active)", selection: $config.borderColorActive)
        }

        ConfigureSection("Chip Container") {
            ConfigureSlider("Corner Radius (0 = capsule)", value: $config.cornerRadius, range: 0...32)
        }
    }

    // MARK: Shadows

    @ViewBuilder
    private var shadows: some View {
        ConfigureSection("Chip Shadow (Inactive)") {
            ConfigureCaption("Shadow is only visible once a shadow color is selected")
            ConfigureSlider("Opacity", value: $config.shadowOpacity, range: 0...1, step: 0.05, decimals: 2)
            ConfigureSlider("Radius", value: $config.shadowRadius, range: 0...30)
            ConfigureSlider("Offset X", value: $config.shadowOffsetX, range: -20...20)
            ConfigureSlider("Offset Y", value: $config.shadowOffsetY, range: -20...20)
            ConfigureColorRow("Shadow Color", selection: $config.shadowColor)
        }

        ConfigureSection("Chip Shadow (Active)") {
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
        ChipGroupView()
    }
    .navigationViewStyle(.stack)
}
