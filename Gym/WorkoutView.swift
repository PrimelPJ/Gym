// WorkoutView.swift
// Build bump
import SwiftUI
import UIKit

struct WorkoutView: View {
    @EnvironmentObject var store: GymStore
    @State private var selectedDate: Date = Date()
    @State private var showingAddSheet = false
    @State private var sessionConfig: SessionConfig? = nil

    // Home-style extras (do not change existing features)
    @State private var reflectionMood: Int = 1 // 0=Easy, 1=Good, 2=Hard
    @State private var reflectionNote: String = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header

                    metricsRow

                    liftSpotlightCard

                    quickToolsCard

                    reflectionCard

                    if store.workouts(on: selectedDate).isEmpty {
                        emptyState
                    } else {
                        workoutList
                    }
                }
                .padding()
            }
            .navigationTitle("Workout")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        let g = UIImpactFeedbackGenerator(style: .light)
                        g.prepare()
                        g.impactOccurred()
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddWorkoutSheet(onPickTemplate: { template in
                    sessionConfig = SessionConfig(title: template.title, sets: template.sets)
                }, onStartQuick: {
                    let sets = [
                        WorkoutSet(exercise: "Bench Press", weight: 50, reps: 10),
                        WorkoutSet(exercise: "Squat", weight: 60, reps: 10),
                        WorkoutSet(exercise: "Row", weight: 40, reps: 12)
                    ]
                    sessionConfig = SessionConfig(title: "Quick Session", sets: sets)
                })
                .environmentObject(store)
                .presentationDetents([.medium, .large])
            }
            .fullScreenCover(item: $sessionConfig) { config in
                WorkoutSessionView(title: config.title, sets: config.sets)
                    .environmentObject(store)
            }
            .onAppear {
                loadReflection(for: selectedDate)
            }
            .onChange(of: selectedDate) { _ in
                loadReflection(for: selectedDate)
            }
        }
    }

    // MARK: - Sections

    private var header: some View {
        HStack(spacing: 12) {
            Button {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                    selectedDate = Calendar.current.date(byAdding: .day, value: -1, to: selectedDate) ?? selectedDate
                }
                let g = UISelectionFeedbackGenerator()
                g.prepare()
                g.selectionChanged()
            } label: {
                Image(systemName: "chevron.left")
            }

            Spacer(minLength: 0)

            HStack(spacing: 8) {
                Image(systemName: "calendar")
                Text(selectedDate, format: .dateTime.month(.abbreviated).day().weekday(.abbreviated))
                    .font(.subheadline.weight(.semibold))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(.thinMaterial, in: Capsule())
            .overlay(
                Capsule().strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
            )
            .accessibilityLabel("Selected date")

            Spacer(minLength: 0)

            Button {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                    selectedDate = Calendar.current.date(byAdding: .day, value: 1, to: selectedDate) ?? selectedDate
                }
                let g = UISelectionFeedbackGenerator()
                g.prepare()
                g.selectionChanged()
            } label: {
                Image(systemName: "chevron.right")
            }
        }
    }

    private var metricsRow: some View {
        HStack(spacing: 12) {
            MetricCard(title: "Sessions", value: "\(store.workouts(on: selectedDate).count)", color: .blue)
            MetricCard(title: "Sets", value: "\(store.totalSets(on: selectedDate))", color: .orange)
            MetricCard(title: "Volume", value: volumeString(store.totalVolume(on: selectedDate)), color: .purple)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "dumbbell")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
            Text("No workouts yet")
                .font(.headline)
            Text("Tap the + to log a quick session.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var workoutList: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(store.workouts(on: selectedDate)) { workout in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(workout.title)
                            .font(.headline)
                        Spacer()
                        Text(workout.date, style: .time)
                            .foregroundStyle(.secondary)
                            .font(.caption)
                    }
                    Text(workout.setsSummary())
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding()
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
    }

    // MARK: - Workout page extras (additive)

    private var dayWorkouts: [Workout] {
        store.workouts(on: selectedDate)
    }

    private var daySets: [WorkoutSet] {
        dayWorkouts.flatMap { $0.sets }
    }

    private var dayTopSet: WorkoutSet? {
        daySets.max(by: { ($0.weight * Double($0.reps)) < ($1.weight * Double($1.reps)) })
    }

    private var dayTopSetVolume: Double {
        guard let s = dayTopSet else { return 0 }
        return s.weight * Double(s.reps)
    }

    private var previousBestForTopExercise: Double? {
        guard let top = dayTopSet else { return nil }
        let cal = Calendar.current
        let cutoff = cal.startOfDay(for: selectedDate)
        let prevSets = store.workouts
            .filter { $0.date < cutoff }
            .flatMap { $0.sets }
            .filter { $0.exercise == top.exercise }
        guard !prevSets.isEmpty else { return nil }
        return prevSets.map { $0.weight * Double($0.reps) }.max()
    }

    private var liftSpotlightCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Lift Spotlight", systemImage: "star.circle.fill")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("today")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if let top = dayTopSet {
                Text(top.exercise)
                    .font(.headline)

                HStack(spacing: 8) {
                    Text(String(format: "%.0f", top.weight))
                        .font(.title3)
                        .bold()
                    Text("×")
                        .foregroundStyle(.secondary)
                    Text("\(top.reps)")
                        .font(.title3)
                        .bold()
                    Spacer()
                    Text("Vol \(volumeString(dayTopSetVolume))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if let prev = previousBestForTopExercise {
                    let delta = dayTopSetVolume - prev
                    let pct = prev > 0 ? (delta / prev) * 100.0 : 0
                    let sign = delta >= 0 ? "+" : ""
                    Text("vs last best: \(sign)\(String(format: "%.1f", pct))%")
                        .font(.caption)
                        .foregroundStyle(delta >= 0 ? .green : .secondary)
                } else {
                    Text("First time logged for this exercise — nice.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Text("Home-style insight: surfaces your best set and compares it to your history.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Text("Log a session to unlock your daily Lift Spotlight.")
                    .font(.headline)
                Text("It’ll automatically highlight your strongest set of the day.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
        )
    }

    private var quickToolsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Quick Tools", systemImage: "wand.and.stars")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Button {
                    copyToClipboard(quickToolsCopyText())
                } label: {
                    Image(systemName: "doc.on.doc")
                        .font(.subheadline)
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
                .accessibilityLabel("Copy quick tools")
            }

            if let top = dayTopSet {
                Text("Warm-up ramp for \(top.exercise)")
                    .font(.headline)

                let ramps = rampPlan(for: top.weight)
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(ramps.indices, id: \.self) { i in
                        Text("• \(ramps[i])")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }

                Text("One-tap copy so you can paste this into notes/messages.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Text("Log a session to get an auto warm-up plan.")
                    .font(.headline)
                Text("It uses today’s top set to generate ramp sets.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
        )
    }

    private var reflectionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("2‑Second Reflection", systemImage: "quote.bubble")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Button {
                    saveReflection(for: selectedDate)
                } label: {
                    Label("Save", systemImage: "checkmark")
                        .font(.caption)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }

            Picker("How did it feel?", selection: $reflectionMood) {
                Text("Easy").tag(0)
                Text("Good").tag(1)
                Text("Hard").tag(2)
            }
            .pickerStyle(.segmented)

            TextField("One note (e.g., ‘great pump’, ‘form felt off’, ‘slept 4h’)…", text: $reflectionNote, axis: .vertical)
                .lineLimit(3, reservesSpace: true)
                .textInputAutocapitalization(.sentences)
                .autocorrectionDisabled(false)
                .padding(10)
                .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            Text("This builds a personal training journal without extra screens.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
        )
    }

    // MARK: - Helpers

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

    private func dateKey(_ date: Date) -> String {
        let cal = Calendar.current
        let comps = cal.dateComponents([.year, .month, .day], from: date)
        let y = comps.year ?? 0
        let m = comps.month ?? 0
        let d = comps.day ?? 0
        return String(format: "%04d-%02d-%02d", y, m, d)
    }

    private func moodKey(for date: Date) -> String {
        "workout.mood.\(dateKey(date))"
    }

    private func noteKey(for date: Date) -> String {
        "workout.note.\(dateKey(date))"
    }

    private func loadReflection(for date: Date) {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: moodKey(for: date)) == nil {
            reflectionMood = 1
        } else {
            reflectionMood = defaults.integer(forKey: moodKey(for: date))
        }
        reflectionNote = defaults.string(forKey: noteKey(for: date)) ?? ""
    }

    private func saveReflection(for date: Date) {
        let defaults = UserDefaults.standard
        defaults.set(reflectionMood, forKey: moodKey(for: date))
        defaults.set(reflectionNote.trimmingCharacters(in: .whitespacesAndNewlines), forKey: noteKey(for: date))
        let g = UINotificationFeedbackGenerator()
        g.prepare()
        g.notificationOccurred(.success)
    }

    private func roundToNearest(_ value: Double, step: Double) -> Double {
        guard step > 0 else { return value }
        return (value / step).rounded() * step
    }

    private func rampPlan(for topWeight: Double) -> [String] {
        // Lightweight, safe default ramp. Uses top set weight as reference.
        let step = 2.5
        let w1 = roundToNearest(max(0, topWeight * 0.40), step: step)
        let w2 = roundToNearest(max(0, topWeight * 0.60), step: step)
        let w3 = roundToNearest(max(0, topWeight * 0.75), step: step)
        let w4 = roundToNearest(max(0, topWeight * 0.85), step: step)
        return [
            "\(Int(w1)) × 8 (easy warm-up)",
            "\(Int(w2)) × 5 (groove)",
            "\(Int(w3)) × 3 (prime)",
            "\(Int(w4)) × 1 (ready)",
            "Then your working sets"
        ]
    }

    private func quickToolsCopyText() -> String {
        if let top = dayTopSet {
            let ramps = rampPlan(for: top.weight).joined(separator: "\n")
            return "Warm-up ramp for \(top.exercise):\n\(ramps)"
        } else {
            return "Quick Tools: Log a session to generate an auto warm-up ramp plan."
        }
    }
}

