//
//  ButtonView.swift
//  EDTS_DS_Prototype_SwiftUI
//
//  Created by Yovita Handayiani on 15/12/26.
//

import SwiftUI
import EDTS_DS_SwiftUI

// MARK: - Config

private enum ButtonProduct: String, CaseIterable, Identifiable {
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

private enum ButtonFontStyleOption: String, CaseIterable {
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

private var sampleAttributedText: AttributedString {
    var text = AttributedString("Attributed Button")
    if let range = text.range(of: "Button") {
        text[range].font = .system(size: 16, weight: .bold)
        text[range].underlineStyle = .single
    }
    return text
}

private struct ButtonConfig: Equatable {
    var product: ButtonProduct
    var type: BtnType = .primary
    var size: BtnSize = .large
    var state: BtnState = .default

    // Text
    var text: String = "Button"
    var useAttributedText: Bool = false
    var textColor: Color? = nil
    var textDangerColor: Color? = nil
    var textDisabledColor: Color? = nil

    // Font
    var fontStyle: ButtonFontStyleOption = .none
    var fontName: String = ""
    var fontSize: Double = 0
    var fontWeight: String? = nil

    // Background
    var bgColor: Color? = nil
    var bgDangerColor: Color? = nil
    var bgDisabledColor: Color? = nil
    var bgColorStart: Color? = nil
    var bgColorEnd: Color? = nil
    var bgColorOrientation: Orientation? = nil
    var rippleColor: Color? = nil

    // Container
    var useCustomCornerRadius: Bool = false
    var cornerRadius: Double = 8
    var useMaxWidth: Bool = false
    var maxWidth: Double = 240

    // Icon
    var iconLeading: String? = nil
    var iconTintColorLeading: Color? = nil
    var iconDangerTintColorLeading: Color? = nil
    var iconDisabledTintColorLeading: Color? = nil
    var iconTrailing: String? = nil
    var iconTintColorTrailing: Color? = nil
    var iconDangerTintColorTrailing: Color? = nil
    var iconDisabledTintColorTrailing: Color? = nil
    var iconSpacing: Double = 0
    var iconSize: Double = 0
    var iconAlignment: BtnIconAlignment = .centered

    // Border
    var borderWidth: Double = 0
    var borderColor: Color? = nil
    var borderDangerColor: Color? = nil
    var borderDisabledColor: Color? = nil

    // Shadow
    var shadowOpacity: Double = 0
    var shadowRadius: Double = 0
    var shadowOffsetX: Double = 0
    var shadowOffsetY: Double = 0
    var shadowColor: Color? = nil
    var shadowDangerColor: Color? = nil
    var shadowDisabledColor: Color? = nil

    // Padding
    var useCustomPadding: Bool = false
    var paddingTop: Double = 8
    var paddingBottom: Double = 8
    var paddingLeading: Double = 12
    var paddingTrailing: Double = 12

    init() {
        product = ButtonProduct(theme: EDTSColor.theme)
    }
}

private let typeOptions: [(title: String, value: BtnType)] = [
    ("Primary", .primary),
    ("Secondary", .secondary),
    ("Tertiary", .tertiary)
]

private let sizeOptions: [(title: String, value: BtnSize)] = [
    ("Small", .small),
    ("Medium", .medium),
    ("Large", .large)
]

private let stateOptions: [(title: String, value: BtnState)] = [
    ("Default", .default),
    ("Danger", .danger),
    ("Disabled", .disabled)
]

private let fontWeightOptions: [(title: String, value: String?)] = [
    ("Default", nil),
    ("Regular", "regular"),
    ("Medium", "medium"),
    ("Semibold", "semibold"),
    ("Bold", "bold")
]

private let orientationOptions: [(title: String, value: Orientation?)] = [
    ("Default", nil),
    ("Vertical", .vertical),
    ("Horizontal", .horizontal)
]

private let iconAlignmentOptions: [(title: String, value: BtnIconAlignment)] = [
    ("Centered", .centered),
    ("Horizontal", .horizontal),
    ("Vertical", .vertical)
]

private let iconOptions: [(title: String, value: String?)] = [
    ("None", nil),
    ("Star", "star.fill"),
    ("Heart", "heart.fill"),
    ("Plus", "plus"),
    ("Arrow", "arrow.right"),
    ("Bell", "bell.fill")
]

// MARK: - Screen

public struct ButtonView: View {

