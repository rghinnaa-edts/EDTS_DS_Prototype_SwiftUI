//
//  CardMyCouponView.swift
//  EDTS_DS_Prototype_SwiftUI
//
//  Created by Yovita Handayiani on 15/12/26.
//

import SwiftUI
import EDTS_DS_SwiftUI

// MARK: - Config

private enum CouponProduct: String, CaseIterable, Identifiable {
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

/// The card's init defaults titleFontStyle / descFontStyle to non-nil fonts, and
/// name / size / weight are only used when the style is nil, hence the `.custom` option.
private enum CouponFontStyleOption: String, CaseIterable {
    case libraryDefault = "Default"
    case title = "Title"
    case headline = "Headline"
    case body = "Body"
    case caption = "Caption"
    case custom = "None (name/size/weight)"

    func resolved(default defaultFont: Font) -> Font? {
        switch self {
        case .libraryDefault: return defaultFont
        case .title: return .title
        case .headline: return .headline
        case .body: return .body
        case .caption: return .caption
        case .custom: return nil
        }
    }
}

private func sampleCouponAttributed(_ text: String, boldWord: String) -> AttributedString {
    var result = AttributedString(text)
    if let range = result.range(of: boldWord) {
        result[range].font = .system(size: 14, weight: .bold)
        result[range].underlineStyle = .single
    }
    return result
}

private struct CouponConfig: Equatable {
    var product: CouponProduct

    // Title
    var title: String = "Kupon Saya"
    var useTitleAttributed: Bool = false
    var titleColor: Color? = nil
    var titleFontStyle: CouponFontStyleOption = .libraryDefault
    var titleFontName: String = ""
    var titleFontSize: Double? = nil
    var titleFontWeight: String? = nil

    // Description
    var desc: String = "Kumpulan kupon yang kamu punya"
    var useDescAttributed: Bool = false
    var descColor: Color? = nil
    var descFontStyle: CouponFontStyleOption = .libraryDefault
    var descFontName: String = ""
    var descFontSize: Double? = nil
    var descFontWeight: String? = nil

    // Background
    var isLiquidGlassBg: Bool = true
    var bgColor: Color? = nil
    var bgColorStart: Color? = nil
    var bgColorEnd: Color? = nil
    var bgColorOrientation: Orientation? = nil

    // Leading icon
    var iconLeading: String? = "ticket.fill"
    var iconTintColorLeading: Color? = nil
    var iconBgColorLeading: Color? = nil
    var iconLeadingSize: Double = 24
    var iconLeadingPadding: Double = 4

    // Trailing icon
    var iconTrailing: String? = "chevron.right"
    var iconTintColorTrailing: Color? = nil
    var iconBgColorTrailing: Color? = nil
    var iconTrailingSize: Double = 16
    var iconTrailingPadding: Double = 4

    // Spacing & container
    var iconSpacing: Double = 8
    var textSpacing: Double = 4
    var cornerRadius: Double = 8

    // Border
    var borderWidth: Double = 0
    var borderColor: Color? = nil

    // Shadow
    var shadowOpacity: Double = 0
    var shadowRadius: Double = 0
    var shadowOffsetX: Double = 0
    var shadowOffsetY: Double = 0
    var shadowColor: Color? = nil

    // Padding
    var paddingTop: Double = 12
    var paddingBottom: Double = 12
    var paddingLeading: Double = 12
    var paddingTrailing: Double = 12

    // Badge
    var showBadge: Bool = true
    var badgeText: String = "9"

