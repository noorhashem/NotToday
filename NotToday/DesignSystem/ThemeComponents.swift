import SwiftUI
import UIKit

/// Installs a non-blocking window tap recognizer (`cancelsTouchesInView = false`)
/// that dismisses the software keyboard whenever the user taps anywhere outside
/// a `UITextField` or `UITextView`, without intercepting buttons, menus, or pickers.
struct DismissKeyboardOnTapOutside: UIViewRepresentable {
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> PassthroughInstallerView {
        let view = PassthroughInstallerView()
        view.coordinator = context.coordinator
        return view
    }

    func updateUIView(_ uiView: PassthroughInstallerView, context: Context) {
        uiView.installIfNeeded()
    }

    final class PassthroughInstallerView: UIView {
        weak var coordinator: Coordinator?

        override init(frame: CGRect) {
            super.init(frame: frame)
            isUserInteractionEnabled = false
            backgroundColor = .clear
        }

        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            installIfNeeded()
        }

        func installIfNeeded() {
            guard let window, let coordinator else { return }
            coordinator.attach(to: window)
        }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        private weak var attachedWindow: UIWindow?

        func attach(to window: UIWindow) {
            guard attachedWindow !== window else { return }
            let recognizer = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
            recognizer.cancelsTouchesInView = false
            recognizer.delaysTouchesBegan = false
            recognizer.delaysTouchesEnded = false
            recognizer.delegate = self
            window.addGestureRecognizer(recognizer)
            attachedWindow = window
        }

        @objc private func handleTap(_ recognizer: UITapGestureRecognizer) {
            guard recognizer.state == .ended else { return }
            attachedWindow?.endEditing(true)
        }

        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
        ) -> Bool {
            true
        }

        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
            var current: UIView? = touch.view
            while let view = current {
                if view is UITextField || view is UITextView {
                    return false
                }
                current = view.superview
            }
            return true
        }
    }
}

extension View {
    func dismissKeyboardOnTapOutside() -> some View {
        background(
            DismissKeyboardOnTapOutside()
                .frame(width: 0, height: 0)
        )
    }
}

/// Soft tactile card styling matching the NotToday design system.
struct TactileCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 20
    var padding: CGFloat = 16
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(ThemeColors.cardSurface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(ThemeColors.outlineVariant.opacity(colorScheme == .dark ? 0.55 : 0.7), lineWidth: 1)
            )
            .shadow(
                color: Color.black.opacity(colorScheme == .dark ? 0.25 : 0.045),
                radius: 10,
                x: 0,
                y: 3
            )
    }
}

extension View {
    func tactileCard(cornerRadius: CGFloat = 20, padding: CGFloat = 16) -> some View {
        modifier(TactileCardModifier(cornerRadius: cornerRadius, padding: padding))
    }
}

/// Full-pill primary indigo/accent CTA button style.
struct PrimaryPillButtonStyle: ButtonStyle {
    var isEnabled: Bool = true
    var backgroundColor: Color = ThemeColors.primary
    var foregroundColor: Color = ThemeColors.onPrimary

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(ThemeTypography.labelLg)
            .foregroundStyle(foregroundColor)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(
                Capsule(style: .continuous)
                    .fill(backgroundColor)
                    .opacity(isEnabled ? (configuration.isPressed ? 0.85 : 1.0) : 0.5)
            )
            .scaleEffect(configuration.isPressed && isEnabled ? 0.98 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// Full-pill tonal secondary button style.
struct TonalPillButtonStyle: ButtonStyle {
    var backgroundColor: Color = ThemeColors.surfaceContainerHigh
    var foregroundColor: Color = ThemeColors.onSurface

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(ThemeTypography.labelLg)
            .foregroundStyle(foregroundColor)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(
                Capsule(style: .continuous)
                    .fill(backgroundColor)
                    .opacity(configuration.isPressed ? 0.75 : 1.0)
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
