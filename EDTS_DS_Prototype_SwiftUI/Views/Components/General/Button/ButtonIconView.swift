//
//  ButtonIconView.swift
//  EDTS_DS_Prototype_SwiftUI
//
//  Created by Yovita Handayiani on 15/12/26.
//

import SwiftUI
import EDTS_DS_SwiftUI

// MARK: - Config

private enum ButtonIconProduct: String, CaseIterable, Identifiable {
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

private struct ButtonIconConfig: Equatable {
    var product: ButtonIconProduct
    var type: BtnType = .primary
    var size: BtnSize = .large
    var state: BtnState = .default

    // Icon (nil = library placeholder)
    var icon: String? = nil
    var iconTintColor: Color? = nil
    var iconDangerTintColor: Color? = nil
    var iconDisabledTintColor: Color? = nil
    var iconSize: Double = 0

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
    var paddingLeading: Double = 8
    var paddingTrailing: Double = 8

    // Badge
    var showBadge: Bool = false
    var badgeText: String = "3"

    init() {
        product = ButtonIconProduct(theme: EDTSColor.theme)
    }
}

private let buttonIconTypeOptions: [(title: String, value: BtnType)] = [
    ("Primary", .primary),
    ("Secondary", .secondary),
    ("Tertiary", .tertiary)
]

private let buttonIconSizeOptions: [(title: String, value: BtnSize)] = [
    ("Small", .small),
    ("Medium", .medium),
    ("Large", .large)
]

private let buttonIconStateOptions: [(title: String, value: BtnState)] = [
    ("Default", .default),
    ("Danger", .danger),
    ("Disabled", .disabled)
]

private let buttonIconOrientationOptions: [(title: String, value: Orientation?)] = [
    ("Default", nil),
    ("Vertical", .vertical),
    ("Horizontal", .horizontal)
]

private let buttonIconIconOptions: [(title: String, value: String?)] = [
    ("Placeholder", nil),
    ("Star", "star.fill"),
    ("Heart", "heart.fill"),
    ("Plus", "plus"),
    ("Arrow", "arrow.right"),
    ("Bell", "bell.fill")
]

// MARK: - Screen

struct ButtonIconView: View {

    @State private var config = ButtonIconConfig()
    @State private var showConfig = false
    @State private var reloadID = UUID()

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                buttonIcon
                    .id(reloadID)
                    .padding(16)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 24)
            }
        }
        .navigationTitle("Button Icon")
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
            ButtonIconConfigTray(config: $config)
                .configureTraySheetStyle()
        }
        .onChange(of: config) { _ in reloadID = UUID() }
    }

    private var buttonIcon: some View {
        EDTSButtonIcon(
            btnType: config.type,
            btnSize: config.size,
            btnState: config.state,
            icon: config.icon.map { Image(systemName: $0) },
            iconTintColor: config.iconTintColor,
            iconDisabledTintColor: config.iconDisabledTintColor,
            iconDangerTintColor: config.iconDangerTintColor,
            iconSize: config.iconSize,
            bgColor: config.bgColor,
            bgDisabledColor: config.bgDisabledColor,
            bgDangerColor: config.bgDangerColor,
            bgColorStart: config.bgColorStart,
            bgColorEnd: config.bgColorEnd,
            bgColorOrientation: config.bgColorOrientation,
            rippleColor: config.rippleColor,
            cornerRadius: config.useCustomCornerRadius ? config.cornerRadius : nil,
            borderWidth: config.borderWidth,
            borderColor: config.borderColor,
            borderDisabledColor: config.borderDisabledColor,
            borderDangerColor: config.borderDangerColor,
            shadowOpacity: config.shadowOpacity,
            shadowRadius: config.shadowRadius,
            shadowOffset: CGSize(width: config.shadowOffsetX, height: config.shadowOffsetY),
            shadowColor: config.shadowColor,
            shadowDisabledColor: config.shadowDisabledColor,
            shadowDangerColor: config.shadowDangerColor,
            paddingTop: config.useCustomPadding ? config.paddingTop : nil,
            paddingBottom: config.useCustomPadding ? config.paddingBottom : nil,
            paddingLeading: config.useCustomPadding ? config.paddingLeading : nil,
            paddingTrailing: config.useCustomPadding ? config.paddingTrailing : nil,
            badge: config.showBadge ? EDTSSignifier(text: config.badgeText) : nil,
            action: { print("Button icon tapped") }
        )
    }
}

// MARK: - Config Tray

private struct ButtonIconConfigTray: View {

    @Binding var config: ButtonIconConfig

    var body: some View {
        ConfigureTray(title: "Configure Button Icon") {
            variantSection
            iconSection
            backgroundSection
            borderSection
            containerSection
            paddingSection
            shadowSection
            badgeSection

            ConfigureButton("Reset to default") {
                config = ButtonIconConfig()
            }
        }
    }

    // MARK: Variant

    @ViewBuilder
    private var variantSection: some View {
        ConfigureSection("Theme") {
            ConfigureChipRow(
                ButtonIconProduct.allCases,
                title: { $0.rawValue },
                isSelected: { $0 == config.product }
            ) { product in
                EDTSColor.theme = product.theme
                config.product = product
            }
        }

        ConfigureSection("Type") {
            ConfigureChipRow(
                buttonIconTypeOptions,
                title: { $0.title },
                isSelected: { $0.value == config.type }
            ) { config.type = $0.value }
        }

        ConfigureSection("Size") {
            ConfigureChipRow(
                buttonIconSizeOptions,
                title: { $0.title },
                isSelected: { $0.value == config.size }
            ) { config.size = $0.value }
        }

        ConfigureSection("State") {
            ConfigureChipRow(
                buttonIconStateOptions,
                title: { $0.title },
                isSelected: { $0.value == config.state }
            ) { config.state = $0.value }
        }
    }

    // MARK: Icon

    @ViewBuilder
    private var iconSection: some View {
        ConfigureSection("Icon") {
            ConfigureChipRow(
                buttonIconIconOptions,
                title: { $0.title },
                isSelected: { $0.value == config.icon }
            ) { config.icon = $0.value }

            ConfigureSlider("Icon Size (0 = default)", value: $config.iconSize, range: 0...48)
            ConfigureColorRow("Icon Tint Color", selection: $config.iconTintColor)
            ConfigureColorRow("Icon Danger Tint Color", selection: $config.iconDangerTintColor)
            ConfigureColorRow("Icon Disabled Tint Color", selection: $config.iconDisabledTintColor)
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
                buttonIconOrientationOptions,
                title: { $0.title },
                isSelected: { $0.value == config.bgColorOrientation }
            ) { config.bgColorOrientation = $0.value }
        }

        ConfigureSection("Ripple") {
            ConfigureColorRow("Ripple Color", selection: $config.rippleColor)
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

    // MARK: Badge

    @ViewBuilder
    private var badgeSection: some View {
        ConfigureSection("Badge") {
            ConfigureToggle("Show Badge", isOn: $config.showBadge)
            ConfigureTextField("Badge text", placeholder: "3", text: $config.badgeText)
                .disabled(!config.showBadge)
                .opacity(config.showBadge ? 1 : 0.4)
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationView {
        ButtonIconView()
    }
    .navigationViewStyle(.stack)
}
