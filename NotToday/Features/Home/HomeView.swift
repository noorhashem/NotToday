import SwiftData
import SwiftUI

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(AppState.self) private var appState

    @Query(sort: [SortDescriptor(\SavingsGoal.sortOrder), SortDescriptor(\SavingsGoal.createdAt)])
    private var goals: [SavingsGoal]

    @State private var activeDialGoalID: UUID?
    @State private var activeDialMode: SpeedDialMode?

    @State private var customAmountContext: (goal: SavingsGoal, mode: SpeedDialMode)?
    @State private var goalReachedContext: (name: String, emoji: String)?

    @State private var sparkleTriggers: [UUID: UUID] = [:]
    @State private var triggeredSparkleGoals: Set<UUID> = []

    @State private var piggyToast: PiggyToastData?
    @State private var toastDismissTask: Task<Void, Never>?

    @State private var showAddGoal = false
    @State private var showSettings = false

    private var totalSavedUSD: Double {
        goals.reduce(0) { $0 + $1.savedAmountUSD }
    }

    var body: some View {
        let currency = appState.mainCurrency
        let totalSavedDisplay = appState.exchangeRateService.fromUSD(totalSavedUSD, to: currency)

        ZStack(alignment: .bottomTrailing) {
            ThemeColors.appBackground
                .ignoresSafeArea()

            List {
                VStack(alignment: .leading, spacing: 16) {
                    headerView(currency: currency)

                    totalSavedCard(totalSavedDisplay: totalSavedDisplay, currency: currency)

                    quoteBanner
                }
                .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 8, trailing: 16))
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)

                if goals.isEmpty {
                    emptyGoalsState
                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                } else {
                    ForEach(goals) { goal in
                        GoalCardView(
                            goal: goal,
                            mainCurrency: currency,
                            exchangeRateService: appState.exchangeRateService,
                            activeDialMode: activeDialGoalID == goal.id ? activeDialMode : nil,
                            sparkleTrigger: sparkleTriggers[goal.id] ?? UUID(),
                            hasTriggeredSparkle: triggeredSparkleGoals.contains(goal.id),
                            onToggleDial: { mode in
                                toggleDial(for: goal, mode: mode)
                            },
                            onQuickAmount: { mode, amount in
                                closeDial()
                                applyAmount(amount, mode: mode, to: goal)
                            },
                            onCustomAmount: { mode in
                                closeDial()
                                customAmountContext = (goal, mode)
                            }
                        )
                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                deleteGoal(goal)
                            } label: {
                                Label("Delete", systemImage: "trash.fill")
                            }
                        }
                    }
                }

                Color.clear
                    .frame(height: 92)
                    .listRowInsets(EdgeInsets())
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)

            // Bottom floating piggy bank toast (wiggles, fades in & fades out over ~2.2s)
            if let toast = piggyToast {
                HStack {
                    Spacer()
                    PiggyToastView(data: toast)
                    Spacer()
                }
                .padding(.bottom, 22)
                .padding(.trailing, 40)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(20)
            }

            // Floating Add Goal FAB at bottom right
            Button {
                HapticManager.selectionFeedback()
                closeDial()
                showAddGoal = true
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 56, height: 56)
                    .background(
                        Circle()
                            .fill(ThemeColors.indigoPrimary)
                    )
                    .shadow(color: ThemeColors.indigoPrimary.opacity(0.36), radius: 14, x: 0, y: 6)
            }
            .padding(.trailing, 16)
            .padding(.bottom, 18)
            .accessibilityLabel("Add savings goal")
            .zIndex(25)

            // Custom Amount Modal Overlay
            if let ctx = customAmountContext {
                CustomAmountOverlay(
                    goal: ctx.goal,
                    mode: ctx.mode,
                    currency: currency,
                    onCancel: {
                        customAmountContext = nil
                    },
                    onSubmit: { amount in
                        let targetGoal = ctx.goal
                        let targetMode = ctx.mode
                        customAmountContext = nil
                        applyAmount(amount, mode: targetMode, to: targetGoal)
                    }
                )
                .zIndex(40)
            }

            // Goal Reached Celebration Popover
            if let reached = goalReachedContext {
                GoalReachedOverlay(
                    goalName: reached.name,
                    goalEmoji: reached.emoji,
                    onDismiss: {
                        withAnimation(.easeOut(duration: 0.2)) {
                            goalReachedContext = nil
                        }
                    }
                )
                .zIndex(50)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(isPresented: $showAddGoal) {
            AddGoalView(nextSortOrder: (goals.map(\.sortOrder).max() ?? -1) + 1)
        }
        .navigationDestination(isPresented: $showSettings) {
            SettingsView()
        }
    }

    // MARK: - Subviews

    private func headerView(currency: Currency) -> some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("My Savings")
                    .font(ThemeTypography.headlineLgMobile)
                    .foregroundStyle(ThemeColors.onSurface)

                Text("Tap + on any goal to top up")
                    .font(ThemeTypography.labelSm)
                    .foregroundStyle(ThemeColors.onSurfaceVariant)
            }

            Spacer()

            Menu {
                ForEach(Currency.Region.allCases) { region in
                    Section(region.rawValue) {
                        ForEach(region.currencies) { item in
                            Button {
                                HapticManager.selectionFeedback()
                                appState.mainCurrency = item
                            } label: {
                                if item == currency {
                                    Label(item.menuLabel, systemImage: "checkmark")
                                } else {
                                    Text(item.menuLabel)
                                }
                            }
                        }
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    Text(currency.shortLabel)
                        .font(ThemeTypography.labelLg)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(size: 11, weight: .semibold))
                }
                .foregroundStyle(ThemeColors.primary)
                .padding(.horizontal, 12)
                .frame(height: 36)
                .background(
                    Capsule(style: .continuous)
                        .fill(ThemeColors.surfaceContainerLow)
                )
                .overlay(
                    Capsule(style: .continuous)
                        .stroke(ThemeColors.outlineVariant.opacity(0.65), lineWidth: 1)
                )
            }

            Button {
                HapticManager.selectionFeedback()
                closeDial()
                showSettings = true
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(ThemeColors.onSurfaceVariant)
                    .frame(width: 38, height: 38)
                    .background(
                        Circle()
                            .fill(ThemeColors.surfaceContainerHigh)
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Settings")
        }
    }

    private func totalSavedCard(totalSavedDisplay: Double, currency: Currency) -> some View {
        HStack {
            Text("Total Saved")
                .font(ThemeTypography.labelSm)
                .foregroundStyle(ThemeColors.onSurfaceVariant)

            Spacer()

            HStack(spacing: 8) {
                Text(currency.format(totalSavedDisplay))
                    .font(ThemeTypography.pixelLg)
                    .monospacedDigit()
                    .foregroundStyle(ThemeColors.onSurface)

                PixelCoinView(progress: 1.0, size: 26)
            }
        }
        .tactileCard(cornerRadius: 16, padding: 14)
    }

    private var quoteBanner: some View {
        Text("\"Whenever you stop impulsively buying something, add the amount you saved to your goal and stash it somewhere in your bank. You can do it! Just remember, Not Today is your cue to yourself.\"")
            .font(ThemeTypography.labelSm)
            .foregroundStyle(ThemeColors.onSurfaceVariant)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 2)
    }

    private var emptyGoalsState: some View {
        VStack(spacing: 14) {
            PixelPiggyBankView(size: 64)
            Text("No savings goals yet")
                .font(ThemeTypography.titleMd)
                .foregroundStyle(ThemeColors.onSurface)
            Text("Tap the + button below to create your first savings goal with a photo, emoji, and target amount.")
                .font(ThemeTypography.bodyMd)
                .foregroundStyle(ThemeColors.onSurfaceVariant)
                .multilineTextAlignment(.center)
            Button("Create First Goal") {
                showAddGoal = true
            }
            .buttonStyle(PrimaryPillButtonStyle(
                backgroundColor: ThemeColors.indigoPrimary,
                foregroundColor: .white
            ))
            .frame(maxWidth: 220)
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .tactileCard(cornerRadius: 20, padding: 20)
    }

    // MARK: - Actions

    private func toggleDial(for goal: SavingsGoal, mode: SpeedDialMode) {
        HapticManager.selectionFeedback()
        withAnimation(.spring(response: 0.24, dampingFraction: 0.78)) {
            if activeDialGoalID == goal.id && activeDialMode == mode {
                activeDialGoalID = nil
                activeDialMode = nil
            } else {
                activeDialGoalID = goal.id
                activeDialMode = mode
            }
        }
    }

    private func closeDial() {
        withAnimation(.easeOut(duration: 0.15)) {
            activeDialGoalID = nil
            activeDialMode = nil
        }
    }

    private func deleteGoal(_ goal: SavingsGoal) {
        if activeDialGoalID == goal.id {
            activeDialGoalID = nil
            activeDialMode = nil
        }
        if customAmountContext?.goal.id == goal.id {
            customAmountContext = nil
        }
        PhotoStorageService.deleteImage(filename: goal.photoFilename)
        modelContext.delete(goal)
        try? modelContext.save()
        HapticManager.selectionFeedback()
    }

    private func applyAmount(_ amount: Double, mode: SpeedDialMode, to goal: SavingsGoal) {
        guard amount > 0 else { return }
        let currency = appState.mainCurrency
        let signedUserAmount = mode == .add ? amount : -amount
        let deltaUSD = appState.exchangeRateService.toUSD(signedUserAmount, from: currency)

        let result = goal.applyDelta(
            amountUSD: deltaUSD,
            userAmount: amount,
            currency: currency,
            at: Date()
        )
        try? modelContext.save()

        if mode == .add {
            HapticManager.topUpFeedback()
            triggeredSparkleGoals.insert(goal.id)
            sparkleTriggers[goal.id] = UUID()
            showPiggyToast(deltaText: "+\(currency.format(amount))", goalName: goal.name)

            if result.didJustReachGoal {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    HapticManager.goalReachedFeedback()
                    withAnimation(.easeOut(duration: 0.2)) {
                        goalReachedContext = (goal.name, goal.emoji)
                    }
                }
            }
        } else {
            HapticManager.selectionFeedback()
        }
    }

    private func showPiggyToast(deltaText: String, goalName: String) {
        toastDismissTask?.cancel()
        withAnimation(.spring(response: 0.32, dampingFraction: 0.75)) {
            piggyToast = PiggyToastData(formattedDelta: deltaText, goalName: goalName)
        }
        toastDismissTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(2200))
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.35)) {
                piggyToast = nil
            }
        }
    }
}
