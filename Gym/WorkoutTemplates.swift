// WorkoutTemplates.swift
import Foundation

enum WorkoutTemplate: String, CaseIterable, Identifiable {
    case push
    case pull
    case legs

    var id: String { rawValue }

    var title: String {
        switch self {
        case .push: return "Push Day"
        case .pull: return "Pull Day"
        case .legs: return "Leg Day"
        }
    }

    var sets: [WorkoutSet] {
        switch self {
        case .push:
            return [
                WorkoutSet(exercise: "Bench Press", weight: 60, reps: 8),
                WorkoutSet(exercise: "Overhead Press", weight: 40, reps: 10),
                WorkoutSet(exercise: "Incline DB Press", weight: 20, reps: 12),
                WorkoutSet(exercise: "Triceps Pushdown", weight: 25, reps: 12)
            ]
        case .pull:
            return [
                WorkoutSet(exercise: "Deadlift", weight: 100, reps: 5),
                WorkoutSet(exercise: "Barbell Row", weight: 60, reps: 8),
                WorkoutSet(exercise: "Lat Pulldown", weight: 45, reps: 10),
                WorkoutSet(exercise: "Biceps Curl", weight: 15, reps: 12)
            ]
        case .legs:
            return [
                WorkoutSet(exercise: "Squat", weight: 80, reps: 6),
                WorkoutSet(exercise: "Leg Press", weight: 140, reps: 10),
                WorkoutSet(exercise: "Romanian Deadlift", weight: 60, reps: 8),
                WorkoutSet(exercise: "Calf Raise", weight: 40, reps: 15)
            ]
        }
    }
}
