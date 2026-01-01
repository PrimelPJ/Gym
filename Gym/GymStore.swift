// GymStore.swift
import SwiftUI
import Combine

final class GymStore: ObservableObject {
    @Published var streakDays: Int = 0
    @Published var lastWorkoutTitle: String? = nil
    @Published var workouts: [Workout] = []

    init() {}

    func resetAll() {
        streakDays = 0
        lastWorkoutTitle = nil
        workouts = []
    }

    func logQuickWorkout() {
        streakDays += 1
        let title = "Quick Session"
        let sets = [
            WorkoutSet(exercise: "Bench Press", weight: 50, reps: 10),
            WorkoutSet(exercise: "Squat", weight: 60, reps: 10),
            WorkoutSet(exercise: "Row", weight: 40, reps: 12)
        ]
        let workout = Workout(title: title, sets: sets)
        workouts.append(workout)
        lastWorkoutTitle = title
    }

    func workouts(on date: Date) -> [Workout] {
        workouts.filter { Calendar.current.isDate($0.date, inSameDayAs: date) }
    }

    func totalSets(on date: Date) -> Int {
        workouts(on: date).reduce(0) { $0 + $1.sets.count }
    }

    func totalVolume(on date: Date) -> Double {
        workouts(on: date).reduce(0) { total, workout in
            total + workout.sets.reduce(0) { $0 + ($1.weight * Double($1.reps)) }
        }
    }

    func logTemplate(_ template: WorkoutTemplate) {
        streakDays += 1
        let workout = Workout(title: template.title, sets: template.sets)
        workouts.append(workout)
        lastWorkoutTitle = template.title
    }
    
    func logWorkout(title: String, sets: [WorkoutSet]) {
        streakDays += 1
        let workout = Workout(title: title, sets: sets)
        workouts.append(workout)
        lastWorkoutTitle = title
    }
}
