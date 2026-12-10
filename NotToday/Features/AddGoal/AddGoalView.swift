import PhotosUI
import SwiftData
import SwiftUI

struct AddGoalView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(AppState.self) private var appState

    let nextSortOrder: Int

    @State private var name: String = ""
    @State private var selectedEmoji: String = "⛺"
    @State private var customEmojiInput: String = "⛺"
    @State private var amountText: String = ""
    @State private var selectedCurrency: Currency = .usd
    @State private var didInitializeCurrency = false

    @State private var photoPickerItem: PhotosPickerItem?
    @State private var selectedImageData: Data?
    @State private var selectedUIImage: UIImage?

    private let presetEmojis = ["⛺", "☔", "⛵", "🏄", "★", "☕"]

    private var parsedTargetAmount: Double? {
        AmountInputValidator.parsePositiveDouble(amountText)
    }

    private var canSubmit: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && parsedTargetAmount != nil
    }

    var body: some View {
        let mainCurrency = appState.mainCurrency

        ZStack {
            ThemeColors.appBackground
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    headerView

                    photoCard

                    nameAndEmojiCard

                    amountAndCurrencyCard(mainCurrency: mainCurrency)

                    actionButtons(mainCurrency: mainCurrency)
                        .padding(.top, 4)
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 32)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            if !didInitializeCurrency {
                selectedCurrency = appState.mainCurrency
                didInitializeCurrency = true
            }
        }
        .onChange(of: photoPickerItem) { _, newItem in
            guard let newItem else { return }
            Task {
                if let data = try? await newItem.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    selectedImageData = data
                    selectedUIImage = uiImage
                }
            }
        }
    }

    // MARK: - Subviews

    private var headerView: some View {
        HStack(spacing: 12) {
            Button {
                HapticManager.selectionFeedback()
                dismiss()
            } label: {
                Image(systemName: "arrow.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(ThemeColors.onSurface)
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(ThemeColors.surfaceContainerHigh))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back")

            VStack(alignment: .leading, spacing: 2) {
                Text("New Savings Goal")
                    .font(ThemeTypography.headlineMd)
                    .foregroundStyle(ThemeColors.onSurface)

                Text("Customize photo, amount, and currency")
                    .font(ThemeTypography.labelSm)
                    .foregroundStyle(ThemeColors.onSurfaceVariant)
            }

            Spacer()
        }
    }

    private var photoCard: some View {
        let previewImage = selectedUIImage
        return VStack(spacing: 12) {
            PhotosPicker(selection: $photoPickerItem, matching: .images) {
                ZStack {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(ThemeColors.surfaceContainerLow)

                    if let uiImage = previewImage {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 120, height: 120)
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    } else {
                        VStack(spacing: 6) {
                            PixelPiggyBankView(size: 56)
                            Text("Tap to upload")
                                .font(ThemeTypography.labelSm)
                                .foregroundStyle(ThemeColors.primary)
                        }
                    }
                }
                .frame(width: 120, height: 120)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(
                            ThemeColors.indigoPrimary.opacity(0.65),
                            style: StrokeStyle(lineWidth: 1.5, dash: [6, 5])
                        )
                )
            }
            .buttonStyle(.plain)

            Text("Click the piggy bank placeholder to choose a photo, or keep it as your goal icon.")
                .font(ThemeTypography.bodyMd)
                .foregroundStyle(ThemeColors.onSurfaceVariant)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
        }
        .frame(maxWidth: .infinity)
        .tactileCard(cornerRadius: 20, padding: 18)
    }

    private var nameAndEmojiCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Goal name")
                    .font(ThemeTypography.labelLg)
                    .foregroundStyle(ThemeColors.onSurface)

                TextField("e.g. Kyoto Spring Trip", text: $name)
                    .submitLabel(.done)
                    .font(ThemeTypography.bodyMd)
                    .foregroundStyle(ThemeColors.onSurface)
                    .padding(.horizontal, 14)
                    .frame(height: 46)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(ThemeColors.surfaceContainerLow)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(ThemeColors.outlineVariant, lineWidth: 1)
                    )
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Goal emoji")
                        .font(ThemeTypography.labelLg)
                        .foregroundStyle(ThemeColors.onSurface)
                    Spacer()
                    Text("Shown on calendar days")
                        .font(ThemeTypography.labelSm)
                        .foregroundStyle(ThemeColors.onSurfaceVariant)
                }

                HStack(spacing: 8) {
                    TextField("🎯", text: $customEmojiInput)
                        .font(.system(size: 20))
                        .multilineTextAlignment(.center)
                        .frame(width: 56, height: 42)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(ThemeColors.cardSurface)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(ThemeColors.indigoPrimary, lineWidth: 1.5)
                        )
                        .onChange(of: customEmojiInput) { _, newValue in
                            let trimmed = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
                            if let first = trimmed.first {
                                let single = String(first)
                                selectedEmoji = single
                                if customEmojiInput != single {
                                    customEmojiInput = single
                                }
                            }
                        }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(presetEmojis, id: \.self) { emoji in
                                let isSelected = selectedEmoji == emoji
                                Button {
                                    HapticManager.selectionFeedback()
                                    selectedEmoji = emoji
                                    customEmojiInput = emoji
                                } label: {
                                    Text(emoji)
                                        .font(.system(size: 18))
                                        .frame(width: 38, height: 38)
                                        .background(
                                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                .fill(isSelected ? ThemeColors.addButtonTintBg : ThemeColors.surfaceContainerLow)
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                .stroke(
                                                    isSelected ? ThemeColors.indigoPrimary : ThemeColors.outlineVariant.opacity(0.6),
                                                    lineWidth: isSelected ? 1.5 : 1
                                                )
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
        }
        .tactileCard(cornerRadius: 20, padding: 16)
    }

    private func amountAndCurrencyCard(mainCurrency: Currency) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Goal amount")
                        .font(ThemeTypography.labelLg)
                        .foregroundStyle(ThemeColors.onSurface)

                    TextField("1000", text: $amountText)
                        .keyboardType(selectedCurrency.usesDecimals ? .decimalPad : .numberPad)
                        .font(ThemeTypography.pixelMd)
                        .monospacedDigit()
                        .foregroundStyle(ThemeColors.onSurface)
                        .padding(.horizontal, 14)
                        .frame(height: 46)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(ThemeColors.surfaceContainerLow)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(ThemeColors.outlineVariant, lineWidth: 1)
                        )
                        .onChange(of: amountText) { _, newValue in
                            let sanitized = AmountInputValidator.sanitize(newValue, allowDecimals: selectedCurrency.usesDecimals)
                            if sanitized != newValue {
                                amountText = sanitized
                            }
                        }
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Currency")
                        .font(ThemeTypography.labelLg)
                        .foregroundStyle(ThemeColors.onSurface)

                    Menu {
                        ForEach(Currency.Region.allCases) { region in
                            Section(region.rawValue) {
                                ForEach(region.currencies) { item in
                                    Button {
                                        HapticManager.selectionFeedback()
                                        selectedCurrency = item
                                    } label: {
                                        if item == selectedCurrency {
                                            Label(item.menuLabel, systemImage: "checkmark")
                                        } else {
                                            Text(item.menuLabel)
                                        }
                                    }
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Text(selectedCurrency.displayLabel)
                                .font(ThemeTypography.labelLg)
                                .foregroundStyle(ThemeColors.primary)
                                .lineLimit(1)
                            Image(systemName: "chevron.down")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(ThemeColors.onSurfaceVariant)
                        }
                        .padding(.horizontal, 12)
                        .frame(height: 46)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(ThemeColors.surfaceContainerLow)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(ThemeColors.outlineVariant, lineWidth: 1)
                        )
                    }
                }
            }

            if selectedCurrency != mainCurrency {
                conversionBanner(mainCurrency: mainCurrency)
            }
        }
        .tactileCard(cornerRadius: 20, padding: 16)
    }

    private func conversionBanner(mainCurrency: Currency) -> some View {
        let rateSummary = appState.exchangeRateService.formattedRateSummary(from: selectedCurrency, to: mainCurrency)
        let entered = parsedTargetAmount ?? 0
        let converted = appState.exchangeRateService.convert(entered, from: selectedCurrency, to: mainCurrency)

        return HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Converted to main currency (\(mainCurrency.rawValue))")
                    .font(ThemeTypography.labelSm)
                    .foregroundStyle(ThemeColors.onSecondaryContainer)

                Text(rateSummary)
                    .font(ThemeTypography.labelSm)
                    .foregroundStyle(ThemeColors.onSecondaryContainer.opacity(0.85))
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("≈")
                    .font(ThemeTypography.pixelSm)
                    .foregroundStyle(ThemeColors.onSecondaryContainer)
                Text(mainCurrency.format(converted))
                    .font(ThemeTypography.pixelMd)
                    .monospacedDigit()
                    .foregroundStyle(ThemeColors.onSecondaryContainer)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(ThemeColors.conversionBannerBg)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(ThemeColors.secondary.opacity(0.35), lineWidth: 1)
        )
    }

    private func actionButtons(mainCurrency: Currency) -> some View {
        HStack(spacing: 12) {
            Button("Cancel") {
                dismiss()
            }
            .buttonStyle(TonalPillButtonStyle(
                backgroundColor: ThemeColors.surfaceContainerHigh,
                foregroundColor: ThemeColors.onSurface
            ))
            .frame(maxWidth: 130)

            Button("Create Goal") {
                createGoal()
            }
            .buttonStyle(PrimaryPillButtonStyle(
                isEnabled: canSubmit,
                backgroundColor: ThemeColors.primary,
                foregroundColor: ThemeColors.onPrimary
            ))
            .disabled(!canSubmit)
        }
    }

    // MARK: - Persistence

    private func createGoal() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty, let originalTarget = parsedTargetAmount else { return }

        let targetUSD = appState.exchangeRateService.toUSD(originalTarget, from: selectedCurrency)
        let savedFilename = selectedImageData.flatMap { PhotoStorageService.saveImageData($0) }

        let goal = SavingsGoal(
            name: trimmedName,
            emoji: selectedEmoji.isEmpty ? "★" : selectedEmoji,
            targetAmountUSD: targetUSD,
            savedAmountUSD: 0,
            originalCurrencyCode: selectedCurrency.rawValue,
            originalTargetAmount: originalTarget,
            photoFilename: savedFilename,
            createdAt: Date(),
            sortOrder: nextSortOrder
        )

        modelContext.insert(goal)
        try? modelContext.save()
        HapticManager.topUpFeedback()
        dismiss()
    }
}
