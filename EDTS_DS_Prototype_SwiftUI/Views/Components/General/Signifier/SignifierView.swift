//
//  SignifierView.swift
//  EDTS_DS_Prototype_SwiftUI
//
//  Created by Yovita Handayiani on 15/12/26.
//

import SwiftUI
import EDTS_DS_SwiftUI

// MARK: - Config

private enum SignifierProduct: String, CaseIterable, Identifiable {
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

private enum SignifierFontStyleOption: String, CaseIterable {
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

private var sampleSignifierAttributedText: AttributedString {
    var text = AttributedString("99+")
    text.font = .system(size: 10, weight: .bold)
    text.underlineStyle = .single
    return text
}

private struct SignifierConfig: Equatable {
    var product: SignifierProduct

    // Variant
    var isIndicator: Bool = false
    var isSkeleton: Bool = false

    // Text
    var text: String = "9"
    var useAttributedText: Bool = false
    var textColor: Color? = nil

    // Font
    var fontStyle: SignifierFontStyleOption = .none
    var fontName: String = ""
    var fontSize: Double = 0
    var fontWeight: String? = nil

    // Background
    var bgColor: Color? = nil
    var bgColorStart: Color? = nil
    var bgColorEnd: Color? = nil
    var bgColorOrientation: Orientation? = nil

    // Container
    var cornerRadius: Double? = nil
    var borderWidth: Double? = nil
    var borderColor: Color? = nil

    // Padding
    var paddingTop: Double? = nil
    var paddingBottom: Double? = nil
    var paddingLeading: Double = 2
    var paddingTrailing: Double = 2

    // Offset (used when attached via .edtsSignifier)
    var offsetX: Double = 2.5
    var offsetY: Double = 4.5

    // Shadow
    var shadowOpacity: Double = 0
    var shadowRadius: Double = 0
    var shadowOffsetX: Double = 0
    var shadowOffsetY: Double = 0
    var shadowColor: Color? = nil

    init() {
        product = SignifierProduct(theme: EDTSColor.theme)
    }
}

private let signifierFontWeightOptions: [(title: String, value: String?)] = [
    ("Default", nil),
    ("Regular", "regular"),
    ("Medium", "medium"),
    ("Semibold", "semibold"),
    ("Bold", "bold")
]

private let signifierOrientationOptions: [(title: String, value: Orientation?)] = [
    ("Default", nil),
    ("Vertical", .vertical),
    ("Horizontal", .horizontal)
]

// MARK: - Screen

struct SignifierView: View {

    @State private var config = SignifierConfig()
    @State private var showConfig = false
    @State private var reloadID = UUID()

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 32) {
                    VStack(spacing: 12) {
                        Text("Standalone")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        signifier
                    }

                    VStack(spacing: 12) {
                        Text("Attached (uses offset X / Y)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Image(systemName: "bell.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 32, height: 32)
                            .foregroundColor(.secondary)
                            .edtsSignifier(signifier)
                    }
                }
                .id(reloadID)
                .padding(16)
                .frame(maxWidth: .infinity)
                .padding(.top, 24)
            }
        }
        .navigationTitle("Signifier")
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
            SignifierConfigTray(config: $config)
                .configureTraySheetStyle()
        }
        .onChange(of: config) { _ in reloadID = UUID() }
    }

    private var signifier: EDTSSignifier {
        EDTSSignifier(
            text: config.text,
            textAttributed: config.useAttributedText ? sampleSignifierAttributedText : nil,
            textColor: config.textColor,
            fontStyle: config.fontStyle.font,
            fontName: config.fontName,
            fontSize: config.fontSize,
            fontWeight: config.fontWeight,
            bgColor: config.bgColor,
            bgColorStart: config.bgColorStart,
            bgColorEnd: config.bgColorEnd,
            bgColorOrientation: config.bgColorOrientation,
            cornerRadius: config.cornerRadius,
            borderWidth: config.borderWidth,
            borderColor: config.borderColor,
            shadowOpacity: config.shadowOpacity,
            shadowOffset: CGSize(width: config.shadowOffsetX, height: config.shadowOffsetY),
            shadowRadius: config.shadowRadius,
            shadowColor: config.shadowColor,
            paddingTop: config.paddingTop,
            paddingBottom: config.paddingBottom,
            paddingLeading: config.paddingLeading,
            paddingTrailing: config.paddingTrailing,
            offsetY: config.offsetY,
            offsetX: config.offsetX,
            isSkeleton: config.isSkeleton,
            isIndicator: config.isIndicator
        )
    }
}

