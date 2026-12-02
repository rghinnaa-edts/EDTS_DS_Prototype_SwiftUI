//
//  CoachmarkView.swift
//  EDTS_DS_Prototype_SwiftUI
//
//  Created by Rizka Ghinna Auliya on 25/11/26.
//

import SwiftUI
import EDTS_DS_SwiftUI

// MARK: - Config

private enum CoachmarkProduct: String, CaseIterable, Identifiable {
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

private enum CoachmarkSampleTarget: String, CaseIterable, Identifiable {
    case avatar = "Avatar"
    case search = "Search"
    case list = "List Item"
    case range = "Range"
    case button = "Button"

    var id: String { rawValue }

    var targetID: String {
        switch self {
        case .avatar: return "avatar"
        case .search: return "search"
        case .list: return "listItem"
        case .range: return "rangeStart"
        case .button: return "startButton"
        }
    }

    var endTargetID: String? {
        self == .range ? "rangeEnd" : nil
    }

    var isList: Bool { self == .list }

    var defaultTitle: String {
        switch self {
        case .avatar: return "Your profile"
        case .search: return "Search anything"
        case .list: return "Your items"
        case .range: return "Highlight a range"
        case .button: return "Start here"
        }
    }

    var defaultDescription: String {
        switch self {
        case .avatar: return "Tap your avatar any time to edit your profile."
        case .search: return "Find products, promos and more from here."
        case .list: return "Items you add will show up in this list."
        case .range: return "The spotlight can cover several elements at once."
        case .button: return "Use this button to replay the tour whenever you need."
        }
    }
}

private let previewTitleHint = "Leave empty to use each step's default"
private let previewDescriptionHint = "Leave empty to use each step's default"

private struct CoachmarkConfig: Equatable {
    var product: CoachmarkProduct
    var type: EDTSCoachmarkType = .multiple

    var stepCount: Double = 3
    var singleTarget: CoachmarkSampleTarget = .search

    var title: String = ""
    var titleFontName: String = ""
    var titleFontSize: Double = 0
    var titleFontWeight: String? = nil

    var description: String = ""
    var descFontName: String = ""
    var descFontSize: Double = 0
    var descFontWeight: String? = nil

    var stepConjunction: String = ""

    var isIconHide: Bool? = nil
    var isDividerHide: Bool? = nil
    var useCustomIcon: Bool = false
    var iconTint: Color? = nil
    var iconBgColor: Color? = nil
    var bgColor: Color? = nil

    var btnPrimaryText: String = ""
    var btnSecondaryText: String = ""
    var hidePrimaryButton: Bool = false
    var hideSecondaryButton: Bool = false

    var contentMargin: Double = 24
    var offsetMargin: Double = 0
    var hideSpotlight: Bool = false
    var spotlightRadius: Double = 0
    var spotlightListPadding: Double = 8

    init() {
        product = CoachmarkProduct(theme: EDTSColor.theme)
    }

    var targets: [CoachmarkSampleTarget] {
        switch type {
        case .single:
            return [singleTarget]
        case .multiple:
            return Array(CoachmarkSampleTarget.allCases.prefix(Int(stepCount)))
        }
    }
}

private let triStateOptions: [(title: String, value: Bool?)] = [
    ("Auto", nil),
    ("Show", false),
    ("Hide", true)
]

private let typeOptions: [(title: String, value: EDTSCoachmarkType)] = [
    ("Multiple", .multiple),
    ("Single", .single)
]

private let fontWeightOptions: [(title: String, value: String?)] = [
    ("Default", nil),
    ("Regular", "regular"),
    ("Medium", "medium"),
    ("Semibold", "semibold"),
    ("Bold", "bold")
]

// MARK: - Screen

struct CoachmarkView: View {

    @State private var config = CoachmarkConfig()
    @State private var showConfig = false
    @State private var showCoachmark = false
    @State private var currentStep = 1

