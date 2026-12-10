import SwiftData
import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(AppState.self) private var appState

    @Query private var goals: [SavingsGoal]

    @State private var showRestoreConfirmation = false
    @State private var statusBanner: (message: String, isError: Bool)?

    private static let relativeDateFormatter: RelativeDateTimeFormatter = {
        let fmt = RelativeDateTimeFormatter()
        fmt.unitsStyle = .short
        return fmt
    }()

    var body: some View {
        @Bindable var bindableState = appState

        ZStack {
            ThemeColors.appBackground
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    headerView

                    if let status = statusBanner {
                        statusBannerView(message: status.message, isError: status.isError)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Appearance")
                            .font(ThemeTypography.labelSm)
                            .foregroundStyle(ThemeColors.onSurfaceVariant)
                            .padding(.horizontal, 4)

                        appearanceCard(isDarkMode: $bindableState.isDarkMode)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("iCloud Backup")
                            .font(ThemeTypography.labelSm)
                            .foregroundStyle(ThemeColors.onSurfaceVariant)
                            .padding(.horizontal, 4)

                        iCloudBackupCard
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 32)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .alert("Retrieve from iCloud?", isPresented: $showRestoreConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Retrieve", role: .destructive) {
                performRestore()
            }
        } message: {
            Text("This will replace your current local goals and deposit history with your saved iCloud backup.")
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
                Text("Settings")
                    .font(ThemeTypography.headlineMd)
                    .foregroundStyle(ThemeColors.onSurface)

                Text("iCloud backup and appearance")
                    .font(ThemeTypography.labelSm)
                    .foregroundStyle(ThemeColors.onSurfaceVariant)
            }

            Spacer()
        }
    }

    private func appearanceCard(isDarkMode: Binding<Bool>) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "moon.fill")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(ThemeColors.primary)
                .frame(width: 40, height: 40)
                .background(Circle().fill(ThemeColors.addButtonTintBg))

            VStack(alignment: .leading, spacing: 2) {
                Text("Dark Mode")
                    .font(ThemeTypography.titleMd)
                    .foregroundStyle(ThemeColors.onSurface)

                Text(isDarkMode.wrappedValue ? "Dark mode active" : "Light mode active")
                    .font(ThemeTypography.labelSm)
                    .foregroundStyle(ThemeColors.onSurfaceVariant)
            }

            Spacer()

            Toggle("Dark Mode", isOn: isDarkMode)
                .labelsHidden()
                .tint(ThemeColors.indigoPrimary)
                .onChange(of: isDarkMode.wrappedValue) { _, _ in
                    HapticManager.selectionFeedback()
                }
        }
        .tactileCard(cornerRadius: 20, padding: 16)
    }

    private var iCloudBackupCard: some View {
        let backupService = appState.backupService
        let lastBackupLabel: String = {
            guard let date = backupService.lastBackupDate else {
                return "Never backed up"
            }
            if Calendar.current.isDateInToday(date) {
                return "Last backup Today"
            }
            return "Last backup \(Self.relativeDateFormatter.localizedString(for: date, relativeTo: Date()))"
        }()

        return VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Image(systemName: "icloud.and.arrow.up.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(ThemeColors.onSecondaryContainer)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(ThemeColors.secondaryContainer))

                VStack(alignment: .leading, spacing: 2) {
                    Text("Goals & History")
                        .font(ThemeTypography.titleMd)
                        .foregroundStyle(ThemeColors.onSurface)

                    Text("\(goals.count) \(goals.count == 1 ? "goal" : "goals") ready · \(lastBackupLabel)")
                        .font(ThemeTypography.labelSm)
                        .foregroundStyle(ThemeColors.onSurfaceVariant)
                }

                Spacer()

                Text(backupService.isUsingICloud ? "iCloud" : "Local")
                    .font(ThemeTypography.labelSm)
                    .foregroundStyle(ThemeColors.onSecondaryContainer)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        Capsule(style: .continuous)
                            .fill(ThemeColors.secondaryContainer)
                    )
            }

            Button {
                performBackup()
            } label: {
                HStack(spacing: 8) {
                    if backupService.isBusy {
                        ProgressView()
                            .tint(ThemeColors.onPrimary)
                    } else {
                        Image(systemName: "icloud.and.arrow.up")
                    }
                    Text("Back Up to iCloud")
                }
            }
            .buttonStyle(PrimaryPillButtonStyle(
                isEnabled: !backupService.isBusy,
                backgroundColor: ThemeColors.primary,
                foregroundColor: ThemeColors.onPrimary
            ))
            .disabled(backupService.isBusy)

            Button {
                HapticManager.selectionFeedback()
                showRestoreConfirmation = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "icloud.and.arrow.down")
                        .foregroundStyle(ThemeColors.secondary)
                    Text("Retrieve from iCloud")
                }
            }
            .buttonStyle(TonalPillButtonStyle(
                backgroundColor: ThemeColors.surfaceContainerLow,
                foregroundColor: ThemeColors.onSurface
            ))
            .disabled(backupService.isBusy)

            if !backupService.isUsingICloud {
                Text("Sign in to iCloud on your device to sync backups across devices with your Apple ID. Using local app backup in the meantime.")
                    .font(ThemeTypography.labelSm)
                    .foregroundStyle(ThemeColors.onSurfaceVariant)
            }
        }
        .tactileCard(cornerRadius: 20, padding: 16)
    }

    private func statusBannerView(message: String, isError: Bool) -> some View {
        HStack(spacing: 10) {
            Image(systemName: isError ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                .foregroundStyle(isError ? ThemeColors.error : ThemeColors.progressGreen)

            Text(message)
                .font(ThemeTypography.labelSm)
                .foregroundStyle(ThemeColors.onSurface)

            Spacer()

            Button {
                withAnimation { statusBanner = nil }
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(ThemeColors.onSurfaceVariant)
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(isError ? ThemeColors.errorContainer.opacity(0.45) : ThemeColors.calendarDepositTint)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(
                    isError ? ThemeColors.error.opacity(0.45) : ThemeColors.progressGreen.opacity(0.55),
                    lineWidth: 1
                )
        )
    }

    // MARK: - Actions

    private func performBackup() {
        Task {
            do {
                _ = try await appState.backupService.backup(
                    modelContext: modelContext,
                    mainCurrency: appState.mainCurrency
                )
                HapticManager.goalReachedFeedback()
                withAnimation {
                    statusBanner = (
                        appState.backupService.isUsingICloud
                        ? "Backup saved to your Apple ID iCloud Drive."
                        : "Backup saved locally (iCloud unavailable in this environment).",
                        false
                    )
                }
            } catch {
                withAnimation {
                    statusBanner = (error.localizedDescription, true)
                }
            }
        }
    }

    private func performRestore() {
        Task {
            do {
                let summary = try await appState.backupService.retrieve(into: modelContext)
                if Currency(rawValue: summary.mainCurrencyCode) != nil {
                    appState.mainCurrencyCode = summary.mainCurrencyCode
                }
                HapticManager.goalReachedFeedback()
                withAnimation {
                    statusBanner = (
                        "Restored \(summary.goalsRestored) goals and \(summary.depositsRestored) deposits.",
                        false
                    )
                }
            } catch {
                withAnimation {
                    statusBanner = (error.localizedDescription, true)
                }
            }
        }
    }
}
