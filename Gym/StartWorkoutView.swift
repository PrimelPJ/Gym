// StartWorkoutView.swift
import SwiftUI
import UIKit

struct StartWorkoutView: View {
    @EnvironmentObject var store: GymStore
    @Environment(\.dismiss) private var dismiss

    @State private var title: String
    @State private var entries: [WorkoutSetEntry]

    init(title: String, sets: [WorkoutSet]) {
        _title = State(initialValue: title)
        if sets.isEmpty {
            // Provide a starter row
            _entries = State(initialValue: [WorkoutSetEntry(exercise: "Exercise", weight: 20, reps: 10)])
        } else {
            _entries = State(initialValue: sets.map { WorkoutSetEntry(exercise: $0.exercise, weight: $0.weight, reps: $0.reps) })
        }
    }

    var body: some View {
        Form {
            Section("Details") {
                TextField("Title", text: $title)
                    .textInputAutocapitalization(.words)
            }

            Section("Exercises & Sets") {
                ForEach($entries) { $entry in
                    VStack(alignment: .leading, spacing: 8) {
                        TextField("Exercise", text: $entry.exercise)
                        HStack {
                            Stepper(value: $entry.reps, in: 1...50) {
                                HStack {
                                    Text("Reps")
                                    Spacer()
                                    Text("\(entry.reps)")
                                        .foregroundStyle(.secondary)
                                }
                            }
                            Spacer().frame(width: 16)
                            HStack {
                                Text("Weight")
                                Spacer()
                                TextField("kg", value: $entry.weight, format: .number)
                                    .keyboardType(.decimalPad)
                                    .multilineTextAlignment(.trailing)
                                    .frame(width: 70)
                            }
                        }
                    }
                }
                .onDelete(perform: delete)

                Button {
                    let g = UISelectionFeedbackGenerator()
                    g.prepare()
                    g.selectionChanged()
                    entries.append(WorkoutSetEntry(exercise: "Exercise", weight: 20, reps: 10))
                } label: {
                    Label("Add Set", systemImage: "plus.circle.fill")
                }
            }

            Section {
                Button(role: .none) {
                    let g = UINotificationFeedbackGenerator()
                    g.prepare()
                    g.notificationOccurred(.success)
                    let sets = entries.map { WorkoutSet(exercise: $0.exercise, weight: $0.weight, reps: $0.reps) }
                    store.logWorkout(title: title.isEmpty ? "Workout" : title, sets: sets)
                    dismiss()
                } label: {
                    Label("Save Workout", systemImage: "checkmark.circle.fill")
                }
            }
        }
        .navigationTitle("Start Workout")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func delete(at offsets: IndexSet) {
        entries.remove(atOffsets: offsets)
    }
}

struct WorkoutSetEntry: Identifiable, Hashable {
    var id = UUID()
    var exercise: String
    var weight: Double
    var reps: Int
}

#Preview {
    let store = GymStore()
    return NavigationStack {
        StartWorkoutView(title: "Push Day", sets: [
            WorkoutSet(exercise: "Bench Press", weight: 60, reps: 8),
            WorkoutSet(exercise: "Overhead Press", weight: 40, reps: 10)
        ])
        .environmentObject(store)
    }
}

