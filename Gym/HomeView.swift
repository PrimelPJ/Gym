// HomeView.swift
import SwiftUI
import UIKit

struct HomeView: View {
    @EnvironmentObject var store: GymStore

    @AppStorage("home.vibe") private var vibe: Int = 1 // 0=Chill, 1=Focused, 2=Beast

    private var weekProgress: Double {
        let mod = max(0, store.streakDays % 7)
        return Double(mod) / 7.0
    }

    private var nextMilestone: Int {
        let days = max(0, store.streakDays)
        return ((days / 7) + 1) * 7
    }

    // MARK: - Home-only delights (unique-ish)

    private var daySeed: Int {
        Calendar.current.ordinality(of: .day, in: .era, for: Date()) ?? 0
    }

    private var vibeTitle: String {
        switch vibe {
        case 0: return "Chill"
        case 2: return "Beast"
        default: return "Focused"
        }
    }

    private var dailyQuest: String {
        let chill = [
            "Do a 6‑minute mobility flow (hips + t‑spine).",
            "Take a 10‑minute walk right after you eat.",
            "Do 3×20 slow calf raises, full range.",
            "Finish your next set with a 20‑second deep breathing reset.",
            "Do 2×60s dead hang or scap hangs (scaled: towel holds)."
        ]
        let focused = [
            "Pick ONE lift today and add +1 rep across all sets.",
            "Hit a perfect-tempo set: 3 sec down, 1 sec pause, up fast.",
            "Do 5 minutes of warm‑up ‘ramp sets’ before your top set.",
            "Add a ‘quality finisher’: 2 rounds of 12–15 clean reps.",
            "Log one technical note after your workout (what felt best?)."
        ]
        let beast = [
            "Earn your shower: 100 total push‑ups (any split).",
            "Do a ‘density’ block: 8 minutes, alternate two moves.",
            "Finish with a carry: 6×20m farmer carry (heavy-ish).",
            "Try a ‘rep ladder’: 2‑4‑6‑8‑6‑4‑2 for one exercise.",
            "Do 3×(30s hard + 60s easy) on any cardio machine."
        ]

        let pools = [chill, focused, beast]
        let pool = pools[min(max(vibe, 0), 2)]
        let idx = abs(daySeed + (vibe * 17)) % pool.count
        return pool[idx]
    }

    private var dailyCue: String {
        let cues = [
            "Cue: ribs down, breathe into your back.",
            "Cue: slow is smooth — own the eccentric.",
            "Cue: stack joints (wrist–elbow–shoulder) and keep tension.",
            "Cue: brace first, then move.",
            "Cue: aim for identical reps — no ‘ugly last rep’ today."
        ]
        let idx = abs(daySeed * 7 + 3) % cues.count
        return cues[idx]
    }

    private var consistency14: Int {
        let cal = Calendar.current
        let start = cal.date(byAdding: .day, value: -13, to: cal.startOfDay(for: Date())) ?? Date()
        let days = store.workouts
            .filter { $0.date >= start }
            .map { cal.startOfDay(for: $0.date) }
        let unique = Set(days).count
        let pct = Int((Double(unique) / 14.0) * 100.0)
        return min(max(pct, 0), 100)
    }

    private var bestWeekday: String? {
        guard !store.workouts.isEmpty else { return nil }
        let cal = Calendar.current
        var counts: [Int: Int] = [:]
        for w in store.workouts {
            let d = cal.component(.weekday, from: w.date)
            counts[d, default: 0] += 1
        }
        guard let best = counts.max(by: { $0.value < $1.value })?.key else { return nil }
        let symbols = cal.weekdaySymbols
        let idx = best - 1
        if idx >= 0 && idx < symbols.count { return symbols[idx] }
        return nil
    }

    private var mostCommonTimeBand: String? {
        guard !store.workouts.isEmpty else { return nil }
        let cal = Calendar.current
        var counts: [String: Int] = [:]
        for w in store.workouts {
            let h = cal.component(.hour, from: w.date)
            let band: String
            switch h {
            case 5..<12: band = "Morning"
            case 12..<17: band = "Afternoon"
            case 17..<22: band = "Evening"
            default: band = "Night"
            }
            counts[band, default: 0] += 1
        }
        return counts.max(by: { $0.value < $1.value })?.key
    }

