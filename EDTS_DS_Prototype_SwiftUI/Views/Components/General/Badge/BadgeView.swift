//
//  BadgeView.swift
//  EDTS_DS_Prototype_SwiftUI
//
//  Created by Rizka Ghinna Auliya on 25/11/26.
//

import SwiftUI
import EDTS_DS_SwiftUI

// MARK: - Config

private enum BadgeProduct: String, CaseIterable, Identifiable {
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

private let previewBadgeText = "Label"

private struct BadgeConfig: Equatable {
    var product: BadgeProduct

    var text: String = ""
    var textColor: Color? = nil

    var fontName: String
    var fontSize: Double
    var fontWeight: String?

    var showIconLeading: Bool = false
    var iconTintColorLeading: Color? = nil
    var showIconTrailing: Bool = false
    var iconTintColorTrailing: Color? = nil
    var iconSize: Double
    var iconSpacing: Double

    var bgColor: Color? = nil
    var useGradient: Bool = false
    var bgColorStart: Color? = nil
    var bgColorEnd: Color? = nil
    var isGradientHorizontal: Bool = true

    var cornerRadius: Double
    var useCustomCorner: Bool = false
    var cornerRadiusTopLeft: Double
    var cornerRadiusTopRight: Double
    var cornerRadiusBottomLeft: Double
    var cornerRadiusBottomRight: Double

    var borderWidth: Double
    var borderColor: Color? = nil

    var paddingTop: Double
    var paddingBottom: Double
    var paddingLeading: Double
    var paddingTrailing: Double

    var shadowOpacity: Double
    var shadowRadius: Double
    var shadowOffsetX: Double
    var shadowOffsetY: Double
    var shadowColor: Color? = nil

    var isSkeleton: Bool = false

    init() {
        let library = EDTSBadge(text: "")

        product = BadgeProduct(theme: EDTSColor.theme)
        fontName = library.fontName
        fontSize = Double(library.fontSize)
        fontWeight = library.fontWeight
        iconSize = Double(library.iconSize ?? 16)
        iconSpacing = Double(library.iconSpacing)
        cornerRadius = Double(library.cornerRadius)
        cornerRadiusTopLeft = Double(library.cornerRadius)
        cornerRadiusTopRight = Double(library.cornerRadius)
        cornerRadiusBottomLeft = Double(library.cornerRadius)
        cornerRadiusBottomRight = Double(library.cornerRadius)
        borderWidth = Double(library.borderWidth)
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

private let fontWeightOptions: [(title: String, value: String?)] = [
    ("Default", nil),
    ("Regular", "regular"),
    ("Medium", "medium"),
    ("Semibold", "semibold"),
    ("Bold", "bold")
]

// MARK: - Screen

struct BadgeView: View {

    @State private var config = BadgeConfig()
    @State private var showConfig = false
    @State private var reloadID = UUID()

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                badge
                    .id(reloadID)
                    .padding(16)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 24)
            }
        }
        .navigationTitle("Badge")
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
            BadgeConfigTray(config: $config)
                .configureTraySheetStyle()
        }
        .onChange(of: config) { _ in reloadID = UUID() }
    }

    private var badge: some View {
        let defaults = EDTSBadge(text: "")
        let useCorner = config.useCustomCorner

        return EDTSBadge(
            text: config.text.isEmpty ? previewBadgeText : config.text,
            textColor: config.textColor ?? defaults.textColor,
            fontName: config.fontName,
            fontSize: CGFloat(config.fontSize),
            fontWeight: config.fontWeight,
            iconLeading: config.showIconLeading ? Image(systemName: "tag.fill") : nil,
            iconTintColorLeading: config.iconTintColorLeading,
            iconTrailing: config.showIconTrailing ? Image(systemName: "tag.fill") : nil,
            iconTintColorTrailing: config.iconTintColorTrailing,
            iconSize: CGFloat(config.iconSize),
            iconSpacing: CGFloat(config.iconSpacing),
            bgColor: config.bgColor ?? defaults.bgColor,
            bgColorStart: config.useGradient ? (config.bgColorStart ?? defaults.bgColor) : nil,
            bgColorEnd: config.useGradient ? (config.bgColorEnd ?? defaults.bgColor) : nil,
            bgColorOrientation: config.useGradient ? (config.isGradientHorizontal ? .horizontal : .vertical) : nil,
            cornerRadius: CGFloat(config.cornerRadius),
            cornerRadiusTopLeft: useCorner ? CGFloat(config.cornerRadiusTopLeft) : nil,
            cornerRadiusTopRight: useCorner ? CGFloat(config.cornerRadiusTopRight) : nil,
            cornerRadiusBottomLeft: useCorner ? CGFloat(config.cornerRadiusBottomLeft) : nil,
            cornerRadiusBottomRight: useCorner ? CGFloat(config.cornerRadiusBottomRight) : nil,
            borderWidth: CGFloat(config.borderWidth),
            borderColor: config.borderColor ?? defaults.borderColor,
            shadowOpacity: config.shadowOpacity,
            shadowOffset: CGSize(width: config.shadowOffsetX, height: config.shadowOffsetY),
            shadowRadius: CGFloat(config.shadowRadius),
            shadowColor: config.shadowColor ?? defaults.shadowColor,
            paddingTop: CGFloat(config.paddingTop),
            paddingBottom: CGFloat(config.paddingBottom),
            paddingLeading: CGFloat(config.paddingLeading),
            paddingTrailing: CGFloat(config.paddingTrailing),
            isSkeleton: config.isSkeleton
        )
    }
}

