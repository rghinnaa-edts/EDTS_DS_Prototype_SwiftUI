//
//  ToggleView.swift
//  EDTS_DS_Prototype_SwiftUI
//
//  Created by Rizka Ghinna Auliya on 25/11/26.
//

import SwiftUI
import EDTS_DS_SwiftUI

// MARK: - Config

private enum ToggleProduct: String, CaseIterable, Identifiable {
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

private let previewTitle = "Title Here"
private let previewDesc = "Body text"

private struct ToggleConfig: Equatable {
    var product: ToggleProduct

    var showTitle: Bool = true
    var title: String = ""
    var titleColor: Color? = nil
    var titleFontName: String
    var titleFontSize: Double
    var titleFontWeight: String

    var showDesc: Bool = true
    var desc: String = ""
    var descColor: Color? = nil
    var descFontName: String
    var descFontSize: Double
    var descFontWeight: String

    var trackTintColor: Color? = nil
    var trackActiveTintColor: Color? = nil
    var trackWidth: Double

    var indicatorTintColor: Color? = nil
    var indicatorActiveTintColor: Color? = nil
    var indicatorPadding: Double
    var indicatorSize: Double

    var useIcon: Bool = false
    var iconTintColor: Color? = nil
    var iconActiveTintColor: Color? = nil
    var iconPadding: Double

    var spacing: Double
    var textSpacing: Double
    var useCustomCornerRadius: Bool = false
    var cornerRadius: Double

    var shadowOpacity: Double
    var shadowRadius: Double
    var shadowOffsetX: Double
    var shadowOffsetY: Double
    var shadowColor: Color? = nil

    var indicatorShadowOpacity: Double
    var indicatorShadowRadius: Double
    var indicatorShadowOffsetX: Double
    var indicatorShadowOffsetY: Double
    var indicatorShadowColor: Color? = nil

    init() {
        let library = EDTSToggle(isActive: .constant(false))

        product = ToggleProduct(theme: EDTSColor.theme)
        titleFontName = library.titleFontName
        titleFontSize = library.titleFontSize
        titleFontWeight = library.titleFontWeight
        descFontName = library.descFontName
        descFontSize = library.descFontSize
        descFontWeight = library.descFontWeight
        trackWidth = library.trackWidth
        indicatorPadding = library.indicatorPadding
        indicatorSize = library.indicatorSize
        iconPadding = Double(library.iconPadding)
        spacing = library.spacing
        textSpacing = library.textSpacing
        cornerRadius = (library.indicatorSize + library.indicatorPadding * 2) / 2
        shadowOpacity = library.shadowOpacity
        shadowRadius = library.shadowRadius
        shadowOffsetX = Double(library.shadowOffset.width)
        shadowOffsetY = Double(library.shadowOffset.height)
        indicatorShadowOpacity = library.indicatorShadowOpacity
        indicatorShadowRadius = library.indicatorShadowRadius
        indicatorShadowOffsetX = Double(library.indicatorShadowOffset.width)
        indicatorShadowOffsetY = Double(library.indicatorShadowOffset.height)
    }
}

/// An empty string means "use the default weight" for `EDTSToggle`.
private let fontWeightOptions: [(title: String, value: String)] = [
    ("Default", ""),
    ("Regular", "regular"),
    ("Medium", "medium"),
    ("Semibold", "semibold"),
    ("Bold", "bold")
]

// MARK: - Screen

struct ToggleView: View {

    @State private var config = ToggleConfig()
    @State private var showConfig = false
    @State private var isActive = true
    @State private var reloadID = UUID()

    var body: some View {
        ScrollView {
            toggle
                .id(reloadID)
                .padding(16)
                .frame(maxWidth: .infinity)
                .padding(.top, 24)
        }
        .navigationTitle("Toggle")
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
            ToggleConfigTray(config: $config, isActive: $isActive)
                .configureTraySheetStyle()
        }
        .onChange(of: config) { _ in reloadID = UUID() }
    }

    private var toggle: some View {
        let defaults = EDTSToggle(isActive: .constant(false))

        return EDTSToggle(
            isActive: $isActive,
            title: config.showTitle ? (config.title.isEmpty ? previewTitle : config.title) : nil,
            titleColor: config.titleColor ?? defaults.titleColor,
            titleFontName: config.titleFontName,
            titleFontSize: config.titleFontSize,
            titleFontWeight: config.titleFontWeight,
            desc: config.showDesc ? (config.desc.isEmpty ? previewDesc : config.desc) : nil,
            descColor: config.descColor ?? defaults.descColor,
            descFontName: config.descFontName,
            descFontSize: config.descFontSize,
            descFontWeight: config.descFontWeight,
            trackTintColor: config.trackTintColor ?? defaults.trackTintColor,
            trackActiveTintColor: config.trackActiveTintColor ?? defaults.trackActiveTintColor,
            trackWidth: config.trackWidth,
            indicatorTintColor: config.indicatorTintColor ?? defaults.indicatorTintColor,
            indicatorActiveTintColor: config.indicatorActiveTintColor ?? defaults.indicatorActiveTintColor,
            indicatorPadding: config.indicatorPadding,
            indicatorSize: config.indicatorSize,
            icon: config.useIcon ? Image(systemName: "bell") : nil,
            iconActive: config.useIcon ? Image(systemName: "bell.fill") : nil,
            iconTintColor: config.iconTintColor ?? EDTSColor.grey50,
            iconActiveTintColor: config.iconActiveTintColor ?? EDTSColor.blue50,
            iconPadding: CGFloat(config.iconPadding),
            spacing: config.spacing,
            textSpacing: config.textSpacing,
            cornerRadius: config.useCustomCornerRadius ? config.cornerRadius : nil,
            shadowColor: config.shadowColor ?? defaults.shadowColor,
            shadowOpacity: config.shadowOpacity,
            shadowOffset: CGSize(width: config.shadowOffsetX, height: config.shadowOffsetY),
            shadowRadius: config.shadowRadius,
            indicatorShadowColor: config.indicatorShadowColor ?? defaults.indicatorShadowColor,
            indicatorShadowOpacity: config.indicatorShadowOpacity,
            indicatorShadowOffset: CGSize(width: config.indicatorShadowOffsetX, height: config.indicatorShadowOffsetY),
            indicatorShadowRadius: config.indicatorShadowRadius,
            onToggle: { print("Toggle changed: \($0)") }
        )
    }
}

