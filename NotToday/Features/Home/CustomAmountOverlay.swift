import SwiftUI

struct CustomAmountOverlay: View {
    let goal: SavingsGoal
    let mode: SpeedDialMode
    let currency: Currency
    let onCancel: () -> Void
    let onSubmit: (Double) -> Void

    @State private var amountText: String = ""
    @FocusState private var isInputFocused: Bool

    private var parsedAmount: Double? {
        AmountInputValidator.parsePositiveDouble(amountText)
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .onTapGesture {
                    if isInputFocused {
                        isInputFocused = false
                    } else {
                        onCancel()
                    }
                }

            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(mode == .add ? "Custom Amount" : "Remove Amount")
                            .font(ThemeTypography.headlineMd)
                            .foregroundStyle(ThemeColors.onSurface)

                        Text("\(goal.name) \(goal.emoji)")
                            .font(ThemeTypography.bodyMd)
                            .foregroundStyle(ThemeColors.onSurfaceVariant)
                    }

                    Spacer()

                    Button(action: onCancel) {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(ThemeColors.onSurfaceVariant)
                            .frame(width: 34, height: 34)
                            .background(Circle().fill(ThemeColors.surfaceContainerHigh))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Close")
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Enter amount")
                        .font(ThemeTypography.labelSm)
                        .foregroundStyle(ThemeColors.onSurfaceVariant)

                    HStack(spacing: 10) {
                        TextField("0", text: $amountText)
                            .keyboardType(currency.usesDecimals ? .decimalPad : .numberPad)
                            .font(ThemeTypography.pixelMd)
                            .monospacedDigit()
                            .foregroundStyle(ThemeColors.onSurface)
                            .focused($isInputFocused)
                            .padding(.horizontal, 14)
                            .frame(height: 50)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(ThemeColors.surfaceContainerLow)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(ThemeColors.outlineVariant, lineWidth: 1)
                            )
                            .onChange(of: amountText) { _, newValue in
                                let sanitized = AmountInputValidator.sanitize(newValue, allowDecimals: currency.usesDecimals)
                                if sanitized != newValue {
                                    amountText = sanitized
                                }
                            }

                        HStack(spacing: 8) {
                            Text(currency.rawValue)
                                .font(ThemeTypography.pixelSm)
                                .foregroundStyle(ThemeColors.onSurface)
                            PixelCoinView(progress: 1.0, size: 20)
                        }
                        .padding(.horizontal, 14)
                        .frame(height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(ThemeColors.surfaceContainerLow)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(ThemeColors.outlineVariant, lineWidth: 1)
                        )
                    }
                }

                HStack(spacing: 10) {
                    Spacer()

                    Button("Cancel", action: onCancel)
                        .buttonStyle(TonalPillButtonStyle(
                            backgroundColor: ThemeColors.surfaceContainerHigh,
                            foregroundColor: ThemeColors.onSurface
                        ))
                        .frame(width: 100)

                    Button("OK") {
                        if let amount = parsedAmount {
                            onSubmit(amount)
                        }
                    }
                    .buttonStyle(PrimaryPillButtonStyle(
                        isEnabled: parsedAmount != nil,
                        backgroundColor: mode == .add ? ThemeColors.primary : ThemeColors.error,
                        foregroundColor: .white
                    ))
                    .disabled(parsedAmount == nil)
                    .frame(width: 96)
                }
            }
            .padding(22)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(ThemeColors.cardSurface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(ThemeColors.outlineVariant.opacity(0.6), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.22), radius: 24, x: 0, y: 12)
            .padding(.horizontal, 24)
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                isInputFocused = true
            }
        }
    }
}