    var body: some View {
        ScrollView {
            sampleContent
                .padding(.vertical, 16)
        }
        .navigationTitle("Coachmark")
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
            CoachmarkConfigTray(config: $config)
                .configureTraySheetStyle()
        }
        .edtsCoachmark(
            isPresented: $showCoachmark,
            currentStep: $currentStep,
            steps: steps,
            type: config.type,
            stepConjunction: config.stepConjunction.isEmpty ? nil : config.stepConjunction,
            iconTint: config.iconTint,
            iconBgColor: config.iconBgColor,
            isIconHide: config.isIconHide,
            isDividerHide: config.isDividerHide,
            bgColor: config.bgColor,
            onDismiss: {
                currentStep = 1
                print("Coachmark dismissed")
            }
        )
    }

    // MARK: Steps

    private var steps: [EDTSCoachmarkStepConfig] {
        config.targets.map { target in
            EDTSCoachmarkStepConfig(
                icon: config.useCustomIcon ? Image(systemName: "lightbulb.fill") : nil,
                title: config.title.isEmpty ? target.defaultTitle : config.title,
                titleFontName: config.titleFontName.isEmpty ? nil : config.titleFontName,
                titleFontSize: config.titleFontSize > 0 ? config.titleFontSize : nil,
                titleFontWeight: config.titleFontWeight,
                description: config.description.isEmpty ? target.defaultDescription : config.description,
                descFontName: config.descFontName.isEmpty ? nil : config.descFontName,
                descFontSize: config.descFontSize > 0 ? config.descFontSize : nil,
                descFontWeight: config.descFontWeight,
                targetID: target.targetID,
                endTargetID: target.endTargetID,
                btnSecondaryText: config.btnSecondaryText.isEmpty ? nil : config.btnSecondaryText,
                btnPrimaryText: config.btnPrimaryText.isEmpty ? nil : config.btnPrimaryText,
                isBtnPrimaryHide: config.hidePrimaryButton ? true : nil,
                isBtnSecondaryHide: config.hideSecondaryButton ? true : nil,
                contentMargin: CGFloat(config.contentMargin),
                offsetMargin: config.offsetMargin > 0 ? CGFloat(config.offsetMargin) : nil,
                spotlightRadius: config.spotlightRadius > 0 ? CGFloat(config.spotlightRadius) : nil,
                spotlightPadding: target.isList ? CGFloat(config.spotlightListPadding) : nil,
                isTargetAList: target.isList,
                isHideSpotlight: config.hideSpotlight
            )
        }
    }

    // MARK: Sample content

    private var sampleContent: some View {
        VStack(alignment: .leading, spacing: 24) {
            HStack(spacing: 12) {
                Circle()
                    .fill(EDTSColor.blue20)
                    .frame(width: 48, height: 48)
                    .overlay(Image(systemName: "person.fill").foregroundColor(EDTSColor.blue50))
                    .coachmarkTarget(CoachmarkSampleTarget.avatar.targetID)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Hello, Rizka")
                        .font(.headline)
                    Text("Welcome back")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                Spacer()
            }
            .padding(.horizontal, 16)

            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                Text("Search")
                Spacer()
            }
            .foregroundColor(.secondary)
            .padding(12)
            .background(RoundedRectangle(cornerRadius: 8).fill(EDTSColor.grey20))
            .padding(.horizontal, 16)
            .coachmarkTarget(CoachmarkSampleTarget.search.targetID)

            VStack(spacing: 0) {
                ForEach(0..<3) { index in
                    HStack(spacing: 12) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(EDTSColor.grey30)
                            .frame(width: 40, height: 40)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("List item \(index + 1)")
                                .font(.subheadline)
                            Text("Supporting text")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .modifier(ConditionalCoachmarkTarget(
                        id: CoachmarkSampleTarget.list.targetID,
                        isEnabled: index == 0
                    ))
                }
            }

            HStack(spacing: 16) {
                sampleCard("Start")
                    .coachmarkTarget("rangeStart")
                sampleCard("End")
                    .coachmarkTarget("rangeEnd")
            }
            .padding(.horizontal, 32)

            HStack {
                Spacer()
                EDTSButton(btnType: .primary, btnSize: .small, text: "Start Coachmark") {
                    currentStep = 1
                    showCoachmark = true
                }
                .coachmarkTarget(CoachmarkSampleTarget.button.targetID)
                Spacer()
            }
        }
    }

    private func sampleCard(_ title: String) -> some View {
        Text(title)
            .font(.subheadline)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
            .background(RoundedRectangle(cornerRadius: 8).fill(EDTSColor.blue20))
    }
}