    @State private var config = ButtonConfig()
    @State private var showConfig = false
    @State private var reloadID = UUID()

    public var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                button
                    .id(reloadID)
                    .padding(16)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 24)
            }
        }
        .navigationTitle("Button")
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
            ButtonConfigTray(config: $config)
                .configureTraySheetStyle()
        }
        .onChange(of: config) { _ in reloadID = UUID() }
    }

    private var button: some View {
        EDTSButton(
            btnType: config.type,
            btnSize: config.size,
            btnState: config.state,
            text: config.text.isEmpty ? "Button" : config.text,
            textAttributed: config.useAttributedText ? sampleAttributedText : nil,
            textColor: config.textColor,
            textDangerColor: config.textDangerColor,
            textDisabledColor: config.textDisabledColor,
            fontStyle: config.fontStyle.font,
            fontName: config.fontName,
            fontSize: config.fontSize,
            fontWeight: config.fontWeight,
            bgColor: config.bgColor,
            bgDangerColor: config.bgDangerColor,
            bgDisabledColor: config.bgDisabledColor,
            bgColorStart: config.bgColorStart,
            bgColorEnd: config.bgColorEnd,
            bgColorOrientation: config.bgColorOrientation,
            rippleColor: config.rippleColor,
            cornerRadius: config.useCustomCornerRadius ? config.cornerRadius : nil,
            maxWidth: config.useMaxWidth ? config.maxWidth : nil,
            iconLeading: config.iconLeading.map { Image(systemName: $0) },
            iconTintColorLeading: config.iconTintColorLeading,
            iconDangerTintColorLeading: config.iconDangerTintColorLeading,
            iconDisabledTintColorLeading: config.iconDisabledTintColorLeading,
            iconTrailing: config.iconTrailing.map { Image(systemName: $0) },
            iconTintColorTrailing: config.iconTintColorTrailing,
            iconDangerTintColorTrailing: config.iconDangerTintColorTrailing,
            iconDisabledTintColorTrailing: config.iconDisabledTintColorTrailing,
            iconSpacing: config.iconSpacing,
            iconSize: config.iconSize,
            iconAlignment: config.iconAlignment,
            borderWidth: config.borderWidth,
            borderColor: config.borderColor,
            borderDangerColor: config.borderDangerColor,
            borderDisabledColor: config.borderDisabledColor,
            shadowOpacity: config.shadowOpacity,
            shadowRadius: config.shadowRadius,
            shadowOffset: CGSize(width: config.shadowOffsetX, height: config.shadowOffsetY),
            shadowColor: config.shadowColor,
            shadowDangerColor: config.shadowDangerColor,
            shadowDisabledColor: config.shadowDisabledColor,
            paddingTop: config.useCustomPadding ? config.paddingTop : nil,
            paddingBottom: config.useCustomPadding ? config.paddingBottom : nil,
            paddingLeading: config.useCustomPadding ? config.paddingLeading : nil,
            paddingTrailing: config.useCustomPadding ? config.paddingTrailing : nil,
            action: { print("Button tapped") }
        )
    }
}

// MARK: - Config Tray

private struct ButtonConfigTray: View {

    @Binding var config: ButtonConfig

    var body: some View {
        ConfigureTray(title: "Configure Button") {
            variantSection
            textSection
            fontSection
            backgroundSection
            iconSection
            borderSection
            containerSection
            paddingSection
            shadowSection

            ConfigureButton("Reset to default") {
                config = ButtonConfig()
            }
        }
    }

