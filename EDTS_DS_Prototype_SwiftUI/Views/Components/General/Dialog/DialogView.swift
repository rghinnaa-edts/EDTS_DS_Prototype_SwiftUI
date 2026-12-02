//
//  DialogView.swift
//  EDTS_DS_Prototype_SwiftUI
//
//  Created by Rizka Ghinna Auliya on 25/11/26.
//

import SwiftUI
import EDTS_DS_SwiftUI

// MARK: - Config

private enum DialogProduct: String, CaseIterable, Identifiable {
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

private let previewTitle = "Dialog title"
private let previewDesc = "A dialog is a type of modal window that appears in front of app content to provide critical information, or prompt for a decision to be made."
private let previewSupport = "Supporting text sits below the description."

private struct DialogConfig: Equatable {
    var product: DialogProduct

    var isDialogImage: Bool

    var showTitle: Bool = true
    var title: String = ""
    var titleColor: Color? = nil
    var titleFontName: String
    var titleFontSize: Double
    var titleFontWeight: String?
    var titleAlignment: TextAlignment? = nil

    var showDesc: Bool = true
    var desc: String = ""
    var descColor: Color? = nil
    var descFontName: String
    var descFontSize: Double
    var descFontWeight: String?
    var descAlignment: TextAlignment? = nil

    var showSupport: Bool = false
    var support: String = ""
    var supportColor: Color? = nil
    var supportFontName: String
    var supportFontSize: Double
    var supportFontWeight: String?
    var supportAlignment: TextAlignment? = nil

    var useCustomImage: Bool = false
    var imageSize: Double = 0
    var imageTintColor: Color? = nil

    var isHasBtnClose: Bool? = nil
    var btnCloseSize: Double
    var btnCloseTintColor: Color? = nil

    var isHorizontal: Bool
    var isHasBtnPrimary: Bool
    var isHasBtnSecondary: Bool
    var btnPrimaryText: String = ""
    var btnSecondaryText: String = ""
    var isPrimaryDanger: Bool = false

    var bgColor: Color? = nil
    var cornerRadius: Double
    var shadowOpacity: Double
    var shadowRadius: Double
    var shadowOffsetX: Double
    var shadowOffsetY: Double
    var shadowColor: Color? = nil

    var isDismissOnTapOutside: Bool

    init() {
        let library = EDTSDialog()

        product = DialogProduct(theme: EDTSColor.theme)
        isDialogImage = library.isDialogImage
        titleFontName = library.titleFontName
        titleFontSize = library.titleFontSize
        titleFontWeight = library.titleFontWeight
        descFontName = library.descFontName
        descFontSize = library.descFontSize
        descFontWeight = library.descFontWeight
        supportFontName = library.supportFontName
        supportFontSize = library.supportFontSize
        supportFontWeight = library.supportFontWeight
        btnCloseSize = library.btnCloseSize
        isHorizontal = library.btnOrientation == .horizontal
        isHasBtnPrimary = library.isHasBtnPrimary
        isHasBtnSecondary = library.isHasBtnSecondary
        cornerRadius = library.cornerRadius
        shadowOpacity = library.shadowOpacity
        shadowRadius = library.shadowRadius
        shadowOffsetX = Double(library.shadowOffset.width)
        shadowOffsetY = Double(library.shadowOffset.height)
        isDismissOnTapOutside = library.isDismissOnTapOutside
    }
}

private let fontWeightOptions: [(title: String, value: String?)] = [
    ("Default", nil),
    ("Regular", "regular"),
    ("Medium", "medium"),
    ("Semibold", "semibold"),
    ("Bold", "bold")
]

private let alignmentOptions: [(title: String, value: TextAlignment?)] = [
    ("Auto", nil),
    ("Leading", .leading),
    ("Center", .center),
    ("Trailing", .trailing)
]

private let closeOptions: [(title: String, value: Bool?)] = [
    ("Auto", nil),
    ("Show", true),
    ("Hide", false)
]

private let layoutOptions: [(title: String, value: Bool)] = [
    ("Default", false),
    ("Image", true)
]

private let orientationOptions: [(title: String, value: Bool)] = [
    ("Vertical", false),
    ("Horizontal", true)
]

// MARK: - Screen

struct DialogView: View {