private struct MetricCard: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.headline)
                .bold()
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

// MARK: - Add Sheet

private struct AddWorkoutSheet: View {
    @EnvironmentObject var store: GymStore
    @Environment(\.dismiss) private var dismiss
    let onPickTemplate: (WorkoutTemplate) -> Void
    let onStartQuick: () -> Void

    var body: some View {
        NavigationStack {
            List {
                Section("Templates") {
                    ForEach(WorkoutTemplate.allCases) { template in
                        Button {
                            let g = UISelectionFeedbackGenerator()
                            g.prepare()
                            g.selectionChanged()
                            onPickTemplate(template)
                            dismiss()
                        } label: {
                            HStack {
                                Image(systemName: icon(for: template))
                                    .foregroundStyle(color(for: template))
                                Text(template.title)
                                Spacer()
                            }
                        }
                    }
                }

                Section {
                    Button {
                        let g = UIImpactFeedbackGenerator(style: .medium)
                        g.prepare()
                        g.impactOccurred()
                        onStartQuick()
                        dismiss()
                    } label: {
                        Label("Quick Session (Start Now)", systemImage: "bolt.fill")
                    }
                }
            }
            .navigationTitle("Add Workout")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func icon(for template: WorkoutTemplate) -> String {
        switch template {
        case .push: return "arrow.up.forward.circle.fill"
        case .pull: return "arrow.down.backward.circle.fill"
        case .legs: return "figure.run.circle.fill"
        }
    }

    private func color(for template: WorkoutTemplate) -> Color {
        switch template {
        case .push: return .orange
        case .pull: return .blue
        case .legs: return .green
        }
    }
}

private struct SessionConfig: Identifiable {
    var id = UUID()
    let title: String
    let sets: [WorkoutSet]
}

#Preview {
    let store = GymStore()
    return WorkoutView()
        .environmentObject(store)
}