    // MARK: Variant

    @ViewBuilder
    private var variantSection: some View {
        ConfigureSection("Theme") {
            ConfigureChipRow(
                ButtonProduct.allCases,
                title: { $0.rawValue },
                isSelected: { $0 == config.product }
            ) { product in
                EDTSColor.theme = product.theme
                config.product = product
            }
        }

        ConfigureSection("Type") {
            ConfigureChipRow(
                typeOptions,
                title: { $0.title },
                isSelected: { $0.value == config.type }
            ) { config.type = $0.value }
        }

        ConfigureSection("Size") {
            ConfigureChipRow(
                sizeOptions,
                title: { $0.title },
                isSelected: { $0.value == config.size }
            ) { config.size = $0.value }
        }

        ConfigureSection("State") {
            ConfigureChipRow(
                stateOptions,
                title: { $0.title },
                isSelected: { $0.value == config.state }
            ) { config.state = $0.value }
        }
    }

    // MARK: Text

    @ViewBuilder
    private var textSection: some View {
        ConfigureSection("Text") {
            ConfigureTextField("Text", placeholder: "Button", text: $config.text)
                .disabled(config.useAttributedText)
                .opacity(config.useAttributedText ? 0.4 : 1)
            ConfigureToggle("Use Attributed Text", isOn: $config.useAttributedText)
            ConfigureColorRow("Text Color", selection: $config.textColor)
            ConfigureColorRow("Text Danger Color", selection: $config.textDangerColor)
            ConfigureColorRow("Text Disabled Color", selection: $config.textDisabledColor)
        }
    }

    // MARK: Font

    @ViewBuilder
    private var fontSection: some View {
        ConfigureSection("Font") {
            ConfigureCaption("Font Style (overrides name, size & weight)")
            ConfigureChipRow(
                ButtonFontStyleOption.allCases,
                title: { $0.rawValue },
                isSelected: { $0 == config.fontStyle }
            ) { config.fontStyle = $0 }

            ConfigureTextField("Font name", text: $config.fontName)
            ConfigureSlider("Font Size (0 = default)", value: $config.fontSize, range: 0...32)
            ConfigureCaption("Font Weight")
            ConfigureChipRow(
                fontWeightOptions,
                title: { $0.title },
                isSelected: { $0.value == config.fontWeight }
            ) { config.fontWeight = $0.value }
        }
    }

    // MARK: Background

    @ViewBuilder
    private var backgroundSection: some View {
        ConfigureSection("Background") {
            ConfigureColorRow("Background Color", selection: $config.bgColor)
            ConfigureColorRow("Background Danger Color", selection: $config.bgDangerColor)
            ConfigureColorRow("Background Disabled Color", selection: $config.bgDisabledColor)
        }

        ConfigureSection("Gradient") {
            ConfigureCaption("Gradient replaces the solid background and turns off the ripple")
            ConfigureColorRow("Gradient Start", selection: $config.bgColorStart)
            ConfigureColorRow("Gradient End", selection: $config.bgColorEnd)
            ConfigureCaption("Gradient Orientation")
            ConfigureChipRow(
                orientationOptions,
                title: { $0.title },
                isSelected: { $0.value == config.bgColorOrientation }
            ) { config.bgColorOrientation = $0.value }
        }

        ConfigureSection("Ripple") {
            ConfigureColorRow("Ripple Color", selection: $config.rippleColor)
        }
    }

    // MARK: Icon