private struct ConditionalCoachmarkTarget: ViewModifier {
    let id: String
    let isEnabled: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        if isEnabled {
            content.coachmarkTarget(id)
        } else {
            content
        }
    }
}

// MARK: - Config Tray

private struct CoachmarkConfigTray: View {

    @Binding var config: CoachmarkConfig

    var body: some View {
        ConfigureTray(title: "Configure Coachmark") {
            ConfigureSection("Theme") {
                ConfigureChipRow(
                    CoachmarkProduct.allCases,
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
                ) { option in
                    config.type = option.value
                }
            }

            ConfigureSection("Steps") {
                if config.type == .multiple {
                    ConfigureSlider("Number of Steps", value: $config.stepCount, range: 1...5)
                } else {
                    ConfigureCaption("Target")
                    ConfigureChipRow(
                        CoachmarkSampleTarget.allCases,
                        title: { $0.rawValue },
                        isSelected: { $0 == config.singleTarget }
                    ) { target in
                        config.singleTarget = target
                    }
                }
                ConfigureTextField("Step Conjunction", placeholder: "Auto (dari / \"/\")", text: $config.stepConjunction)
                    .disabled(config.type == .single)
            }

            ConfigureSection("Title") {
                ConfigureTextField("Title", placeholder: previewTitleHint, text: $config.title)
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
                ConfigureTextField("Description", placeholder: previewDescriptionHint, text: $config.description)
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

            ConfigureSection("Icon") {
                ConfigureCaption("Icon Visibility (Multiple type)")
                ConfigureChipRow(
                    triStateOptions,
                    title: { $0.title },
                    isSelected: { $0.value == config.isIconHide }
                ) { option in
                    config.isIconHide = option.value
                }
                ConfigureToggle("Custom Icon (SF Symbol)", isOn: $config.useCustomIcon)
                ConfigureColorRow("Icon Tint Color", selection: $config.iconTint)
                ConfigureColorRow("Icon Background Color", selection: $config.iconBgColor)
            }

            ConfigureSection("Card") {
                ConfigureColorRow("Background Color", selection: $config.bgColor)
                ConfigureCaption("Divider Visibility (Multiple type)")
                ConfigureChipRow(
                    triStateOptions,
                    title: { $0.title },
                    isSelected: { $0.value == config.isDividerHide }
                ) { option in
                    config.isDividerHide = option.value
                }
                ConfigureSlider("Content Margin", value: $config.contentMargin, range: 0...48)
                ConfigureSlider("Offset Margin (0 = auto)", value: $config.offsetMargin, range: 0...48)
            }

            ConfigureSection("Buttons") {
                ConfigureTextField("Primary text", placeholder: "Berikutnya / Mengerti", text: $config.btnPrimaryText)
                    .disabled(config.hidePrimaryButton)
                ConfigureTextField("Secondary text", placeholder: "Tutup", text: $config.btnSecondaryText)
                    .disabled(config.hideSecondaryButton || config.type == .single)
                ConfigureToggle("Hide Primary Button", isOn: $config.hidePrimaryButton)
                ConfigureToggle("Hide Secondary Button", isOn: $config.hideSecondaryButton)
                    .disabled(config.type == .single)
            }

            ConfigureSection("Spotlight") {
                ConfigureToggle("Hide Spotlight", isOn: $config.hideSpotlight)
                ConfigureSlider("Corner Radius (0 = default)", value: $config.spotlightRadius, range: 0...32)
                ConfigureSlider("List Padding", value: $config.spotlightListPadding, range: 0...32)
            }

            ConfigureButton("Reset to default") {
                config = CoachmarkConfig()
            }
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationView {
        CoachmarkView()
    }
    .navigationViewStyle(.stack)
}
