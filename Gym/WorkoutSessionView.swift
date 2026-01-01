// WorkoutSessionView.swift
import SwiftUI
import UIKit

private struct TimerState: Equatable {
    var seconds: Int
    var running: Bool
}

struct WorkoutSessionView: View {
    @EnvironmentObject var store: GymStore
    @Environment(\.dismiss) private var dismiss

    let title: String
    @State private var sets: [WorkoutSet]

    // Per-exercise timer state and timers
    @State private var timerStates: [String: TimerState] = [:]
    @State private var timers: [String: Timer] = [:]

    // Per-set rep range strings (e.g., "12-15")
    @State private var repRanges: [Int: String] = [:]

    // Session-level state
    @State private var sessionStart: Date = Date()
    @State private var sessionElapsed: Int = 0
    @State private var sessionTimer: Timer? = nil
    @State private var sessionRunning: Bool = true

    // Session notes and quick add exercise
    @State private var notes: String = ""
    @State private var showingAddExercise: Bool = false
    @State private var newExerciseName: String = ""
    @State private var newExerciseWeight: Double = 0
    @State private var newExerciseReps: Int = 10

    // Quick metrics
    private var totalSetsCount: Int { sets.count }
    private var exercisesCount: Int { Set(sets.map { $0.exercise }).count }
    private var totalVolume: Double { sets.reduce(0) { $0 + ($1.weight * Double($1.reps)) } }