    @State private var config = DialogConfig()
    @State private var showConfig = false
    @State private var showDialog = false

    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            EDTSButton(btnType: .primary, btnSize: .small, text: "Show Dialog") {
                showDialog = true
            }
            Text("Tap the gear icon to configure the dialog.")
                .font(.footnote)
                .foregroundColor(.secondary)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationTitle("Dialog")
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
            DialogConfigTray(config: $config)
                .configureTraySheetStyle()
        }
        .edtsDialog(isPresented: $showDialog) {
            dialog
        }
    }

    private var dialog: EDTSDialog {
        EDTSDialog(
            title: config.showTitle ? (config.title.isEmpty ? previewTitle : config.title) : nil,
            titleColor: config.titleColor,
            titleFontName: config.titleFontName,
            titleFontSize: config.titleFontSize,
            titleFontWeight: config.titleFontWeight,
            titleAlignment: config.titleAlignment,
            desc: config.showDesc ? (config.desc.isEmpty ? previewDesc : config.desc) : nil,
            descColor: config.descColor,
            descFontName: config.descFontName,
            descFontSize: config.descFontSize,
            descFontWeight: config.descFontWeight,
            descAlignment: config.descAlignment,
            support: config.showSupport ? (config.support.isEmpty ? previewSupport : config.support) : nil,
            supportColor: config.supportColor,
            supportFontName: config.supportFontName,
            supportFontSize: config.supportFontSize,
            supportFontWeight: config.supportFontWeight,
            supportAlignment: config.supportAlignment,
            image: config.useCustomImage ? Image(systemName: "bell.badge.fill") : nil,
            imageSize: config.imageSize > 0 ? config.imageSize : nil,
            imageTintColor: config.imageTintColor,
            btnCloseSize: config.btnCloseSize,
            btnCloseTintColor: config.btnCloseTintColor,
            btnOrientation: config.isHorizontal ? .horizontal : .vertical,
            btnPrimary: EDTSButton(
                btnType: .primary,
                btnState: config.isPrimaryDanger ? .danger : .default,
                text: config.btnPrimaryText.isEmpty ? "Button" : config.btnPrimaryText,
                maxWidth: .infinity,
                action: {
                    print("Dialog primary tapped")
                    showDialog = false
                }
            ),
            btnSecondary: EDTSButton(
                btnType: .secondary,
                btnState: .default,
                text: config.btnSecondaryText.isEmpty ? "Button" : config.btnSecondaryText,
                maxWidth: .infinity,
                action: {
                    print("Dialog secondary tapped")
                    showDialog = false
                }
            ),
            bgColor: config.bgColor,
            cornerRadius: config.cornerRadius,
            shadowColor: config.shadowColor,
            shadowOpacity: config.shadowOpacity,
            shadowRadius: config.shadowRadius,
            shadowOffset: CGSize(width: config.shadowOffsetX, height: config.shadowOffsetY),
            isHasBtnClose: config.isHasBtnClose,
            isHasBtnPrimary: config.isHasBtnPrimary,
            isHasBtnSecondary: config.isHasBtnSecondary,
            isDialogImage: config.isDialogImage,
            isDismissOnTapOutside: config.isDismissOnTapOutside,
            onClose: { print("Dialog closed") }
        )
    }
}

// MARK: - Config Tray

private struct DialogConfigTray: View {

    @Binding var config: DialogConfig

