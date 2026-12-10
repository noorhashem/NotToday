import SwiftUI

/// Full-screen falling pixel confetti animation rendered via TimelineView + Canvas
/// for the Goal Reached celebration.
struct PixelConfettiCanvas: View {
    private struct Particle {
        let xFraction: Double
        let startYFraction: Double
        let speed: Double
        let size: CGFloat
        let swayAmplitude: Double
        let swayFrequency: Double
        let phaseOffset: Double
        let color: Color
    }

    private let particles: [Particle]
    private let startDate = Date()

    init(count: Int = 64) {
        let palette: [Color] = [
            ThemeColors.progressGreen,
            ThemeColors.marigold,
            ThemeColors.skyCyan,
            ThemeColors.indigoPrimary,
            ThemeColors.piggyBody
        ]
        var generated: [Particle] = []
        for i in 0..<count {
            // Deterministic pseudo-random spread for crisp consistent distribution
            let seed = Double(i)
            let xFrac = ((sin(seed * 12.9898) * 43758.5453).truncatingRemainder(dividingBy: 1.0) + 1.0)
                .truncatingRemainder(dividingBy: 1.0)
            let yFrac = ((sin(seed * 78.233) * 19341.123).truncatingRemainder(dividingBy: 1.0) + 1.0)
                .truncatingRemainder(dividingBy: 1.0)
            generated.append(
                Particle(
                    xFraction: xFrac,
                    startYFraction: -yFrac * 0.9,
                    speed: 0.22 + Double(i % 5) * 0.055,
                    size: CGFloat(6 + (i % 3) * 3),
                    swayAmplitude: 10 + Double(i % 4) * 5,
                    swayFrequency: 1.8 + Double(i % 3) * 0.7,
                    phaseOffset: seed * 0.6,
                    color: palette[i % palette.count]
                )
            )
        }
        self.particles = generated
    }

    var body: some View {
        TimelineView(.animation) { timeline in
            let elapsed = timeline.date.timeIntervalSince(startDate)
            Canvas { context, size in
                for particle in particles {
                    let progress = (particle.startYFraction + elapsed * particle.speed)
                    let wrappedY = (progress.truncatingRemainder(dividingBy: 1.15) + 1.15)
                        .truncatingRemainder(dividingBy: 1.15) - 0.1
                    let y = wrappedY * size.height
                    let sway = sin(elapsed * particle.swayFrequency + particle.phaseOffset) * particle.swayAmplitude
                    let x = particle.xFraction * size.width + sway

                    let rect = CGRect(
                        x: floor(x),
                        y: floor(y),
                        width: particle.size,
                        height: particle.size
                    )
                    context.fill(Path(rect), with: .color(particle.color))
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}