    @ViewBuilder
    private var iconSection: some View {
        ConfigureSection("Icon") {
            ConfigureCaption("Icon Alignment")
            ConfigureChipRow(
                iconAlignmentOptions,
                title: { $0.title },
                isSelected: { $0.value == config.iconAlignment }
            ) { config.iconAlignment = $0.value }

            ConfigureSlider("Icon Size (0 = default)", value: $config.iconSize, range: 0...48)
            ConfigureSlider("Icon Spacing (0 = default)", value: $config.iconSpacing, range: 0...32)
        }

        ConfigureSection("Leading Icon") {
            ConfigureChipRow(
                iconOptions,
                title: { $0.title },
                isSelected: { $0.value == config.iconLeading }
            ) { config.iconLeading = $0.value }

            ConfigureColorRow("Tint Color", selection: $config.iconTintColorLeading)
            ConfigureColorRow("Danger Tint Color", selection: $config.iconDangerTintColorLeading)
            ConfigureColorRow("Disabled Tint Color", selection: $config.iconDisabledTintColorLeading)
        }

        ConfigureSection("Trailing Icon") {
            ConfigureChipRow(
                iconOptions,
                title: { $0.title },
                isSelected: { $0.value == config.iconTrailing }
            ) { config.iconTrailing = $0.value }

            ConfigureColorRow("Tint Color", selection: $config.iconTintColorTrailing)
            ConfigureColorRow("Danger Tint Color", selection: $config.iconDangerTintColorTrailing)
            ConfigureColorRow("Disabled Tint Color", selection: $config.iconDisabledTintColorTrailing)
        }
    }

    // MARK: Border

    @ViewBuilder
    private var borderSection: some View {
        ConfigureSection("Border") {
            ConfigureSlider("Border Width (0 = default)", value: $config.borderWidth, range: 0...8)
            ConfigureColorRow("Border Color", selection: $config.borderColor)
            ConfigureColorRow("Border Danger Color", selection: $config.borderDangerColor)
            ConfigureColorRow("Border Disabled Color", selection: $config.borderDisabledColor)
        }
    }

    // MARK: Container

    @ViewBuilder
    private var containerSection: some View {
        ConfigureSection("Container") {
            ConfigureToggle("Custom Corner Radius", isOn: $config.useCustomCornerRadius)
            ConfigureSlider("Corner Radius", value: $config.cornerRadius, range: 0...32)
                .disabled(!config.useCustomCornerRadius)
                .opacity(config.useCustomCornerRadius ? 1 : 0.4)

            ConfigureToggle("Custom Max Width", isOn: $config.useMaxWidth)
            ConfigureSlider("Max Width", value: $config.maxWidth, range: 80...400)
                .disabled(!config.useMaxWidth)
                .opacity(config.useMaxWidth ? 1 : 0.4)
        }
    }

    // MARK: Padding

    @ViewBuilder
    private var paddingSection: some View {
        ConfigureSection("Padding") {
            ConfigureToggle("Custom Padding", isOn: $config.useCustomPadding)
            Group {
                ConfigureSlider("Top", value: $config.paddingTop, range: 0...48)
                ConfigureSlider("Bottom", value: $config.paddingBottom, range: 0...48)
                ConfigureSlider("Leading", value: $config.paddingLeading, range: 0...48)
                ConfigureSlider("Trailing", value: $config.paddingTrailing, range: 0...48)
            }
            .disabled(!config.useCustomPadding)
            .opacity(config.useCustomPadding ? 1 : 0.4)
        }
    }

    // MARK: Shadow

    @ViewBuilder
    private var shadowSection: some View {
        ConfigureSection("Shadow") {
            ConfigureCaption("Shadow is only visible once a shadow color is selected")
            ConfigureSlider("Opacity", value: $config.shadowOpacity, range: 0...1, step: 0.05, decimals: 2)
            ConfigureSlider("Radius", value: $config.shadowRadius, range: 0...30)
            ConfigureSlider("Offset X", value: $config.shadowOffsetX, range: -20...20)
            ConfigureSlider("Offset Y", value: $config.shadowOffsetY, range: -20...20)
            ConfigureColorRow("Shadow Color", selection: $config.shadowColor)
            ConfigureColorRow("Shadow Danger Color", selection: $config.shadowDangerColor)
            ConfigureColorRow("Shadow Disabled Color", selection: $config.shadowDisabledColor)
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationView {
        ButtonView()
    }
    .navigationViewStyle(.stack)
}