    var body: some View {
        ConfigureTray(title: "Configure Dialog") {
            ConfigureSection("Theme") {
                ConfigureChipRow(
                    DialogProduct.allCases,
                    title: { $0.rawValue },
                    isSelected: { $0 == config.product }
                ) { product in
                    EDTSColor.theme = product.theme
                    config.product = product
                }
            }

            ConfigureSection("Layout") {
                ConfigureChipRow(
                    layoutOptions,
                    title: { $0.title },
                    isSelected: { $0.value == config.isDialogImage }
                ) { option in
                    config.isDialogImage = option.value
                }
                ConfigureToggle("Dismiss on Tap Outside", isOn: $config.isDismissOnTapOutside)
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
                ConfigureCaption("Alignment")
                ConfigureChipRow(
                    alignmentOptions,
                    title: { $0.title },
                    isSelected: { $0.value == config.titleAlignment }
                ) { option in
                    config.titleAlignment = option.value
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
                ConfigureCaption("Alignment")
                ConfigureChipRow(
                    alignmentOptions,
                    title: { $0.title },
                    isSelected: { $0.value == config.descAlignment }
                ) { option in
                    config.descAlignment = option.value
                }
            }

            ConfigureSection("Support Text") {
                ConfigureToggle("Show Support Text", isOn: $config.showSupport)
                ConfigureTextField("Support", placeholder: previewSupport, text: $config.support)
                ConfigureColorRow("Support Color", selection: $config.supportColor)
                ConfigureTextField("Font name", text: $config.supportFontName)
                ConfigureSlider("Font Size (0 = default)", value: $config.supportFontSize, range: 0...32)
                ConfigureCaption("Font Weight")
                ConfigureChipRow(
                    fontWeightOptions,
                    title: { $0.title },
                    isSelected: { $0.value == config.supportFontWeight }
                ) { option in
                    config.supportFontWeight = option.value
                }
                ConfigureCaption("Alignment")
                ConfigureChipRow(
                    alignmentOptions,
                    title: { $0.title },
                    isSelected: { $0.value == config.supportAlignment }
                ) { option in
                    config.supportAlignment = option.value
                }
            }

            ConfigureSection("Image") {
                ConfigureToggle("Custom Image (SF Symbol)", isOn: $config.useCustomImage)
                ConfigureSlider("Image Size (0 = default)", value: $config.imageSize, range: 0...320)
                ConfigureColorRow("Image Tint Color", selection: $config.imageTintColor)
            }

            ConfigureSection("Close Button") {
                ConfigureCaption("Visibility")
                ConfigureChipRow(
                    closeOptions,
                    title: { $0.title },
                    isSelected: { $0.value == config.isHasBtnClose }
                ) { option in
                    config.isHasBtnClose = option.value
                }
                ConfigureColorRow("Close Tint Color", selection: $config.btnCloseTintColor)
                ConfigureSlider("Close Size", value: $config.btnCloseSize, range: 8...48)
            }

            ConfigureSection("Buttons") {
                ConfigureCaption("Orientation")
                ConfigureChipRow(
                    orientationOptions,
                    title: { $0.title },
                    isSelected: { $0.value == config.isHorizontal }
                ) { option in
                    config.isHorizontal = option.value
                }
                ConfigureToggle("Show Primary Button", isOn: $config.isHasBtnPrimary)
                ConfigureTextField("Primary text", placeholder: "Button", text: $config.btnPrimaryText)
                    .disabled(!config.isHasBtnPrimary)
                ConfigureToggle("Primary is Danger", isOn: $config.isPrimaryDanger)
                    .disabled(!config.isHasBtnPrimary)
                ConfigureToggle("Show Secondary Button", isOn: $config.isHasBtnSecondary)
                ConfigureTextField("Secondary text", placeholder: "Button", text: $config.btnSecondaryText)
                    .disabled(!config.isHasBtnSecondary)
            }

            ConfigureSection("Container") {
                ConfigureColorRow("Background Color", selection: $config.bgColor)
                ConfigureSlider("Corner Radius", value: $config.cornerRadius, range: 0...32)
            }

            ConfigureSection("Shadow") {
                ConfigureSlider("Opacity", value: $config.shadowOpacity, range: 0...1, step: 0.05, decimals: 2)
                ConfigureSlider("Radius", value: $config.shadowRadius, range: 0...30)
                ConfigureSlider("Offset X", value: $config.shadowOffsetX, range: -20...20)
                ConfigureSlider("Offset Y", value: $config.shadowOffsetY, range: -20...20)
                ConfigureColorRow("Shadow Color", selection: $config.shadowColor)
            }

            ConfigureButton("Reset to default") {
                config = DialogConfig()
            }
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationView {
        DialogView()
    }
    .navigationViewStyle(.stack)
}
