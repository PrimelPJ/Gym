import Foundation

struct WorkoutSet: Codable, Hashable {
    var exercise: String
    var weight: Double
    var reps: Int
}

struct Workout: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var date: Date = Date()
    var title: String
    var sets: [WorkoutSet]
}

extension Workout {
    func setsSummary() -> String {
        let grouped = Dictionary(grouping: sets, by: { $0.exercise })
        let parts = grouped
            .map { "\($0.key) \($0.value.count) sets" }
            .sorted()
        return parts.joined(separator: " • ")
    }
}