    init() {
        product = CouponProduct(theme: EDTSColor.theme)
    }
}

private let couponFontWeightOptions: [(title: String, value: String?)] = [
    ("Default", nil),
    ("Regular", "regular"),
    ("Medium", "medium"),
    ("Semibold", "semibold"),
    ("Bold", "bold")
]

private let couponOrientationOptions: [(title: String, value: Orientation?)] = [
    ("Default", nil),
    ("Vertical", .vertical),
    ("Horizontal", .horizontal)
]

private let couponLeadingIconOptions: [(title: String, value: String?)] = [
    ("None", nil),
    ("Ticket", "ticket.fill"),
    ("Shipping", "shippingbox.fill"),
    ("Gift", "gift.fill"),
    ("Percent", "percent")
]

private let couponTrailingIconOptions: [(title: String, value: String?)] = [
    ("None", nil),
    ("Chevron", "chevron.right"),
    ("Plus", "plus"),
    ("Arrow", "arrow.right"),
    ("Xmark", "xmark")
]

// MARK: - Screen

struct CardMyCouponView: View {

    @State private var config = CouponConfig()
    @State private var showConfig = false
    @State private var reloadID = UUID()
    @State private var tapCount = 0

    var body: some View {
        ZStack {
            LinearGradient(colors: [.blue, .purple], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 16) {
                    card
                        .id(reloadID)

                    Text("Taps: \(tapCount)")
                        .font(.footnote.monospacedDigit())
                        .foregroundColor(.white.opacity(0.8))
                }
                .padding(16)
                .padding(.top, 24)
            }
        }
        .navigationTitle("Card My Coupon")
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
            CouponConfigTray(config: $config)
                .configureTraySheetStyle()
        }
        .onChange(of: config) { _ in reloadID = UUID() }
    }

    private var card: some View {
        EDTSCardMyCoupon(
            title: config.title,
            titleAttributed: config.useTitleAttributed
                ? sampleCouponAttributed("Attributed Title", boldWord: "Title") : nil,
            titleColor: config.titleColor,
            titleFontStyle: config.titleFontStyle.resolved(default: EDTSFont.Klik.B2.Semibold.font),
            titleFontName: config.titleFontName,
            titleFontSize: config.titleFontSize.map { CGFloat($0) },
            titleFontWeight: config.titleFontWeight,
            desc: config.desc,
            descAttributed: config.useDescAttributed
                ? sampleCouponAttributed("Attributed description", boldWord: "description") : nil,
            descColor: config.descColor,
            descFontStyle: config.descFontStyle.resolved(default: EDTSFont.Klik.B3.Regular.font),
            descFontName: config.descFontName,
            descFontSize: config.descFontSize.map { CGFloat($0) },
            descFontWeight: config.descFontWeight,
            bgColor: config.bgColor,
            bgColorStart: config.bgColorStart,
            bgColorEnd: config.bgColorEnd,
            bgColorOrientation: config.bgColorOrientation,
            cornerRadius: CGFloat(config.cornerRadius),
            borderWidth: CGFloat(config.borderWidth),
            borderColor: config.borderColor,
            shadowOpacity: config.shadowOpacity,
            shadowRadius: config.shadowRadius,
            shadowOffset: CGSize(width: config.shadowOffsetX, height: config.shadowOffsetY),
            shadowColor: config.shadowColor,
            paddingTop: CGFloat(config.paddingTop),
            paddingBottom: CGFloat(config.paddingBottom),
            paddingLeading: CGFloat(config.paddingLeading),
            paddingTrailing: CGFloat(config.paddingTrailing),
            iconSpacing: CGFloat(config.iconSpacing),
            textSpacing: CGFloat(config.textSpacing),
            iconLeading: config.iconLeading.map { Image(systemName: $0) },
            iconTintColorLeading: config.iconTintColorLeading,
            iconBgColorLeading: config.iconBgColorLeading,
            iconLeadingSize: CGFloat(config.iconLeadingSize),
            iconLeadingPadding: CGFloat(config.iconLeadingPadding),
            iconTrailing: config.iconTrailing.map { Image(systemName: $0) },
            iconTintColorTrailing: config.iconTintColorTrailing,
            iconBgColorTrailing: config.iconBgColorTrailing,
            iconTrailingSize: CGFloat(config.iconTrailingSize),
            iconTrailingPadding: CGFloat(config.iconTrailingPadding),
            isLiquidGlassBg: config.isLiquidGlassBg,
            badge: config.showBadge ? EDTSSignifier(text: config.badgeText) : nil,
            onTap: { tapCount += 1 }
        )
    }
}