// MARK: - Config Tray

private struct BadgeConfigTray: View {

    @Binding var config: BadgeConfig

    var body: some View {
        ConfigureTray(title: "Configure Badge") {
            ConfigureSection("Theme") {
                ConfigureChipRow(
                    BadgeProduct.allCases,
                    title: { $0.rawValue },
                    isSelected: { $0 == config.product }
                ) { product in
                    EDTSColor.theme = product.theme
                    config.product = product
                }
            }

            ConfigureSection("Text") {
                ConfigureTextField("Text", placeholder: previewBadgeText, text: $config.text)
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

            ConfigureSection("Icon") {
                ConfigureToggle("Leading Icon", isOn: $config.showIconLeading)
                ConfigureColorRow("Leading Icon Tint", selection: $config.iconTintColorLeading)
                    .disabled(!config.showIconLeading)
                ConfigureToggle("Trailing Icon", isOn: $config.showIconTrailing)
                ConfigureColorRow("Trailing Icon Tint", selection: $config.iconTintColorTrailing)
                    .disabled(!config.showIconTrailing)
                ConfigureSlider("Icon Size", value: $config.iconSize, range: 8...48)
                ConfigureSlider("Icon Spacing", value: $config.iconSpacing, range: 0...16)
            }

            ConfigureSection("Background") {
                ConfigureColorRow("Background Color", selection: $config.bgColor)
                    .disabled(config.useGradient)
                    .opacity(config.useGradient ? 0.4 : 1)
                ConfigureToggle("Use Gradient", isOn: $config.useGradient)
                Group {
                    ConfigureColorRow("Gradient Start", selection: $config.bgColorStart)
                    ConfigureColorRow("Gradient End", selection: $config.bgColorEnd)
                    ConfigureToggle("Horizontal Gradient", isOn: $config.isGradientHorizontal)
                }
                .disabled(!config.useGradient)
                .opacity(config.useGradient ? 1 : 0.4)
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

            ConfigureSection("Border") {
                ConfigureColorRow("Border Color", selection: $config.borderColor)
                ConfigureSlider("Border Width", value: $config.borderWidth, range: 0...8)
            }

            ConfigureSection("Padding") {
                ConfigureSlider("Top", value: $config.paddingTop, range: 0...48)
                ConfigureSlider("Bottom", value: $config.paddingBottom, range: 0...48)
                ConfigureSlider("Leading", value: $config.paddingLeading, range: 0...48)
                ConfigureSlider("Trailing", value: $config.paddingTrailing, range: 0...48)
            }

            ConfigureSection("Shadow") {
                ConfigureSlider("Opacity", value: $config.shadowOpacity, range: 0...1, step: 0.05, decimals: 2)
                ConfigureSlider("Radius", value: $config.shadowRadius, range: 0...30)
                ConfigureSlider("Offset X", value: $config.shadowOffsetX, range: -20...20)
                ConfigureSlider("Offset Y", value: $config.shadowOffsetY, range: -20...20)
                ConfigureColorRow("Shadow Color", selection: $config.shadowColor)
            }

            ConfigureSection("Skeleton") {
                ConfigureToggle("Skeleton Loading", isOn: $config.isSkeleton)
            }

            ConfigureButton("Reset to default") {
                config = BadgeConfig()
            }
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationView {
        BadgeView()
    }
    .navigationViewStyle(.stack)
}