// MARK: - Reusable controls

/// Slider for an optional value: off = nil (library default), on = custom value.
private struct SignifierOptionalSlider: View {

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

private struct SignifierConfigTray: View {

    @Binding var config: SignifierConfig

    var body: some View {
        ConfigureTray(title: "Configure Signifier") {
            variantSection
            textSection
            fontSection
            backgroundSection
            containerSection
            paddingSection
            offsetSection
            shadowSection

            ConfigureButton("Reset to default") {
                config = SignifierConfig()
            }
        }
    }

    // MARK: Variant

    @ViewBuilder
    private var variantSection: some View {
        ConfigureSection("Theme") {
            ConfigureChipRow(
                SignifierProduct.allCases,
                title: { $0.rawValue },
                isSelected: { $0 == config.product }
            ) { product in
                EDTSColor.theme = product.theme
                config.product = product
            }
        }

        ConfigureSection("Variant") {
            ConfigureToggle("Indicator (dot, no text)", isOn: $config.isIndicator)
            ConfigureToggle("Skeleton", isOn: $config.isSkeleton)
            ConfigureCaption("Skeleton takes priority over indicator and badge")
        }
    }

    // MARK: Text

    @ViewBuilder
    private var textSection: some View {
        ConfigureSection("Text") {
            ConfigureTextField("Text", placeholder: "0", text: $config.text)
                .disabled(config.useAttributedText)
                .opacity(config.useAttributedText ? 0.4 : 1)
            ConfigureToggle("Use Attributed Text", isOn: $config.useAttributedText)
            ConfigureColorRow("Text Color", selection: $config.textColor)
        }
    }

    // MARK: Font

    @ViewBuilder
    private var fontSection: some View {
        ConfigureSection("Font") {
            ConfigureCaption("Font Style (overrides name, size & weight)")
            ConfigureChipRow(
                SignifierFontStyleOption.allCases,
                title: { $0.rawValue },
                isSelected: { $0 == config.fontStyle }
            ) { config.fontStyle = $0 }

            ConfigureTextField("Font name", text: $config.fontName)
            ConfigureSlider("Font Size (0 = default)", value: $config.fontSize, range: 0...32)
            ConfigureCaption("Font Weight (only applies with a custom font name or size)")
            ConfigureChipRow(
                signifierFontWeightOptions,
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
            ConfigureCaption("Gradient replaces the solid background")
            ConfigureColorRow("Gradient Start", selection: $config.bgColorStart)
            ConfigureColorRow("Gradient End", selection: $config.bgColorEnd)
            ConfigureCaption("Gradient Orientation (default is horizontal)")
            ConfigureChipRow(
                signifierOrientationOptions,
                title: { $0.title },
                isSelected: { $0.value == config.bgColorOrientation }
            ) { config.bgColorOrientation = $0.value }
        }
    }

    // MARK: Container

    @ViewBuilder
    private var containerSection: some View {
        ConfigureSection("Container") {
            SignifierOptionalSlider(title: "Corner Radius", value: $config.cornerRadius, range: 0...16, fallback: 4)
            ConfigureCaption("Without a custom corner radius the shape is a capsule")
            SignifierOptionalSlider(title: "Border Width", value: $config.borderWidth, range: 0...8, fallback: 1)
            ConfigureColorRow("Border Color", selection: $config.borderColor)
        }
    }

    // MARK: Padding

    @ViewBuilder
    private var paddingSection: some View {
        ConfigureSection("Padding") {
            SignifierOptionalSlider(title: "Top", value: $config.paddingTop, range: 0...16, fallback: 1)
            SignifierOptionalSlider(title: "Bottom", value: $config.paddingBottom, range: 0...16, fallback: 1)
            ConfigureSlider("Leading", value: $config.paddingLeading, range: 0...16)
            ConfigureSlider("Trailing", value: $config.paddingTrailing, range: 0...16)
        }
    }

    // MARK: Offset

    @ViewBuilder
    private var offsetSection: some View {
        ConfigureSection("Offset") {
            ConfigureCaption("Only used when attached with .edtsSignifier(_:)")
            ConfigureSlider("Offset X", value: $config.offsetX, range: -20...20, step: 0.5, decimals: 1)
            ConfigureSlider("Offset Y", value: $config.offsetY, range: -20...20, step: 0.5, decimals: 1)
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
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationView {
        SignifierView()
    }
    .navigationViewStyle(.stack)
}
