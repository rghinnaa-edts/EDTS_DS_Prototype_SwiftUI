//
//  RibbonView.swift
//  EDTS_DS_Prototype_SwiftUI
//
//  Created by Rizka Ghinna Auliya on 25/11/26.
//

import SwiftUI
import EDTS_DS_SwiftUI

// MARK: - Config

private enum RibbonProduct: String, CaseIterable, Identifiable {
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

private let previewRibbonText = "New"

private struct RibbonConfig: Equatable {
    var product: RibbonProduct

    var isStandalone: Bool = false
    var positionHorizontal: EDTSRibbonHPosition
    var positionVertical: EDTSRibbonVPositon
    var useCustomOffset: Bool = false
    var offsetX: Double = 0
    var offsetY: Double = 0

    var text: String = ""
    var textColor: Color? = nil
    var fontName: String
    var fontSize: Double
    var fontWeight: String?

    var bgColor: Color? = nil
    var useGradient: Bool = false
    var bgColorStart: Color? = nil
    var bgColorEnd: Color? = nil
    var triangleColor: Color? = nil

    var cornerRadius: Double
    var paddingTop: Double
    var paddingBottom: Double
    var paddingLeading: Double
    var paddingTrailing: Double

    var shadowOpacity: Double
    var shadowRadius: Double
    var shadowOffsetX: Double
    var shadowOffsetY: Double
    var shadowColor: Color? = nil

    init() {
        let library = EDTSRibbon(text: "")

        product = RibbonProduct(theme: EDTSColor.theme)
        positionHorizontal = library.positionHorizontal
        positionVertical = library.positionVertical
        fontName = library.fontName
        fontSize = Double(library.fontSize)
        fontWeight = library.fontWeight
        cornerRadius = Double(library.cornerRadius)
        paddingTop = Double(library.paddingTop)
        paddingBottom = Double(library.paddingBottom)
        paddingLeading = Double(library.paddingLeading)
        paddingTrailing = Double(library.paddingTrailing)
        shadowOpacity = library.shadowOpacity
        shadowRadius = Double(library.shadowRadius)
        shadowOffsetX = Double(library.shadowOffset.width)
        shadowOffsetY = Double(library.shadowOffset.height)
    }
}

private let horizontalOptions: [(title: String, value: EDTSRibbonHPosition)] = [
    ("Leading", .leading),
    ("Trailing", .trailing)
]

private let verticalOptions: [(title: String, value: EDTSRibbonVPositon)] = [
    ("Default", .defaultV),
    ("Top", .top),
    ("Center", .center),
    ("Bottom", .bottom)
]

private let fontWeightOptions: [(title: String, value: String?)] = [
    ("Default", nil),
    ("Regular", "regular"),
    ("Medium", "medium"),
    ("Semibold", "semibold"),
    ("Bold", "bold")
]

// MARK: - Screen

struct RibbonView: View {

    @State private var config = RibbonConfig()
    @State private var showConfig = false
    @State private var reloadID = UUID()

    var body: some View {
        ScrollView {
            preview
                .id(reloadID)
                .frame(maxWidth: .infinity)
                .padding(.top, 48)
                .padding(.horizontal, 32)
        }
        .navigationTitle("Ribbon")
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
            RibbonConfigTray(config: $config)
                .configureTraySheetStyle()
        }
        .onChange(of: config) { _ in reloadID = UUID() }
    }

    @ViewBuilder
    private var preview: some View {
        if config.isStandalone {
            ribbon(
                offsetX: config.useCustomOffset ? CGFloat(config.offsetX) : 0,
                offsetY: config.useCustomOffset ? CGFloat(config.offsetY) : 0
            )
        } else {
            sampleHost
                .ribbon(
                    ribbon(
                        offsetX: config.useCustomOffset ? CGFloat(config.offsetX) : nil,
                        offsetY: config.useCustomOffset ? CGFloat(config.offsetY) : nil
                    )
                )
        }
    }

    private var sampleHost: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(EDTSColor.grey20)
            .frame(width: 240, height: 160)
            .overlay(
                Text("Host view")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            )
    }

    private func ribbon(offsetX: CGFloat?, offsetY: CGFloat?) -> EDTSRibbon {
        let defaults = EDTSRibbon(text: "")

        return EDTSRibbon(
            text: config.text.isEmpty ? previewRibbonText : config.text,
            textColor: config.textColor ?? defaults.textColor,
            fontName: config.fontName,
            fontSize: CGFloat(config.fontSize),
            fontWeight: config.fontWeight,
            positionHorizontal: config.positionHorizontal,
            positionVertical: config.positionVertical,
            triangleColor: config.triangleColor ?? defaults.triangleColor,
            bgColor: config.bgColor ?? defaults.bgColor,
            bgColorStart: config.useGradient ? (config.bgColorStart ?? defaults.bgColor) : nil,
            bgColorEnd: config.useGradient ? (config.bgColorEnd ?? defaults.bgColor) : nil,
            shadowColor: config.shadowColor ?? defaults.shadowColor,
            shadowOpacity: config.shadowOpacity,
            shadowRadius: CGFloat(config.shadowRadius),
            shadowOffset: CGSize(width: config.shadowOffsetX, height: config.shadowOffsetY),
            cornerRadius: CGFloat(config.cornerRadius),
            paddingTop: CGFloat(config.paddingTop),
            paddingLeading: CGFloat(config.paddingLeading),
            paddingBottom: CGFloat(config.paddingBottom),
            paddingTrailing: CGFloat(config.paddingTrailing),
            offsetX: offsetX,
            offsetY: offsetY
        )
    }
}

