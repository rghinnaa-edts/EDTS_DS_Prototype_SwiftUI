//
//  ToastView.swift
//  EDTS_DS_Prototype_SwiftUI
//
//  Created by Yovita Handayiani on 15/12/26.
//

import SwiftUI
import EDTS_DS_SwiftUI

// MARK: - Config

private enum ToastProduct: String, CaseIterable, Identifiable {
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

private enum ToastFontStyleOption: String, CaseIterable {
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

private enum ToastDurationOption: String, CaseIterable {
    case short = "Short"
    case long = "Long"
    case indefinite = "Indefinite"
    case custom = "Custom"
}

private enum ToastPositionOption: String, CaseIterable {
    case top = "Top"
    case bottom = "Bottom"
}

private var sampleToastAttributedText: AttributedString {
    var text = AttributedString("Attributed toast message")
    if let range = text.range(of: "toast") {
        text[range].font = .system(size: 14, weight: .bold)
        text[range].underlineStyle = .single
    }
    return text
}

private struct ToastConfig: Equatable {
    var product: ToastProduct

    // Toast: state
    var toastState: EDTSToastState = .info

    // Toast: text
    var text: String = "This is a toast message"
    var useAttributedText: Bool = false
    var textColor: Color? = nil

    // Toast: font
    var fontStyle: ToastFontStyleOption = .none
    var fontName: String = ""
    var fontSize: Double? = nil
    var fontWeight: String? = nil

    // Toast: background
    var bgColor: Color? = nil

    // Toast: icon
    var icon: String? = "info.circle.fill"
    var iconTintColor: Color? = nil
    var iconSize: Double? = nil

    // Toast: container
    var spacing: Double? = nil
    var cornerRadius: Double? = nil
    var borderWidth: Double? = nil
    var borderColor: Color? = nil

    // Toast: shadow
    var shadowOpacity: Double? = nil
    var shadowRadius: Double? = nil
    var useCustomShadowOffset: Bool = false
    var shadowOffsetX: Double = 0
    var shadowOffsetY: Double = 2
    var shadowColor: Color? = nil

    // Toast: padding
    var paddingTop: Double? = nil
    var paddingBottom: Double? = nil
    var paddingLeading: Double? = nil
    var paddingTrailing: Double? = nil

    // Toast: action button
    var showButton: Bool = false
    var buttonText: String = "Retry"
    var buttonTextColor: Color? = nil

    // Toast: close icon button
    var showButtonIcon: Bool = false
    var buttonIconTintColor: Color? = nil

    // Manager
    var duration: ToastDurationOption = .long
    var customDuration: Double = 3
    var horizontalPadding: Double = 16
    var position: ToastPositionOption = .bottom
    var offset: Double = 60
    var animation: EDTSToastAnimation = .fade
    var swipeDirection: EDTSToastSwipeDirection = .horizontal

    init() {
        product = ToastProduct(theme: EDTSColor.theme)
    }

    var resolvedDuration: EDTSToastDuration {
        switch duration {
        case .short: return .short
        case .long: return .long
        case .indefinite: return .indefinite
        case .custom: return .custom(customDuration)
        }
    }