    init(title: String, sets: [WorkoutSet]) {
        self.title = title
        _sets = State(initialValue: sets)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    statsChips

                    ForEach(grouped(), id: \.0) { exercise, indices in
                        exerciseSection(exercise: exercise, indices: indices)
                    }

                    notesCard

                    Button {
                        finish()
                    } label: {
                        Label("Finish Workout", systemImage: "checkmark.circle.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)
                }
                .padding()
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .background(Color.black)
        .preferredColorScheme(.dark)
        .safeAreaInset(edge: .bottom) {
            sessionToolbar
        }
        .onAppear {
            configureDefaults()
            startSessionTimer()
        }
        .onDisappear {
            stopAllTimers()
            stopSessionTimer()
        }
        .sheet(isPresented: $showingAddExercise) {
            NavigationStack {
                Form {
                    Section("Exercise") {
                        TextField("Name", text: $newExerciseName)
                    }
                    Section("Defaults") {
                        Stepper(value: $newExerciseReps, in: 1...50) {
                            HStack { Text("Reps") ; Spacer() ; Text("\(newExerciseReps)") }
                        }
                        HStack {
                            Text("Weight")
                            Spacer()
                            TextField("kg", value: $newExerciseWeight, format: .number)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 80)
                        }
                    }
                }
                .navigationTitle("Add Exercise")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showingAddExercise = false } }
                    ToolbarItem(placement: .confirmationAction) { Button("Add") { addExerciseFromSheet() } }
                }
            }
        }
    }

    // MARK: - Sections

    @ViewBuilder
    private func exerciseSection(exercise: String, indices: [Int]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 12) {
                Image(systemName: "figure.strengthtraining.traditional")
                    .font(.title2)
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                VStack(alignment: .leading, spacing: 2) {
                    Text(exercise)
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text(exerciseTip(exercise))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer()
            }

            // Rest timer row
            HStack(spacing: 12) {
                let state = timerStates[exercise] ?? TimerState(seconds: 120, running: false)
                Text("Rest Timer: \(formatTime(state.seconds))")
                    .foregroundStyle(.cyan)
                Spacer()
                Button(action: { toggleTimer(for: exercise) }) {
                    Label(state.running ? "Pause" : "Start", systemImage: state.running ? "pause.fill" : "play.fill")
                }
                .buttonStyle(.borderedProminent)
                .tint(state.running ? .orange : .blue)
            }

            // Sets table
            VStack(spacing: 0) {
                tableHeader()
                Divider().background(Color.white.opacity(0.1))
                ForEach(Array(indices.enumerated()), id: \.1) { row, idx in
                    SwipeToDeleteRow {
                        tableRow(row: row + 1, index: idx)
                    } onDelete: {
                        deleteSet(at: idx)
                    }
                    if row < indices.count - 1 {
                        Divider().background(Color.white.opacity(0.06))
                    }
                }
            }
            .background(Color.white.opacity(0.04))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            HStack {
                Spacer()
                Button {
                    addSet(for: exercise)
                } label: {
                    Label("Add Set", systemImage: "plus.circle.fill")
                        .font(.subheadline.bold())
                }
                .buttonStyle(.bordered)
                .tint(.accentColor)
                .accessibilityLabel("Add set to \(exercise)")
            }
        }
        .padding()
        .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func tableHeader() -> some View {
        HStack {
            Text("SET").foregroundStyle(.secondary).font(.caption).frame(width: 44, alignment: .leading)
            Text("LBS").foregroundStyle(.secondary).font(.caption).frame(maxWidth: .infinity, alignment: .leading)
            Text("REP RANGE").foregroundStyle(.secondary).font(.caption).frame(width: 120, alignment: .trailing)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }

    private func tableRow(row: Int, index: Int) -> some View {
        HStack(spacing: 8) {
            Text("\(row)")
                .foregroundStyle(.white)
                .frame(width: 44, alignment: .leading)

            // Weight
            TextField("0", value: $sets[index].weight, format: .number)
                .keyboardType(.decimalPad)
                .textFieldStyle(.plain)
                .padding(8)
                .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .foregroundStyle(.white)

            // Spacer between weight and reps
            Spacer(minLength: 8)

            // Rep range
            TextField("12-15", text: Binding(
                get: { repRanges[index] ?? defaultRepRange(for: sets[index]) },
                set: { repRanges[index] = $0 }
            ))
            .textInputAutocapitalization(.never)
            .disableAutocorrection(true)
            .keyboardType(.numbersAndPunctuation)
            .textFieldStyle(.plain)
            .padding(8)
            .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .foregroundStyle(.white)
            .frame(width: 120)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }

    // MARK: - Grouping & Defaults

    private func grouped() -> [(String, [Int])] {
        var map: [String: [Int]] = [:]
        var order: [String] = []
        for (i, s) in sets.enumerated() {
            if map[s.exercise] == nil { order.append(s.exercise) }
            map[s.exercise, default: []].append(i)
        }
        return order.map { ($0, map[$0] ?? []) }
    }

    private func configureDefaults() {
        // Initialize timers and rep ranges if missing
        for (exercise, _) in grouped() {
            if timerStates[exercise] == nil { timerStates[exercise] = TimerState(seconds: 120, running: false) }
        }
        if repRanges.isEmpty {
            for (i, s) in sets.enumerated() {
                repRanges[i] = defaultRepRange(for: s)
            }
        }
    }

    private func defaultRepRange(for set: WorkoutSet) -> String {
        // Use the target reps as a fixed range by default
        "\(set.reps)-\(set.reps)"
    }

    private func addSet(for exercise: String) {
        // Find last set for this exercise to copy defaults
        let existingIndices = sets.enumerated().filter { $0.element.exercise == exercise }.map { $0.offset }
        let newSet: WorkoutSet
        if let lastIndex = existingIndices.last {
            let last = sets[lastIndex]
            newSet = WorkoutSet(exercise: exercise, weight: last.weight, reps: last.reps)
        } else {
            newSet = WorkoutSet(exercise: exercise, weight: 0, reps: 10)
        }
        withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
            sets.append(newSet)
            let newIndex = sets.count - 1
            repRanges[newIndex] = defaultRepRange(for: newSet)
        }
        let g = UIImpactFeedbackGenerator(style: .light)
        g.prepare()
        g.impactOccurred()
    }

    private func deleteSet(at index: Int) {
        guard index >= 0 && index < sets.count else { return }
        withAnimation(.spring(response: 0.45, dampingFraction: 0.9)) {
            sets.remove(at: index)
            var newRanges: [Int: String] = [:]
            for (k, v) in repRanges {
                if k < index { newRanges[k] = v }
                else if k > index { newRanges[k - 1] = v }
            }
            repRanges = newRanges
        }
        let g = UIImpactFeedbackGenerator(style: .light)
        g.prepare()
        g.impactOccurred()
    }

    // MARK: - Session UI Extras

    private var statsChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                statChip(icon: "clock.fill", title: "Elapsed", value: formatClock(sessionElapsed))
                statChip(icon: "dumbbell.fill", title: "Exercises", value: "\(exercisesCount)")
                statChip(icon: "sum", title: "Sets", value: "\(totalSetsCount)")
                statChip(icon: "chart.bar.fill", title: "Volume", value: volumeString(totalVolume))
            }
            .padding(.horizontal, 2)
        }
    }

    private func statChip(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundStyle(.cyan)
                .font(.system(size: 13, weight: .semibold))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.caption2).foregroundStyle(.secondary)
                Text(value).font(.subheadline).bold()
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var notesCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Notes", systemImage: "square.and.pencil")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            TextEditor(text: $notes)
                .frame(minHeight: 80)
                .padding(8)
                .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .padding()
        .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var sessionToolbar: some View {
        HStack(spacing: 12) {
            Button {
                showingAddExercise = true
                let h = UIImpactFeedbackGenerator(style: .light)
                h.prepare()
                h.impactOccurred()
            } label: {
                Label("Add Exercise", systemImage: "plus.circle.fill")
                    .font(.subheadline.bold())
            }
            .buttonStyle(.borderedProminent)
            .tint(.blue)

            Spacer(minLength: 12)

            Button {
                toggleSessionTimer()
            } label: {
                Label(sessionRunning ? "Pause" : "Resume", systemImage: sessionRunning ? "pause.fill" : "play.fill")
                    .font(.subheadline.bold())
            }
            .buttonStyle(.bordered)
            .tint(sessionRunning ? .orange : .green)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(
            Capsule().stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .padding(.horizontal)
        .padding(.bottom, 6)
    }

    private func startSessionTimer() {
        stopSessionTimer()
        sessionStart = Date()
        sessionRunning = true
        sessionTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if sessionRunning { sessionElapsed += 1 }
        }
    }

    private func stopSessionTimer() {
        sessionTimer?.invalidate()
        sessionTimer = nil
    }

    private func toggleSessionTimer() {
        sessionRunning.toggle()
        let h = UISelectionFeedbackGenerator()
        h.prepare()
        h.selectionChanged()
    }

    private func addExerciseFromSheet() {
        let name = newExerciseName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        let new = WorkoutSet(exercise: name, weight: newExerciseWeight, reps: newExerciseReps)
        withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
            sets.append(new)
            repRanges[sets.count - 1] = defaultRepRange(for: new)
        }
        newExerciseName = ""
        newExerciseWeight = 0
        newExerciseReps = 10
        showingAddExercise = false
        let g = UINotificationFeedbackGenerator()
        g.prepare()
        g.notificationOccurred(.success)
    }

    private func formatClock(_ seconds: Int) -> String {
        let h = seconds / 3600
        let m = (seconds % 3600) / 60
        let s = seconds % 60
        if h > 0 { return String(format: "%d:%02d:%02d", h, m, s) }
        else { return String(format: "%02d:%02d", m, s) }
    }

    private func volumeString(_ v: Double) -> String {
        if v >= 1000 { return String(format: "%.1fk", v / 1000) }
        else { return String(format: "%.0f", v) }
    }

    // MARK: - Timer Control

    private func toggleTimer(for exercise: String) {
        let state = timerStates[exercise] ?? TimerState(seconds: 120, running: false)
        if state.running {
            stopTimer(for: exercise)
        } else {
            startTimer(for: exercise)
        }
    }

    private func startTimer(for exercise: String) {
        stopTimer(for: exercise)
        var state = timerStates[exercise] ?? TimerState(seconds: 120, running: false)
        state.running = true
        timerStates[exercise] = state
        var remaining = state.seconds
        let t = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { t in
            remaining -= 1
            if remaining <= 0 {
                t.invalidate()
                timers[exercise] = nil
                timerStates[exercise]?.running = false
                timerStates[exercise]?.seconds = 0
            } else {
                timerStates[exercise]?.seconds = remaining
            }
        }
        timers[exercise] = t
    }

    private func stopTimer(for exercise: String) {
        timers[exercise]?.invalidate()
        timers[exercise] = nil
        if var state = timerStates[exercise] {
            state.running = false
            timerStates[exercise] = state
        }
    }

    private func stopAllTimers() {
        timers.values.forEach { $0.invalidate() }
        timers.removeAll()
    }

    // MARK: - Finish & Helpers

    private func finish() {
        // Convert rep ranges back to a single reps target (use upper bound if available)
        let finalized: [WorkoutSet] = sets.enumerated().map { idx, s in
            let reps = parseRepRange(repRanges[idx] ?? defaultRepRange(for: s)) ?? s.reps
            return WorkoutSet(exercise: s.exercise, weight: s.weight, reps: reps)
        }
        store.logWorkout(title: title, sets: finalized)
        dismiss()
    }

    private func parseRepRange(_ text: String) -> Int? {
        // Accept formats like "12-15" or "10"; return upper bound
        let trimmed = text.replacingOccurrences(of: " ", with: "")
        if let dash = trimmed.firstIndex(of: "-") {
            let lo = Int(trimmed[..<dash])
            let hi = Int(trimmed[trimmed.index(after: dash)...])
            return hi ?? lo
        } else {
            return Int(trimmed)
        }
    }

    private func formatTime(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return "\(m)min \(s)s"
    }

    private func exerciseTip(_ name: String) -> String {
        switch name.lowercased() {
        case let n where n.contains("press"):
            return "Keep your abs engaged; lower under control."
        case let n where n.contains("squat"):
            return "Drive through mid-foot and keep chest up."
        case let n where n.contains("deadlift"):
            return "Brace your core and keep the bar close."
        case let n where n.contains("row"):
            return "Pull elbows back and squeeze shoulder blades."
        case let n where n.contains("curl"):
            return "Keep elbows pinned; control the eccentric."
        default:
            return "Maintain good form and smooth tempo."
        }
    }
}

private struct SwipeToDeleteRow<Content: View>: View {
    let content: () -> Content
    let onDelete: () -> Void

    var body: some View {
        content()
            .gesture(
                DragGesture(minimumDistance: 20, coordinateSpace: .local)
                    .onEnded { value in
                        // Trigger delete on a sufficiently strong left swipe with low vertical movement
                        if value.translation.width < -80 && abs(value.translation.height) < 40 {
                            onDelete()
                        }
                    }
            )
    }
}

#Preview {
    let store = GymStore()
    return WorkoutSessionView(title: "Push Day", sets: [
        WorkoutSet(exercise: "Shoulder Press (Dumbbell)", weight: 65, reps: 12),
        WorkoutSet(exercise: "Shoulder Press (Dumbbell)", weight: 125, reps: 12),
        WorkoutSet(exercise: "Shoulder Press (Dumbbell)", weight: 125, reps: 12),
        WorkoutSet(exercise: "Butterfly (Pec Deck)", weight: 115, reps: 15),
        WorkoutSet(exercise: "Butterfly (Pec Deck)", weight: 125, reps: 15),
        WorkoutSet(exercise: "Butterfly (Pec Deck)", weight: 130, reps: 15)
    ])
    .environmentObject(store)
}