// MARK: - Reusable controls

/// Slider for an optional value: off = nil (library default), on = custom value.
private struct CouponOptionalSlider: View {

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
private struct CouponFontControls: View {

    @Binding var style: CouponFontStyleOption
    @Binding var name: String
    @Binding var size: Double?
    @Binding var weight: String?
    let sizeFallback: Double

    var body: some View {
        ConfigureCaption("Font Style (name, size & weight only apply with \"None\")")
        ConfigureChipRow(
            CouponFontStyleOption.allCases,
            title: { $0.rawValue },
            isSelected: { $0 == style }
        ) { style = $0 }

        ConfigureTextField("Font name", text: $name)
        CouponOptionalSlider(title: "Font Size", value: $size, range: 8...32, fallback: sizeFallback)
        ConfigureCaption("Font Weight (ignored with a font name)")
        ConfigureChipRow(
            couponFontWeightOptions,
            title: { $0.title },
            isSelected: { $0.value == weight }
        ) { weight = $0.value }
    }
}

// MARK: - Config Tray

private struct CouponConfigTray: View {

    @Binding var config: CouponConfig

    var body: some View {
        ConfigureTray(title: "Configure Card My Coupon") {
            themeSection
            textSections
            backgroundSection
            iconSections
            layoutSections
            badgeSection

            ConfigureButton("Reset to default") {
                config = CouponConfig()
            }
        }
    }

    // MARK: Theme

    @ViewBuilder
    private var themeSection: some View {
        ConfigureSection("Theme") {
            ConfigureChipRow(
                CouponProduct.allCases,
                title: { $0.rawValue },
                isSelected: { $0 == config.product }
            ) { product in
                EDTSColor.theme = product.theme
                config.product = product
            }
        }
    }

    // MARK: Text

    @ViewBuilder
    private var textSections: some View {
        ConfigureSection("Title") {
            ConfigureCaption("Empty text falls back to \"Title Text\"")
            ConfigureTextField("Title", placeholder: "Title Text", text: $config.title)
                .disabled(config.useTitleAttributed)
                .opacity(config.useTitleAttributed ? 0.4 : 1)
            ConfigureToggle("Use Attributed Title", isOn: $config.useTitleAttributed)
            ConfigureColorRow("Title Color", selection: $config.titleColor)

            CouponFontControls(
                style: $config.titleFontStyle,
                name: $config.titleFontName,
                size: $config.titleFontSize,
                weight: $config.titleFontWeight,
                sizeFallback: 14
            )
        }

        ConfigureSection("Description") {
            ConfigureCaption("Empty text falls back to \"Description Text\"")
            ConfigureTextField("Description", placeholder: "Description Text", text: $config.desc)
                .disabled(config.useDescAttributed)
                .opacity(config.useDescAttributed ? 0.4 : 1)
            ConfigureToggle("Use Attributed Description", isOn: $config.useDescAttributed)
            ConfigureColorRow("Description Color", selection: $config.descColor)

            CouponFontControls(
                style: $config.descFontStyle,
                name: $config.descFontName,
                size: $config.descFontSize,
                weight: $config.descFontWeight,
                sizeFallback: 12
            )
        }
    }

    // MARK: Background

    @ViewBuilder
    private var backgroundSection: some View {
        ConfigureSection("Background") {
            ConfigureToggle("Liquid Glass Background", isOn: $config.isLiquidGlassBg)
            ConfigureCaption("Glass ignores the colors, gradient and border below")

            Group {
                ConfigureColorRow("Background Color", selection: $config.bgColor)
                ConfigureCaption("Gradient replaces the solid background")
                ConfigureColorRow("Gradient Start", selection: $config.bgColorStart)
                ConfigureColorRow("Gradient End", selection: $config.bgColorEnd)
                ConfigureCaption("Gradient Orientation (default is horizontal)")
                ConfigureChipRow(
                    couponOrientationOptions,
                    title: { $0.title },
                    isSelected: { $0.value == config.bgColorOrientation }
                ) { config.bgColorOrientation = $0.value }
            }
            .disabled(config.isLiquidGlassBg)
            .opacity(config.isLiquidGlassBg ? 0.4 : 1)
        }
    }

