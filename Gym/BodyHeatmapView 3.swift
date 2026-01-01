import SwiftUI

struct AestheticBodyHeatmapView: View {
    var scores: [MuscleGroup: Int]
    var onTap: (MuscleGroup) -> Void

    // Fixed design size to keep proportions consistent
    private let designW: CGFloat = 220
    private let designH: CGFloat = 440

    var body: some View {
        GeometryReader { geo in
            let scale = min(geo.size.width / designW, geo.size.height / designH)
            let xOffset = (geo.size.width - designW * scale) / 2
            let yOffset = (geo.size.height - designH * scale) / 2

            ZStack {
                let w = designW
                let h = designH
                let cx = w / 2

                // Silhouette (refined proportions)
                Group {
                    // Head
                    Circle()
                        .fill(silhouetteFill)
                        .frame(width: h * 0.16, height: h * 0.16)
                        .position(x: cx, y: h * 0.10)

                    // Torso (slimmer)
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(silhouetteFill)
                        .frame(width: w * 0.46, height: h * 0.46)
                        .position(x: cx, y: h * 0.40)

                    // Arms (slender)
                    Capsule()
                        .fill(silhouetteFill)
                        .frame(width: w * 0.10, height: h * 0.34)
                        .position(x: cx - w * 0.33, y: h * 0.42)
                    Capsule()
                        .fill(silhouetteFill)
                        .frame(width: w * 0.10, height: h * 0.34)
                        .position(x: cx + w * 0.33, y: h * 0.42)

                    // Pelvis
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(silhouetteFill)
                        .frame(width: w * 0.34, height: h * 0.12)
                        .position(x: cx, y: h * 0.64)

                    // Legs (slimmer)
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(silhouetteFill)
                        .frame(width: w * 0.20, height: h * 0.30)
                        .position(x: cx - w * 0.10, y: h * 0.82)
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(silhouetteFill)
                        .frame(width: w * 0.20, height: h * 0.30)
                        .position(x: cx + w * 0.10, y: h * 0.82)
                }

                // FRONT MUSCLE REGIONS (adjusted positions)
                Group {
                    // Chest
                    regionRoundedRect(muscle: .chest,
                                      x: cx - w * 0.22, y: h * 0.18,
                                      width: w * 0.44, height: h * 0.11, radius: 12)

                    // Front delts (left/right)
                    regionCircle(muscle: .frontDelts, center: CGPoint(x: cx - w * 0.26, y: h * 0.20), diameter: h * 0.09)
                    regionCircle(muscle: .frontDelts, center: CGPoint(x: cx + w * 0.26, y: h * 0.20), diameter: h * 0.09)

                    // Side delts (left/right)
                    regionCapsule(muscle: .sideDelts, x: cx - w * 0.32, y: h * 0.24, width: w * 0.10, height: h * 0.08)
                    regionCapsule(muscle: .sideDelts, x: cx + w * 0.32, y: h * 0.24, width: w * 0.10, height: h * 0.08)

                    // Biceps (left/right)
                    regionCapsule(muscle: .biceps, x: cx - w * 0.34, y: h * 0.34, width: w * 0.12, height: h * 0.14)
                    regionCapsule(muscle: .biceps, x: cx + w * 0.34, y: h * 0.34, width: w * 0.12, height: h * 0.14)

                    // Triceps (approx front-side)
                    regionCapsule(muscle: .triceps, x: cx - w * 0.30, y: h * 0.40, width: w * 0.10, height: h * 0.12)
                    regionCapsule(muscle: .triceps, x: cx + w * 0.30, y: h * 0.40, width: w * 0.10, height: h * 0.12)

                    // Lats (front-side approximation)
                    regionRoundedRect(muscle: .lats, x: cx - w * 0.28, y: h * 0.30, width: w * 0.14, height: h * 0.16, radius: 10)
                    regionRoundedRect(muscle: .lats, x: cx + w * 0.14, y: h * 0.30, width: w * 0.14, height: h * 0.16, radius: 10)

                    // Abs (grid of 6)
                    ForEach(0..<3, id: \.self) { row in
                        HStack(spacing: w * 0.02) {
                            regionRoundedRect(muscle: .abs,
                                              x: cx - w * 0.10, y: h * (0.34 + 0.08 * CGFloat(row)),
                                              width: w * 0.14, height: h * 0.07, radius: 8)
                            regionRoundedRect(muscle: .abs,
                                              x: cx + w * 0.10 - w * 0.14, y: h * (0.34 + 0.08 * CGFloat(row)),
                                              width: w * 0.14, height: h * 0.07, radius: 8)
                        }
                    }

                    // Quads (left/right)
                    regionRoundedRect(muscle: .quads, x: cx - w * 0.12, y: h * 0.60, width: w * 0.20, height: h * 0.22, radius: 12)
                    regionRoundedRect(muscle: .quads, x: cx + w * 0.12 - w * 0.20, y: h * 0.60, width: w * 0.20, height: h * 0.22, radius: 12)

                    // Calves (left/right)
                    regionRoundedRect(muscle: .calves, x: cx - w * 0.12, y: h * 0.84, width: w * 0.16, height: h * 0.12, radius: 12)
                    regionRoundedRect(muscle: .calves, x: cx + w * 0.12 - w * 0.16, y: h * 0.84, width: w * 0.16, height: h * 0.12, radius: 12)
                }
            }
            .frame(width: designW, height: designH)
            .scaleEffect(scale, anchor: .topLeading)
            .offset(x: xOffset, y: yOffset)
        }
        .aspectRatio(designW / designH, contentMode: .fit)
    }

    private var silhouetteFill: LinearGradient {
        LinearGradient(colors: [Color.primary.opacity(0.08), Color.primary.opacity(0.03)],
                       startPoint: .top, endPoint: .bottom)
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
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )
                .shadow(color: color.opacity(0.25), radius: 6, x: 0, y: 2)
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
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )
                .shadow(color: color.opacity(0.25), radius: 6, x: 0, y: 2)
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
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )
                .shadow(color: color.opacity(0.25), radius: 6, x: 0, y: 2)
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
        // Smooth intensity mapping
        return Color(red: 1.0, green: 0.2 + 0.3 * (1 - t), blue: 0.2)
            .opacity(0.25 + 0.55 * t)
    }
}

#Preview {
    AestheticBodyHeatmapView(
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

