import SwiftUI

struct BodyHeatmapView: View {
    var scores: [MuscleGroup: Int]
    var onTap: (MuscleGroup) -> Void

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let cx = w / 2

            ZStack {
                // Silhouette (very simplified)
                Group {
                    // Head
                    Circle()
                        .fill(Color.primary.opacity(0.06))
                        .frame(width: h * 0.18, height: h * 0.18)
                        .position(x: cx, y: h * 0.12)

                    // Torso
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(Color.primary.opacity(0.06))
                        .frame(width: w * 0.52, height: h * 0.46)
                        .position(x: cx, y: h * 0.45)

                    // Arms
                    Capsule()
                        .fill(Color.primary.opacity(0.06))
                        .frame(width: w * 0.12, height: h * 0.36)
                        .position(x: cx - w * 0.36, y: h * 0.46)
                    Capsule()
                        .fill(Color.primary.opacity(0.06))
                        .frame(width: w * 0.12, height: h * 0.36)
                        .position(x: cx + w * 0.36, y: h * 0.46)

                    // Legs
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.primary.opacity(0.06))
                        .frame(width: w * 0.22, height: h * 0.34)
                        .position(x: cx - w * 0.11, y: h * 0.82)
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.primary.opacity(0.06))
                        .frame(width: w * 0.22, height: h * 0.34)
                        .position(x: cx + w * 0.11, y: h * 0.82)
                }

                // FRONT MUSCLE REGIONS
                Group {
                    // Chest
                    regionRoundedRect(muscle: .chest,
                                      x: cx - w * 0.26, y: h * 0.24,
                                      width: w * 0.52, height: h * 0.12, radius: 12)

                    // Front delts (left/right)
                    regionCircle(muscle: .frontDelts, center: CGPoint(x: cx - w * 0.30, y: h * 0.26), diameter: h * 0.10)
                    regionCircle(muscle: .frontDelts, center: CGPoint(x: cx + w * 0.30, y: h * 0.26), diameter: h * 0.10)

                    // Side delts (left/right)
                    regionCapsule(muscle: .sideDelts, x: cx - w * 0.36, y: h * 0.28, width: w * 0.10, height: h * 0.08)
                    regionCapsule(muscle: .sideDelts, x: cx + w * 0.36, y: h * 0.28, width: w * 0.10, height: h * 0.08)

                    // Biceps (left/right)
                    regionCapsule(muscle: .biceps, x: cx - w * 0.38, y: h * 0.40, width: w * 0.12, height: h * 0.16)
                    regionCapsule(muscle: .biceps, x: cx + w * 0.38, y: h * 0.40, width: w * 0.12, height: h * 0.16)

                    // Triceps (approx front-side)
                    regionCapsule(muscle: .triceps, x: cx - w * 0.34, y: h * 0.46, width: w * 0.10, height: h * 0.14)
                    regionCapsule(muscle: .triceps, x: cx + w * 0.34, y: h * 0.46, width: w * 0.10, height: h * 0.14)

                    // Lats (front-side approximation)
                    regionRoundedRect(muscle: .lats, x: cx - w * 0.30, y: h * 0.38, width: w * 0.14, height: h * 0.18, radius: 10)
                    regionRoundedRect(muscle: .lats, x: cx + w * 0.16, y: h * 0.38, width: w * 0.14, height: h * 0.18, radius: 10)

                    // Abs (grid of 6)
                    ForEach(0..<3, id: \.self) { row in
                        HStack(spacing: w * 0.02) {
                            regionRoundedRect(muscle: .abs,
                                              x: cx - w * 0.09, y: h * (0.38 + 0.08 * CGFloat(row)),
                                              width: w * 0.14, height: h * 0.07, radius: 8)
                            regionRoundedRect(muscle: .abs,
                                              x: cx + w * 0.09 - w * 0.14, y: h * (0.38 + 0.08 * CGFloat(row)),
                                              width: w * 0.14, height: h * 0.07, radius: 8)
                        }
                    }

                    // Quads (left/right)
                    regionRoundedRect(muscle: .quads, x: cx - w * 0.13, y: h * 0.68, width: w * 0.20, height: h * 0.24, radius: 12)
                    regionRoundedRect(muscle: .quads, x: cx + w * 0.13 - w * 0.20, y: h * 0.68, width: w * 0.20, height: h * 0.24, radius: 12)

                    // Calves (left/right)
                    regionRoundedRect(muscle: .calves, x: cx - w * 0.13, y: h * 0.90, width: w * 0.16, height: h * 0.14, radius: 12)
                    regionRoundedRect(muscle: .calves, x: cx + w * 0.13 - w * 0.16, y: h * 0.90, width: w * 0.16, height: h * 0.14, radius: 12)
                }
            }
            .frame(width: w, height: h)
        }
    }

    // MARK: - Region Helpers

    private func regionRoundedRect(muscle: MuscleGroup, x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat, radius: CGFloat) -> some View {
        let color = heatColor(for: muscle)
        return Button {
            onTap(muscle)
        } label: {
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(color)
                .overlay(
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .stroke(Color.primary.opacity(0.15), lineWidth: 1)
                )
                .frame(width: width, height: height)
        }
        .buttonStyle(.plain)
        .position(x: x + width / 2, y: y + height / 2)
        .accessibilityLabel(Text(muscle.displayName))
    }

    private func regionCapsule(muscle: MuscleGroup, x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat) -> some View {
        let color = heatColor(for: muscle)
        return Button {
            onTap(muscle)
        } label: {
            Capsule()
                .fill(color)
                .overlay(
                    Capsule()
                        .stroke(Color.primary.opacity(0.15), lineWidth: 1)
                )
                .frame(width: width, height: height)
        }
        .buttonStyle(.plain)
        .position(x: x, y: y)
        .accessibilityLabel(Text(muscle.displayName))
    }

    private func regionCircle(muscle: MuscleGroup, center: CGPoint, diameter: CGFloat) -> some View {
        let color = heatColor(for: muscle)
        return Button {
            onTap(muscle)
        } label: {
            Circle()
                .fill(color)
                .overlay(
                    Circle()
                        .stroke(Color.primary.opacity(0.15), lineWidth: 1)
                )
                .frame(width: diameter, height: diameter)
        }
        .buttonStyle(.plain)
        .position(center)
        .accessibilityLabel(Text(muscle.displayName))
    }

    private func heatColor(for muscle: MuscleGroup) -> Color {
        let s = max(0, min(10, scores[muscle] ?? 0))
        let t = Double(s) / 10.0
        if s == 0 { return Color.primary.opacity(0.08) }
        // Red with intensity mapped to opacity
        return Color.red.opacity(0.20 + 0.65 * t)
    }
}

#Preview {
    BodyHeatmapView(
        scores: [
            .chest: 8,
            .frontDelts: 6,
            .sideDelts: 4,
            .biceps: 7,
            .triceps: 3,
            .lats: 5,
            .abs: 9,
            .quads: 6,
            .calves: 4
        ],
        onTap: { _ in }
    )
    .frame(height: 260)
    .padding()
}