    private var timeCapsuleWorkout: Workout? {
        guard !store.workouts.isEmpty else { return nil }
        let cal = Calendar.current
        let todayWeekday = cal.component(.weekday, from: Date())
        let target = cal.date(byAdding: .day, value: -28, to: Date()) ?? Date()

        let sameWeekday = store.workouts.filter { cal.component(.weekday, from: $0.date) == todayWeekday }
        if let pick = sameWeekday.min(by: { abs($0.date.timeIntervalSince(target)) < abs($1.date.timeIntervalSince(target)) }) {
            return pick
        }

        return store.workouts.min(by: { abs($0.date.timeIntervalSince(target)) < abs($1.date.timeIntervalSince(target)) })
    }

    private func workoutVolume(_ w: Workout) -> Double {
        w.sets.reduce(0) { $0 + ($1.weight * Double($1.reps)) }
    }

    private func volumeString(_ v: Double) -> String {
        if v >= 1000 {
            return String(format: "%.1fk", v / 1000)
        } else {
            return String(format: "%.0f", v)
        }
    }

    private func copyToClipboard(_ text: String) {
        UIPasteboard.general.string = text
        let g = UINotificationFeedbackGenerator()
        g.prepare()
        g.notificationOccurred(.success)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    header

                    streakCard

                    dailyQuestCard

                    consistencyCompassCard

                    timeCapsuleCard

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

    // MARK: - New Home cards

    private var dailyQuestCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Daily Micro‑Quest", systemImage: "sparkles")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Button {
                    copyToClipboard("\(dailyQuest)\n\n\(dailyCue)")
                } label: {
                    Image(systemName: "doc.on.doc")
                        .font(.subheadline)
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
                .accessibilityLabel("Copy quest")
            }

            Picker("Vibe", selection: $vibe) {
                Text("Chill").tag(0)
                Text("Focused").tag(1)
                Text("Beast").tag(2)
            }
            .pickerStyle(.segmented)

            Text(dailyQuest)
                .font(.headline)

            Text(dailyCue)
                .font(.footnote)
                .foregroundStyle(.secondary)

            Text("Home-only: quick quests + cues that change daily (and match your vibe).")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .cardStyle()
    }

    private var consistencyCompassCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Consistency Compass", systemImage: "location.north.line")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("14 days")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack(alignment: .firstTextBaseline) {
                Text("\(consistency14)%")
                    .font(.title2)
                    .bold()
                Text("days trained")
                    .foregroundStyle(.secondary)
                Spacer()
            }

            ProgressView(value: Double(consistency14), total: 100)

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Best day")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(bestWeekday ?? "—")
                        .font(.headline)
                }
                Spacer()
                VStack(alignment: .leading, spacing: 4) {
                    Text("Most common time")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(mostCommonTimeBand ?? "—")
                        .font(.headline)
                }
            }

            Text("It learns your rhythm — aim to protect your ‘best day’ each week.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .cardStyle()
    }

    private var timeCapsuleCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Time Capsule", systemImage: "clock.arrow.2.circlepath")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("~4 weeks")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if let w = timeCapsuleWorkout {
                Text(w.title)
                    .font(.headline)

                HStack(spacing: 6) {
                    Text(w.date, style: .date)
                    Text("•")
                    Text("Vol: \(volumeString(workoutVolume(w)))")
                }
                .font(.caption)
                .foregroundStyle(.secondary)

                Text("Compare today against the ‘you’ from a month ago.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Text("Log a few sessions and this will surface a throwback workout.")
                    .font(.headline)
                Text("It’ll show you what you did around the same time last month.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .cardStyle()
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
    let now = Date()
    let cal = Calendar.current
    store.workouts = [
        Workout(date: now, title: "Upper Body Blast", sets: [
            WorkoutSet(exercise: "Bench Press", weight: 60, reps: 8),
            WorkoutSet(exercise: "Row", weight: 50, reps: 10)
        ]),
        Workout(date: cal.date(byAdding: .day, value: -7, to: now)!, title: "Leg Day", sets: [
            WorkoutSet(exercise: "Squat", weight: 80, reps: 6),
            WorkoutSet(exercise: "RDL", weight: 70, reps: 8)
        ]),
        Workout(date: cal.date(byAdding: .day, value: -28, to: now)!, title: "Throwback Session", sets: [
            WorkoutSet(exercise: "Deadlift", weight: 100, reps: 5)
        ])
    ]
    return NavigationStack {
        HomeView()
            .environmentObject(store)
            .padding()
    }
}
