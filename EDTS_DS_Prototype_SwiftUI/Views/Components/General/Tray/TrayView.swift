//
//  TrayView.swift
//  EDTS_DS_Prototype_SwiftUI
//
//  Created by Yovita Handayiani on 15/12/26.
//


import SwiftUI
import Combine
import EDTS_DS_SwiftUI

// MARK: - Config

private enum TrayProduct: String, CaseIterable, Identifiable {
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

private enum TrayHeightOption: String, CaseIterable {
    case wrapContent = "Wrap Content"
    case custom = "Custom"
    case fullScreen = "Full Screen"
}

private struct TrayConfig: Equatable {
    var product: TrayProduct

    // Height
    var heightOption: TrayHeightOption = .wrapContent
    var customHeight: Double = 650

    // Appearance (nil = library default)
    var bgColor: Color? = nil
    var cornerRadius: Double = 16
    var isHasDragHandle: Bool = true
    var dragHandleColor: Color? = nil

    // Overlay
    var isHasOverlay: Bool = true
    var overlayColor: Color? = nil
    var overlayOpacity: Double = 0.75

    // Shadow (only drawn when no visible overlay)
    var shadowColor: Color? = nil
    var shadowOpacity: Double = 0.2
    var shadowRadius: Double = 12
    var shadowOffsetX: Double = 0
    var shadowOffsetY: Double = -2

    // Dismiss
    var blockDismiss: Bool = false

    // Demo content
    var rows: Double = 3
    var lightContent: Bool = false

    init() {
        product = TrayProduct(theme: EDTSColor.theme)
    }

    var heightMode: TrayHeightMode {
        switch heightOption {
        case .wrapContent: return .wrapContent
        case .custom: return .custom(CGFloat(customHeight))
        case .fullScreen: return .fullScreen
        }
    }
}

// MARK: - Model

private final class TrayModel: ObservableObject {
    @Published var blockedAttempts = 0
}

// MARK: - Screen

struct TrayView: View {

    @State private var config = TrayConfig()
    @State private var showConfig = false
    @State private var isTrayPresented = false
    @StateObject private var model = TrayModel()

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Use the gear icon to configure the tray, then present it.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    ConfigureButton("Show Tray") {
                        presentTray()
                    }

                    Text("Blocked dismiss attempts: \(model.blockedAttempts)")
                        .font(.footnote.monospacedDigit())
                        .foregroundColor(model.blockedAttempts > 0 ? .orange : .secondary)
                }
                .padding(16)
                .padding(.top, 24)
            }
        }
        .navigationTitle("Tray")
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
            TrayConfigTray(config: $config, model: model) {
                showConfig = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    presentTray()
                }
            }
            .configureTraySheetStyle()
        }
        .edtsTray(
            isPresented: $isTrayPresented,
            heightMode: config.heightMode,
            configuration: makeConfiguration(),
            onDismiss: { print("Tray dismissed") }
        ) {
            TrayPreviewContent(
                rows: Int(config.rows),
                isLight: config.lightContent,
                model: model,
                close: { isTrayPresented = false }
            )
        }
    }

    private func presentTray() {
        model.blockedAttempts = 0
        isTrayPresented = true
    }

    private func makeConfiguration() -> EDTSTrayConfiguration {
        var configuration = EDTSTrayConfiguration()

        if let bgColor = config.bgColor { configuration.bgColor = bgColor }
        configuration.cornerRadius = CGFloat(config.cornerRadius)

        configuration.isHasDragHandle = config.isHasDragHandle
        if let dragHandleColor = config.dragHandleColor {
            configuration.dragHandleColor = dragHandleColor
        }

        configuration.isHasOverlay = config.isHasOverlay
        configuration.overlayColor = (config.overlayColor ?? EDTSColor.black).opacity(config.overlayOpacity)

        if let shadowColor = config.shadowColor { configuration.shadowColor = shadowColor }
        configuration.shadowOpacity = Float(config.shadowOpacity)
        configuration.shadowRadius = CGFloat(config.shadowRadius)
        configuration.shadowOffset = CGSize(width: config.shadowOffsetX, height: config.shadowOffsetY)

        let isBlocked = config.blockDismiss
        configuration.canDismiss = { !isBlocked }
        configuration.onDismissAttempt = { [model] in model.blockedAttempts += 1 }

        return configuration
    }
}

// MARK: - Tray content

private struct TrayPreviewContent: View {

    let rows: Int
    let isLight: Bool
    @ObservedObject var model: TrayModel
    let close: () -> Void

    private var primary: Color { isLight ? .white : .primary }
    private var secondary: Color { isLight ? Color.white.opacity(0.7) : .secondary }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Tray title")
                .font(.title3.weight(.bold))
                .foregroundColor(primary)