// MARK: - Config Tray

private struct RibbonConfigTray: View {

    @Binding var config: RibbonConfig

    var body: some View {
        ConfigureTray(title: "Configure Ribbon") {
            ConfigureSection("Theme") {
                ConfigureChipRow(
                    RibbonProduct.allCases,
                    title: { $0.rawValue },
                    isSelected: { $0 == config.product }
                ) { product in
                    EDTSColor.theme = product.theme
                    config.product = product
                }
            }

            ConfigureSection("Placement") {
                ConfigureToggle("Standalone (no host view)", isOn: $config.isStandalone)

                ConfigureCaption("Horizontal Position")
                ConfigureChipRow(
                    horizontalOptions,
                    title: { $0.title },
                    isSelected: { $0.value == config.positionHorizontal }
                ) { option in
                    config.positionHorizontal = option.value
                }

                ConfigureCaption("Vertical Position")
                ConfigureChipRow(
                    verticalOptions,
                    title: { $0.title },
                    isSelected: { $0.value == config.positionVertical }
                ) { option in
                    config.positionVertical = option.value
                }
                .disabled(config.isStandalone)

                ConfigureToggle("Custom Offset", isOn: $config.useCustomOffset)
                Group {
                    ConfigureSlider("Offset X", value: $config.offsetX, range: -40...40)
                    ConfigureSlider("Offset Y", value: $config.offsetY, range: -40...40)
                }
                .disabled(!config.useCustomOffset)
                .opacity(config.useCustomOffset ? 1 : 0.4)
            }

            ConfigureSection("Text") {
                ConfigureTextField("Text", placeholder: previewRibbonText, text: $config.text)
                ConfigureColorRow("Text Color", selection: $config.textColor)
            }

            ConfigureSection("Font") {
                ConfigureTextField("Font name", text: $config.fontName)
                ConfigureSlider("Font Size (0 = default)", value: $config.fontSize, range: 0...32)
                ConfigureCaption("Font Weight")
                ConfigureChipRow(
                    fontWeightOptions,
                    title: { $0.title },
                    isSelected: { $0.value == config.fontWeight }
                ) { option in
                    config.fontWeight = option.value
                }
            }

            ConfigureSection("Colors") {
                ConfigureColorRow("Background Color", selection: $config.bgColor)
                    .disabled(config.useGradient)
                    .opacity(config.useGradient ? 0.4 : 1)
                ConfigureToggle("Use Gradient", isOn: $config.useGradient)
                Group {
                    ConfigureColorRow("Gradient Start", selection: $config.bgColorStart)
                    ConfigureColorRow("Gradient End", selection: $config.bgColorEnd)
                }
                .disabled(!config.useGradient)
                .opacity(config.useGradient ? 1 : 0.4)
                ConfigureColorRow("Triangle Color", selection: $config.triangleColor)
            }

            ConfigureSection("Container") {
                ConfigureSlider("Corner Radius", value: $config.cornerRadius, range: 0...16)
            }

            ConfigureSection("Padding") {
                ConfigureSlider("Top", value: $config.paddingTop, range: 0...24)
                ConfigureSlider("Bottom", value: $config.paddingBottom, range: 0...24)
                ConfigureSlider("Leading", value: $config.paddingLeading, range: 0...24)
                ConfigureSlider("Trailing", value: $config.paddingTrailing, range: 0...24)
            }

            ConfigureSection("Shadow") {
                ConfigureSlider("Opacity", value: $config.shadowOpacity, range: 0...1, step: 0.05, decimals: 2)
                ConfigureSlider("Radius", value: $config.shadowRadius, range: 0...30)
                ConfigureSlider("Offset X", value: $config.shadowOffsetX, range: -20...20)
                ConfigureSlider("Offset Y", value: $config.shadowOffsetY, range: -20...20)
                ConfigureColorRow("Shadow Color", selection: $config.shadowColor)
            }

            ConfigureButton("Reset to default") {
                config = RibbonConfig()
            }
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationView {
        RibbonView()
    }
    .navigationViewStyle(.stack)
}