    var resolvedOffset: EDTSToastOffsetDirection {
        position == .top ? .top(offset) : .bottom(offset)
    }
}

private let toastStateOptions: [(title: String, value: EDTSToastState)] = [
    ("Info", .info),
    ("Danger", .danger)
]

private let toastFontWeightOptions: [(title: String, value: String?)] = [
    ("Default", nil),
    ("Regular", "regular"),
    ("Medium", "medium"),
    ("Semibold", "semibold"),
    ("Bold", "bold")
]

private let toastIconOptions: [(title: String, value: String?)] = [
    ("None", nil),
    ("Info", "info.circle.fill"),
    ("Check", "checkmark.circle.fill"),
    ("Warning", "exclamationmark.triangle.fill"),
    ("Bell", "bell.fill")
]

private let toastAnimationOptions: [(title: String, value: EDTSToastAnimation)] = [
    ("Fade", .fade),
    ("Slide", .slide)
]

private let toastSwipeOptions: [(title: String, value: EDTSToastSwipeDirection)] = [
    ("Horizontal", .horizontal),
    ("Vertical", .vertical)
]

// MARK: - Toast factory

private func makeToast(from config: ToastConfig) -> EDTSToast {
    let button: EDTSButton? = config.showButton
        ? EDTSButton(
            btnType: .primary,
            btnSize: .small,
            btnState: .default,
            text: config.buttonText.isEmpty ? "Retry" : config.buttonText,
            textColor: config.buttonTextColor ?? EDTSColor.white,
            fontSize: 12,
            fontWeight: "semibold",
            bgColor: .clear,
            rippleColor: .clear,
            paddingTop: 0,
            paddingBottom: 0,
            paddingLeading: 0,
            paddingTrailing: 0
        ) {
            print("Toast button tapped")
        }
        : nil

    let buttonIcon: EDTSButtonIcon? = config.showButtonIcon
        ? EDTSButtonIcon(
            btnType: .primary,
            btnSize: .small,
            btnState: .default,
            icon: Image(systemName: "xmark"),
            iconTintColor: config.buttonIconTintColor ?? EDTSColor.white,
            bgColor: .clear,
            rippleColor: .clear,
            paddingTop: 0,
            paddingBottom: 0,
            paddingLeading: 0,
            paddingTrailing: 0
        ) {
            EDTSToastManager.dismiss()
        }
        : nil

    return EDTSToast(
        toastState: config.toastState,
        text: config.text,
        textAttributed: config.useAttributedText ? sampleToastAttributedText : nil,
        textColor: config.textColor,
        fontStyle: config.fontStyle.font,
        fontName: config.fontName.isEmpty ? nil : config.fontName,
        fontSize: config.fontSize,
        fontWeight: config.fontWeight,
        bgColor: config.bgColor,
        icon: config.icon.map { Image(systemName: $0) },
        iconTintColor: config.iconTintColor,
        iconSize: config.iconSize,
        spacing: config.spacing,
        cornerRadius: config.cornerRadius,
        borderWidth: config.borderWidth,
        borderColor: config.borderColor,
        shadowOpacity: config.shadowOpacity,
        shadowRadius: config.shadowRadius,
        shadowOffset: config.useCustomShadowOffset
            ? CGSize(width: config.shadowOffsetX, height: config.shadowOffsetY)
            : nil,
        shadowColor: config.shadowColor,
        paddingTop: config.paddingTop,
        paddingBottom: config.paddingBottom,
        paddingLeading: config.paddingLeading,
        paddingTrailing: config.paddingTrailing,
        button: button,
        buttonIcon: buttonIcon
    )
}

private func showToast(from config: ToastConfig) {
    EDTSToastManager.show(
        makeToast(from: config),
        duration: config.resolvedDuration,
        horizontalPadding: config.horizontalPadding,
        offsetY: config.resolvedOffset,
        animation: config.animation,
        swipeDirection: config.swipeDirection
    )
}

// MARK: - Screen

struct ToastView: View {

    @State private var config = ToastConfig()
    @State private var showConfig = false
    @State private var reloadID = UUID()

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Preview")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        makeToast(from: config)
                            .id(reloadID)
                    }

                    VStack(spacing: 12) {
                        ConfigureButton("Show Toast") {
                            showToast(from: config)
                        }
                        ConfigureButton("Dismiss Toast") {
                            EDTSToastManager.dismiss()
                        }
                    }
                }
                .padding(16)
                .padding(.top, 24)
            }
        }
        .navigationTitle("Toast")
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
            ToastConfigTray(config: $config)
                .configureTraySheetStyle()
        }
        .onChange(of: config) { _ in reloadID = UUID() }
        .onDisappear { EDTSToastManager.dismiss(animated: false) }
    }
}

