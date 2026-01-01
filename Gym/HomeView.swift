// HomeView.swift
import SwiftUI
import UIKit

struct HomeView: View {
    @EnvironmentObject var store: GymStore

    private var weekProgress: Double {
        let mod = max(0, store.streakDays % 7)
        return Double(mod) / 7.0
    }

    private var nextMilestone: Int {
        let days = max(0, store.streakDays)
        return ((days / 7) + 1) * 7
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    header

                    streakCard

                    lastWorkoutCard
                }
                .padding(.horizontal)
                .padding(.vertical, 12)
            }
            .navigationTitle("Home")
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 6) {
                Text(greeting())
                    .font(.title2)
                    .bold()
                Text(Date.now, style: .date)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "flame.fill")
                .font(.system(size: 28))
                .foregroundStyle(.orange)
        }
    }

    private var streakCard: some View {
        Button {
            let g = UISelectionFeedbackGenerator()
            g.prepare()
            g.selectionChanged()
        } label: {
            HStack(spacing: 16) {
                ProgressRing(progress: weekProgress, lineWidth: 10, size: 64,
                             gradient: Gradient(colors: [.orange, .red]))
                    .accessibilityLabel("Weekly streak progress")
                    .accessibilityValue("\(Int(weekProgress * 100)) percent")
                    .overlay(
                        Text("\(store.streakDays % 7)/7")
                            .font(.caption2)
                            .bold()
                    )

                VStack(alignment: .leading, spacing: 4) {
                    Text("Current Streak")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("\(store.streakDays)")
                            .font(.title)
                            .bold()
                        Text("days")
                            .foregroundStyle(.secondary)
                    }
                    Text("Next milestone: \(nextMilestone) days")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding()
            .cardStyle()
            .accessibilityElement(children: .combine)
        }
        .buttonStyle(.plain)
    }

    private var lastWorkoutCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("Last Workout", systemImage: "dumbbell.fill")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
            }

            Text(store.lastWorkoutTitle ?? "No workouts yet")
                .font(.headline)
        }
        .padding()
        .cardStyle()
    }

    private func greeting() -> String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<22: return "Good evening"
        default: return "Welcome back"
        }
    }
}

private struct ProgressRing: View {
    var progress: Double // 0...1
    var lineWidth: CGFloat = 8
    var size: CGFloat = 48
    var gradient: Gradient = Gradient(colors: [.blue, .purple])

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.primary.opacity(0.1), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: CGFloat(min(max(progress, 0), 1)))
                .stroke(
                    AngularGradient(gradient: gradient, center: .center),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
        }
        .frame(width: size, height: size)
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: progress)
        .accessibilityHidden(true)
    }
}

private extension View {
    func cardStyle() -> some View {
        self
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
            )
    }
}

#Preview {
    let store = GymStore()
    store.streakDays = 12
    store.lastWorkoutTitle = "Upper Body Blast"
    return NavigationStack {
        HomeView()
            .environmentObject(store)
            .padding()
    }
}