            Text("Swipe down from the top area or tap the overlay to dismiss, unless dismiss is blocked.")
                .font(.subheadline)
                .foregroundColor(secondary)

            ForEach(0..<max(rows, 0), id: \.self) { index in
                HStack(spacing: 12) {
                    Circle()
                        .fill(Color.accentColor.opacity(0.9))
                        .frame(width: 32, height: 32)
                        .overlay(Text("\(index + 1)").font(.caption.bold()).foregroundColor(.white))
                    Text("Row \(index + 1)")
                        .foregroundColor(primary)
                    Spacer()
                }
            }

            Text("Blocked dismiss attempts: \(model.blockedAttempts)")
                .font(.footnote.monospacedDigit())
                .foregroundColor(model.blockedAttempts > 0 ? .orange : secondary)

            Button(action: close) {
                Text("Close")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 16)
    }
}

// MARK: - Config Tray

private struct TrayConfigTray: View {

    @Binding var config: TrayConfig
    @ObservedObject var model: TrayModel
    let onShow: () -> Void

    var body: some View {
        ConfigureTray(title: "Configure Tray") {
            showSection
            heightSection
            appearanceSection
            overlayAndShadowSection
            dismissAndContentSection

            ConfigureButton("Reset to default") {
                config = TrayConfig()
                model.blockedAttempts = 0
            }
        }
    }

    // MARK: Show

    @ViewBuilder
    private var showSection: some View {
        ConfigureSection("Show Tray") {
            ConfigureCaption("Closes this sheet first, then presents the tray")
            ConfigureButton("Show Tray", action: onShow)
        }

        ConfigureSection("Theme") {
            ConfigureChipRow(
                TrayProduct.allCases,
                title: { $0.rawValue },
                isSelected: { $0 == config.product }
            ) { product in
                EDTSColor.theme = product.theme
                config.product = product
            }
        }
    }

    // MARK: Height

    @ViewBuilder
    private var heightSection: some View {
        ConfigureSection("Height Mode") {
            ConfigureChipRow(
                TrayHeightOption.allCases,
                title: { $0.rawValue },
                isSelected: { $0 == config.heightOption }
            ) { config.heightOption = $0 }

            if config.heightOption == .custom {
                ConfigureSlider("Height", value: $config.customHeight, range: 200...900)
                ConfigureCaption("Capped to the screen height below the status bar")
            }
        }
    }

    // MARK: Appearance

    @ViewBuilder
    private var appearanceSection: some View {
        ConfigureSection("Appearance") {
            ConfigureColorRow("Background Color", selection: $config.bgColor)
            ConfigureSlider("Corner Radius", value: $config.cornerRadius, range: 0...48)
        }

        ConfigureSection("Drag Handle") {
            ConfigureToggle("Show Drag Handle", isOn: $config.isHasDragHandle)
            ConfigureColorRow("Drag Handle Color", selection: $config.dragHandleColor)
                .disabled(!config.isHasDragHandle)
                .opacity(config.isHasDragHandle ? 1 : 0.4)
        }
    }

    // MARK: Overlay & shadow

    @ViewBuilder
    private var overlayAndShadowSection: some View {
        ConfigureSection("Overlay") {
            ConfigureToggle("Show Overlay", isOn: $config.isHasOverlay)
            Group {
                ConfigureColorRow("Overlay Color", selection: $config.overlayColor)
                ConfigureSlider("Overlay Opacity", value: $config.overlayOpacity, range: 0...1, step: 0.05, decimals: 2)
            }
            .disabled(!config.isHasOverlay)
            .opacity(config.isHasOverlay ? 1 : 0.4)
        }

        ConfigureSection("Shadow") {
            ConfigureCaption("Only drawn when the overlay is off or fully transparent")
            ConfigureColorRow("Shadow Color", selection: $config.shadowColor)
            ConfigureSlider("Opacity", value: $config.shadowOpacity, range: 0...1, step: 0.05, decimals: 2)
            ConfigureSlider("Radius", value: $config.shadowRadius, range: 0...40)
            ConfigureSlider("Offset X", value: $config.shadowOffsetX, range: -20...20)
            ConfigureSlider("Offset Y", value: $config.shadowOffsetY, range: -20...20)
        }
    }

    // MARK: Dismiss & content

    @ViewBuilder
    private var dismissAndContentSection: some View {
        ConfigureSection("Dismiss") {
            ConfigureToggle("Block Swipe & Overlay Tap Dismiss", isOn: $config.blockDismiss)
            ConfigureCaption("Each blocked attempt calls onDismissAttempt. The Close button always works.")
        }

        ConfigureSection("Demo Content") {
            ConfigureSlider("Rows", value: $config.rows, range: 0...20)
            ConfigureToggle("Light Text (for dark backgrounds)", isOn: $config.lightContent)
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationView {
        TrayView()
    }
    .navigationViewStyle(.stack)
}