// MARK: - Config Tray

private struct ToggleConfigTray: View {

    @Binding var config: ToggleConfig
    @Binding var isActive: Bool

    var body: some View {
        ConfigureTray(title: "Configure Toggle") {
            ConfigureSection("Theme") {
                ConfigureChipRow(
                    ToggleProduct.allCases,
                    title: { $0.rawValue },
                    isSelected: { $0 == config.product }
                ) { product in
                    EDTSColor.theme = product.theme
                    config.product = product
                }
            }

            ConfigureSection("State") {
                ConfigureToggle("Active", isOn: $isActive)
            }

            ConfigureSection("Title") {
                ConfigureToggle("Show Title", isOn: $config.showTitle)
                ConfigureTextField("Title", placeholder: previewTitle, text: $config.title)
                ConfigureColorRow("Title Color", selection: $config.titleColor)
                ConfigureTextField("Font name", text: $config.titleFontName)
                ConfigureSlider("Font Size (0 = default)", value: $config.titleFontSize, range: 0...32)
                ConfigureCaption("Font Weight")
                ConfigureChipRow(
                    fontWeightOptions,
                    title: { $0.title },
                    isSelected: { $0.value == config.titleFontWeight }
                ) { option in
                    config.titleFontWeight = option.value
                }
            }

            ConfigureSection("Description") {
                ConfigureToggle("Show Description", isOn: $config.showDesc)
                ConfigureTextField("Description", placeholder: previewDesc, text: $config.desc)
                ConfigureColorRow("Description Color", selection: $config.descColor)
                ConfigureTextField("Font name", text: $config.descFontName)
                ConfigureSlider("Font Size (0 = default)", value: $config.descFontSize, range: 0...32)
                ConfigureCaption("Font Weight")
                ConfigureChipRow(
                    fontWeightOptions,
                    title: { $0.title },
                    isSelected: { $0.value == config.descFontWeight }
                ) { option in
                    config.descFontWeight = option.value
                }
            }

            ConfigureSection("Track") {
                ConfigureColorRow("Track Color", selection: $config.trackTintColor)
                ConfigureColorRow("Track Active Color", selection: $config.trackActiveTintColor)
                ConfigureSlider("Track Width", value: $config.trackWidth, range: 24...96)
            }

            ConfigureSection("Indicator") {
                ConfigureColorRow("Indicator Color", selection: $config.indicatorTintColor)
                ConfigureColorRow("Indicator Active Color", selection: $config.indicatorActiveTintColor)
                ConfigureSlider("Indicator Size", value: $config.indicatorSize, range: 8...40)
                ConfigureSlider("Indicator Padding", value: $config.indicatorPadding, range: 0...12)
            }

            ConfigureSection("Icon") {
                ConfigureToggle("Show Icon (bell / bell.fill)", isOn: $config.useIcon)
                Group {
                    ConfigureColorRow("Icon Tint Color", selection: $config.iconTintColor)
                    ConfigureColorRow("Icon Active Tint Color", selection: $config.iconActiveTintColor)
                    ConfigureSlider("Icon Padding", value: $config.iconPadding, range: 0...12)
                }
                .disabled(!config.useIcon)
                .opacity(config.useIcon ? 1 : 0.4)
            }

            ConfigureSection("Layout") {
                ConfigureSlider("Spacing", value: $config.spacing, range: 0...32)
                ConfigureSlider("Text Spacing", value: $config.textSpacing, range: 0...16)
                ConfigureToggle("Custom Corner Radius", isOn: $config.useCustomCornerRadius)
                ConfigureSlider("Corner Radius", value: $config.cornerRadius, range: 0...32)
                    .disabled(!config.useCustomCornerRadius)
                    .opacity(config.useCustomCornerRadius ? 1 : 0.4)
            }

            ConfigureSection("Track Shadow") {
                ConfigureSlider("Opacity", value: $config.shadowOpacity, range: 0...1, step: 0.05, decimals: 2)
                ConfigureSlider("Radius", value: $config.shadowRadius, range: 0...30)
                ConfigureSlider("Offset X", value: $config.shadowOffsetX, range: -20...20)
                ConfigureSlider("Offset Y", value: $config.shadowOffsetY, range: -20...20)
                ConfigureColorRow("Shadow Color", selection: $config.shadowColor)
            }

            ConfigureSection("Indicator Shadow") {
                ConfigureSlider("Opacity", value: $config.indicatorShadowOpacity, range: 0...1, step: 0.05, decimals: 2)
                ConfigureSlider("Radius", value: $config.indicatorShadowRadius, range: 0...30)
                ConfigureSlider("Offset X", value: $config.indicatorShadowOffsetX, range: -20...20)
                ConfigureSlider("Offset Y", value: $config.indicatorShadowOffsetY, range: -20...20)
                ConfigureColorRow("Shadow Color", selection: $config.indicatorShadowColor)
            }

            ConfigureButton("Reset to default") {
                config = ToggleConfig()
                isActive = true
            }
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationView {
        ToggleView()
    }
    .navigationViewStyle(.stack)
}