// MARK: - Reusable controls

/// Slider for an optional value: off = nil (library default), on = custom value.
private struct ToastOptionalSlider: View {

    let title: String
    @Binding var value: Double?
    let range: ClosedRange<Double>
    let fallback: Double
    var step: Double = 1
    var decimals: Int = 0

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
                ), range: range, step: step, decimals: decimals)
            }
        }
    }
}

// MARK: - Config Tray

private struct ToastConfigTray: View {

    @Binding var config: ToastConfig

    var body: some View {
        ConfigureTray(title: "Configure Toast") {
            managerSection
            variantSection
            contentSection
            styleSection
            iconSection
            actionSection

            ConfigureButton("Reset to default") {
                config = ToastConfig()
            }
        }
    }

    // MARK: Manager

    @ViewBuilder
    private var managerSection: some View {
        ConfigureSection("Show Toast") {
            ConfigureButton("Show Toast") { showToast(from: config) }
            ConfigureButton("Dismiss Toast") { EDTSToastManager.dismiss() }
        }

        ConfigureSection("Manager: Duration") {
            ConfigureChipRow(
                ToastDurationOption.allCases,
                title: { $0.rawValue },
                isSelected: { $0 == config.duration }
            ) { config.duration = $0 }

            if config.duration == .custom {
                ConfigureSlider("Seconds", value: $config.customDuration, range: 1...10, step: 0.5, decimals: 1)
            }
            if config.duration == .indefinite {
                ConfigureCaption("Indefinite toasts stay until dismissed, swiped away or replaced")
            }
        }

        ConfigureSection("Manager: Position & Motion") {
            ConfigureCaption("Position")
            ConfigureChipRow(
                ToastPositionOption.allCases,
                title: { $0.rawValue },
                isSelected: { $0 == config.position }
            ) { config.position = $0 }

            ConfigureSlider("Edge Offset", value: $config.offset, range: 0...200)
            ConfigureSlider("Horizontal Padding", value: $config.horizontalPadding, range: 0...48)

            ConfigureCaption("Animation")
            ConfigureChipRow(
                toastAnimationOptions,
                title: { $0.title },
                isSelected: { $0.value == config.animation }
            ) { config.animation = $0.value }

            ConfigureCaption("Swipe Direction (vertical dismisses toward the nearest edge)")
            ConfigureChipRow(
                toastSwipeOptions,
                title: { $0.title },
                isSelected: { $0.value == config.swipeDirection }
            ) { config.swipeDirection = $0.value }
        }
    }

    // MARK: Variant

    @ViewBuilder
    private var variantSection: some View {
        ConfigureSection("Theme") {
            ConfigureChipRow(
                ToastProduct.allCases,
                title: { $0.rawValue },
                isSelected: { $0 == config.product }
            ) { product in
                EDTSColor.theme = product.theme
                config.product = product
            }
        }

        ConfigureSection("State") {
            ConfigureChipRow(
                toastStateOptions,
                title: { $0.title },
                isSelected: { $0.value == config.toastState }
            ) { config.toastState = $0.value }
        }
    }

    // MARK: Content (text + font)

    @ViewBuilder
    private var contentSection: some View {
        ConfigureSection("Text") {
            ConfigureTextField("Text", placeholder: "This is a toast message", text: $config.text)
                .disabled(config.useAttributedText)
                .opacity(config.useAttributedText ? 0.4 : 1)
            ConfigureToggle("Use Attributed Text", isOn: $config.useAttributedText)
            ConfigureColorRow("Text Color", selection: $config.textColor)
        }

        ConfigureSection("Font") {
            ConfigureCaption("Font Style (overrides name, size & weight)")
            ConfigureChipRow(
                ToastFontStyleOption.allCases,
                title: { $0.rawValue },
                isSelected: { $0 == config.fontStyle }
            ) { config.fontStyle = $0 }

            ConfigureTextField("Font name", text: $config.fontName)
            ToastOptionalSlider(title: "Font Size", value: $config.fontSize, range: 8...32, fallback: 12)
            ConfigureCaption("Font Weight (system font only, ignored with a font name)")
            ConfigureChipRow(
                toastFontWeightOptions,
                title: { $0.title },
                isSelected: { $0.value == config.fontWeight }
            ) { config.fontWeight = $0.value }
        }
    }