    // MARK: Icons

    @ViewBuilder
    private var iconSections: some View {
        ConfigureSection("Leading Icon") {
            ConfigureChipRow(
                couponLeadingIconOptions,
                title: { $0.title },
                isSelected: { $0.value == config.iconLeading }
            ) { config.iconLeading = $0.value }

            ConfigureSlider("Icon Size", value: $config.iconLeadingSize, range: 8...48)
            ConfigureSlider("Icon Padding", value: $config.iconLeadingPadding, range: 0...16)
            ConfigureColorRow("Tint Color", selection: $config.iconTintColorLeading)
            ConfigureColorRow("Badge Background", selection: $config.iconBgColorLeading)
        }

        ConfigureSection("Trailing Icon") {
            ConfigureChipRow(
                couponTrailingIconOptions,
                title: { $0.title },
                isSelected: { $0.value == config.iconTrailing }
            ) { config.iconTrailing = $0.value }

            ConfigureSlider("Icon Size", value: $config.iconTrailingSize, range: 8...48)
            ConfigureSlider("Icon Padding", value: $config.iconTrailingPadding, range: 0...16)
            ConfigureColorRow("Tint Color", selection: $config.iconTintColorTrailing)
            ConfigureColorRow("Badge Background", selection: $config.iconBgColorTrailing)
        }
    }

    // MARK: Layout

    @ViewBuilder
    private var layoutSections: some View {
        ConfigureSection("Spacing & Container") {
            ConfigureSlider("Icon Spacing", value: $config.iconSpacing, range: 0...32)
            ConfigureSlider("Text Spacing", value: $config.textSpacing, range: 0...32)
            ConfigureSlider("Corner Radius", value: $config.cornerRadius, range: 0...32)
        }

        ConfigureSection("Border") {
            ConfigureCaption("Border is only drawn without the liquid glass background")
            ConfigureSlider("Border Width", value: $config.borderWidth, range: 0...8)
            ConfigureColorRow("Border Color", selection: $config.borderColor)
        }

        ConfigureSection("Padding") {
            ConfigureSlider("Top", value: $config.paddingTop, range: 0...48)
            ConfigureSlider("Bottom", value: $config.paddingBottom, range: 0...48)
            ConfigureSlider("Leading", value: $config.paddingLeading, range: 0...48)
            ConfigureSlider("Trailing", value: $config.paddingTrailing, range: 0...48)
        }

        ConfigureSection("Shadow") {
            ConfigureCaption("Shadow is only visible once a shadow color is selected")
            ConfigureSlider("Opacity", value: $config.shadowOpacity, range: 0...1, step: 0.05, decimals: 2)
            ConfigureSlider("Radius", value: $config.shadowRadius, range: 0...30)
            ConfigureSlider("Offset X", value: $config.shadowOffsetX, range: -20...20)
            ConfigureSlider("Offset Y", value: $config.shadowOffsetY, range: -20...20)
            ConfigureColorRow("Shadow Color", selection: $config.shadowColor)
        }
    }

    // MARK: Badge

    @ViewBuilder
    private var badgeSection: some View {
        ConfigureSection("Badge") {
            ConfigureToggle("Show Badge", isOn: $config.showBadge)
            ConfigureTextField("Badge text", placeholder: "9", text: $config.badgeText)
                .disabled(!config.showBadge)
                .opacity(config.showBadge ? 1 : 0.4)
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationView {
        CardMyCouponView()
    }
    .navigationViewStyle(.stack)
}
