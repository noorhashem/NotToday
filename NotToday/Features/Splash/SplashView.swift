import SwiftUI

/// Launch Splash Screen matching Figma frames `12:2` (Light) and `12:139` (Dark):
/// displays the pixel-art shop aisle, the pixel piggy bank, and an animated
/// speech bubble where `"maybe"` and purple `"Not Today?"` pop in sequentially.
struct SplashView: View {
    let onFinish: () -> Void

    @Environment(\.colorScheme) private var colorScheme

    // Staged animation states
    @State private var sceneAppeared = false
    @State private var showBubble = false
    @State private var bubbleFadedOut = false
    @State private var showMaybeWord = false
    @State private var showNotTodayWords = false
    @State private var piggyHopOffset: CGFloat = 0
    @State private var piggyWiggleDegrees: Double = 0
    @State private var animationTask: Task<Void, Never>?

    private var bubbleFill: Color {
        colorScheme == .dark ? ThemeColors.surfaceContainerHigh : Color.white
    }

    private var bubbleStroke: Color {
        ThemeColors.outlineVariant
    }

    var body: some View {
        ZStack {
            ThemeColors.appBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer(minLength: 24)

                // Framed Pixel-Art Shop Aisle Scene + Piggy + Animated Speech Bubble
                shopAisleStage
                    .padding(.horizontal, 16)
                    .scaleEffect(sceneAppeared ? 1.0 : 0.96)
                    .opacity(sceneAppeared ? 1.0 : 0.0)

                // Brand Headline ("NOTTODAY") & Tagline
                brandHeadlineSection
                    .padding(.horizontal, 28)
                    .padding(.top, 22)
                    .opacity(sceneAppeared ? 1.0 : 0.0)

                Spacer(minLength: 24)

                // Bottom CTA Footer ("Start Saving ->")
                bottomCTAButton
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.35)) {
                sceneAppeared = true
            }
            playSpeechAnimation()
        }
        .onDisappear {
            animationTask?.cancel()
        }
    }

    // MARK: - Shop Aisle Stage

    private var shopAisleStage: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let scaleX = w / 358.0
            let scaleY = h / 393.4

            ZStack {
                // Outer framed container
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(ThemeColors.surfaceContainerLow)

                // Exact 90-shape Figma pixel shop aisle illustration
                PixelShopAisleView()
                    .padding(2)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

                // Speech bubble positioned directly above the piggy bank (Figma 12:104)
                speechBubbleView
                    .scaleEffect(showBubble ? (bubbleFadedOut ? 0.96 : 1.0) : 0.18, anchor: .bottom)
                    .opacity(showBubble && !bubbleFadedOut ? 1.0 : 0.0)
                    .offset(y: bubbleFadedOut ? -6 : 0)
                    .position(
                        x: w * 0.5,
                        y: (231.4 + 26.0) * scaleY
                    )

                // Tappable Pixel Piggy standing in the center of the aisle (Figma 12:111)
                Button {
                    playSpeechAnimation()
                } label: {
                    PixelPiggyBankView(size: 96 * min(scaleX, scaleY))
                        .rotationEffect(.degrees(piggyWiggleDegrees))
                        .offset(y: piggyHopOffset)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Piggy bank saying maybe Not Today? Tap to replay animation")
                .position(
                    x: w * 0.5,
                    y: (289.4 + 42.0) * scaleY
                )
            }
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(ThemeColors.outlineVariant.opacity(colorScheme == .dark ? 0.85 : 0.9), lineWidth: 2)
            )
            .shadow(
                color: Color.black.opacity(colorScheme == .dark ? 0.35 : 0.08),
                radius: 16,
                x: 0,
                y: 6
            )
        }
        .aspectRatio(358.0 / 393.4, contentMode: .fit)
        .frame(maxWidth: 370)
    }

    // MARK: - Speech Bubble ("maybe Not Today?")

    private var speechBubbleView: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                // "maybe" popping in first
                PixelBitmapTextView(
                    text: "MAYBE",
                    pixelSize: 1.9,
                    letterSpacingPixels: 2,
                    color: ThemeColors.onSurface
                )
                .scaleEffect(showMaybeWord ? 1.0 : 0.35)
                .opacity(showMaybeWord ? 1.0 : 0.0)
                .offset(y: showMaybeWord ? 0 : 6)

                // "Not Today?" popping in second in primary purple (#4546B4 Light / #C1C1FF Dark)
                PixelBitmapTextView(
                    text: "NOT TODAY?",
                    pixelSize: 1.9,
                    letterSpacingPixels: 2,
                    color: ThemeColors.primary
                )
                .scaleEffect(showNotTodayWords ? 1.0 : 0.3)
                .opacity(showNotTodayWords ? 1.0 : 0.0)
                .offset(y: showNotTodayWords ? 0 : 8)
            }
            .padding(.horizontal, 20)
            .frame(height: 46)
            .background(
                Capsule(style: .continuous)
                    .fill(bubbleFill)
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(bubbleStroke, lineWidth: 1.5)
            )
            .shadow(
                color: Color.black.opacity(colorScheme == .dark ? 0.35 : 0.1),
                radius: 10,
                x: 0,
                y: 4
            )

            // Crisp 2-step pixel speech bubble pointer tail matching Figma 12:108
            VStack(spacing: 0) {
                Rectangle()
                    .fill(bubbleFill)
                    .frame(width: 14, height: 5)
                    .overlay(alignment: .leading) {
                        Rectangle().fill(bubbleStroke).frame(width: 1.5)
                    }
                    .overlay(alignment: .trailing) {
                        Rectangle().fill(bubbleStroke).frame(width: 1.5)
                    }

                Rectangle()
                    .fill(bubbleFill)
                    .frame(width: 8, height: 5)
                    .overlay(alignment: .leading) {
                        Rectangle().fill(bubbleStroke).frame(width: 1.5)
                    }
                    .overlay(alignment: .trailing) {
                        Rectangle().fill(bubbleStroke).frame(width: 1.5)
                    }
                    .overlay(alignment: .bottom) {
                        Rectangle().fill(bubbleStroke).frame(height: 1.5)
                    }
            }
            .offset(y: -1.5) // Seamlessly joins the bottom border of the pill
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("maybe Not Today?")
    }

    // MARK: - Brand Headline & Tagline

    private var brandHeadlineSection: some View {
        VStack(spacing: 14) {
            HStack(spacing: 6) {
                PixelBitmapTextView(
                    text: "NOT",
                    pixelSize: 3.3,
                    letterSpacingPixels: 2,
                    color: ThemeColors.onSurface
                )

                PixelBitmapTextView(
                    text: "TODAY",
                    pixelSize: 3.3,
                    letterSpacingPixels: 2,
                    color: ThemeColors.primary
                )
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Not Today")

            Text(
                colorScheme == .dark
                ? "Pause before you buy. Turn skipped impulse spends into real savings goals."
                : "Pause before you buy, log your progress. Turn skipped impulse spends into real big saving goals. Be a mindful spender instead ✨"
            )
            .font(ThemeTypography.bodyMd)
            .foregroundStyle(ThemeColors.onSurfaceVariant)
            .multilineTextAlignment(.center)
            .lineSpacing(3)
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - Bottom CTA

    private var bottomCTAButton: some View {
        Button {
            HapticManager.topUpFeedback()
            onFinish()
        } label: {
            HStack(spacing: 8) {
                Text("Start Saving")
                    .font(ThemeTypography.labelLg)
                Image(systemName: "arrow.right")
                    .font(.system(size: 15, weight: .semibold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                Capsule(style: .continuous)
                    .fill(ThemeColors.indigoPrimary)
            )
            .shadow(
                color: ThemeColors.indigoPrimary.opacity(0.34),
                radius: 14,
                x: 0,
                y: 6
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Speech Pop-In Choreography

    private func playSpeechAnimation() {
        animationTask?.cancel()

        showBubble = false
        bubbleFadedOut = false
        showMaybeWord = false
        showNotTodayWords = false
        piggyHopOffset = 0
        piggyWiggleDegrees = 0

        animationTask = Task { @MainActor in
            // 1. Brief initial beat as the shop aisle loads, then piggy hops up
            try? await Task.sleep(for: .milliseconds(160))
            guard !Task.isCancelled else { return }

            withAnimation(.spring(response: 0.25, dampingFraction: 0.55)) {
                piggyHopOffset = -8
                piggyWiggleDegrees = -5
            }

            try? await Task.sleep(for: .milliseconds(140))
            guard !Task.isCancelled else { return }

            // 2. Speech bubble springs open from the piggy
            withAnimation(.spring(response: 0.36, dampingFraction: 0.64)) {
                piggyHopOffset = 0
                piggyWiggleDegrees = 4
                showBubble = true
            }

            // 3. "maybe" pops in as the piggy starts speaking
            try? await Task.sleep(for: .milliseconds(150))
            guard !Task.isCancelled else { return }

            withAnimation(.spring(response: 0.3, dampingFraction: 0.62)) {
                showMaybeWord = true
                piggyWiggleDegrees = -3
            }

            // 4. "Not Today?" pops in in primary purple with extra bounce + subtle haptic tap
            try? await Task.sleep(for: .milliseconds(250))
            guard !Task.isCancelled else { return }

            HapticManager.selectionFeedback()
            withAnimation(.spring(response: 0.34, dampingFraction: 0.56)) {
                showNotTodayWords = true
                piggyHopOffset = -4
                piggyWiggleDegrees = 0
            }

            try? await Task.sleep(for: .milliseconds(140))
            guard !Task.isCancelled else { return }

            withAnimation(.spring(response: 0.28, dampingFraction: 0.7)) {
                piggyHopOffset = 0
            }

            // 5. Hold so the user reads "MAYBE NOT TODAY?", then smoothly fade out once
            try? await Task.sleep(for: .milliseconds(1450))
            guard !Task.isCancelled else { return }

            withAnimation(.easeInOut(duration: 0.5)) {
                bubbleFadedOut = true
            }
        }
    }
}