    // MARK: Style (background, container, border, padding, shadow)

    @ViewBuilder
    private var styleSection: some View {
        ConfigureSection("Background") {
            ConfigureColorRow("Background Color", selection: $config.bgColor)
        }

        ConfigureSection("Container") {
            ToastOptionalSlider(title: "Corner Radius", value: $config.cornerRadius, range: 0...32, fallback: 8)
            ToastOptionalSlider(title: "Spacing", value: $config.spacing, range: 0...32, fallback: 8)
        }

        ConfigureSection("Border") {
            ToastOptionalSlider(title: "Border Width", value: $config.borderWidth, range: 0...8, fallback: 1)
            ConfigureColorRow("Border Color", selection: $config.borderColor)
        }

        ConfigureSection("Padding") {
            ToastOptionalSlider(title: "Top", value: $config.paddingTop, range: 0...48, fallback: 16)
            ToastOptionalSlider(title: "Bottom", value: $config.paddingBottom, range: 0...48, fallback: 16)
            ToastOptionalSlider(title: "Leading", value: $config.paddingLeading, range: 0...48, fallback: 16)
            ToastOptionalSlider(title: "Trailing", value: $config.paddingTrailing, range: 0...48, fallback: 16)
        }

        ConfigureSection("Shadow") {
            ToastOptionalSlider(
                title: "Opacity",
                value: $config.shadowOpacity,
                range: 0...1,
                fallback: 1,
                step: 0.05,
                decimals: 2
            )
            ToastOptionalSlider(title: "Radius", value: $config.shadowRadius, range: 0...30, fallback: 4)

            ConfigureToggle("Custom Offset", isOn: $config.useCustomShadowOffset)
            Group {
                ConfigureSlider("Offset X", value: $config.shadowOffsetX, range: -20...20)
                ConfigureSlider("Offset Y", value: $config.shadowOffsetY, range: -20...20)
            }
            .disabled(!config.useCustomShadowOffset)
            .opacity(config.useCustomShadowOffset ? 1 : 0.4)

            ConfigureColorRow("Shadow Color", selection: $config.shadowColor)
        }
    }

    // MARK: Icon

    @ViewBuilder
    private var iconSection: some View {
        ConfigureSection("Icon") {
            ConfigureChipRow(
                toastIconOptions,
                title: { $0.title },
                isSelected: { $0.value == config.icon }
            ) { config.icon = $0.value }

            ToastOptionalSlider(title: "Icon Size", value: $config.iconSize, range: 8...48, fallback: 16)
            ConfigureColorRow("Icon Tint Color", selection: $config.iconTintColor)
        }
    }

    // MARK: Action

    @ViewBuilder
    private var actionSection: some View {
        ConfigureSection("Action Button") {
            ConfigureToggle("Show Button", isOn: $config.showButton)
            ConfigureTextField("Button text", placeholder: "Retry", text: $config.buttonText)
                .disabled(!config.showButton)
                .opacity(config.showButton ? 1 : 0.4)
            ConfigureColorRow("Button Text Color", selection: $config.buttonTextColor)
        }

        ConfigureSection("Close Icon Button") {
            ConfigureToggle("Show Icon Button", isOn: $config.showButtonIcon)
            ConfigureColorRow("Icon Tint Color", selection: $config.buttonIconTintColor)
            ConfigureCaption("Tapping it dismisses the toast")
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationView {
        ToastView()
    }
    .navigationViewStyle(.stack)
}
