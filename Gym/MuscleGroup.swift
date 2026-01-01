import Foundation

enum MuscleGroup: String, CaseIterable, Identifiable {
    case chest
    case frontDelts
    case sideDelts
    case rearDelts
    case biceps
    case triceps
    case lats
    case upperBack
    case lowerBack
    case quads
    case hamstrings
    case calves
    case glutes
    case abs

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .frontDelts: return "Front Delts"
        case .sideDelts: return "Side Delts"
        case .rearDelts: return "Rear Delts"
        case .upperBack: return "Upper Back"
        case .lowerBack: return "Lower Back"
        default: return rawValue.capitalized
        }
    }
    
    var exercises: [String] {
        switch self {
        case .chest:
            return ["Bench Press", "Incline Bench Press", "Chest Fly", "Push-Up", "Dips"]
        case .frontDelts:
            return ["Overhead Press", "Front Raise", "Arnold Press"]
        case .sideDelts:
            return ["Lateral Raise", "Upright Row", "Machine Lateral Raise"]
        case .rearDelts:
            return ["Reverse Fly", "Face Pull", "Rear Delt Row"]
        case .biceps:
            return ["Barbell Curl", "Dumbbell Curl", "Hammer Curl", "Preacher Curl"]
        case .triceps:
            return ["Triceps Pushdown", "Skull Crushers", "Overhead Triceps Extension", "Dips"]
        case .lats:
            return ["Pull-Up", "Lat Pulldown", "Barbell Row", "One-Arm Dumbbell Row"]
        case .upperBack:
            return ["Face Pull", "Seated Row", "Rear Delt Fly", "T-Bar Row"]
        case .lowerBack:
            return ["Deadlift", "Back Extension", "Good Morning"]
        case .quads:
            return ["Squat", "Leg Press", "Lunge", "Leg Extension"]
        case .hamstrings:
            return ["Romanian Deadlift", "Leg Curl", "Good Morning"]
        case .calves:
            return ["Standing Calf Raise", "Seated Calf Raise", "Leg Press Calf Raise"]
        case .glutes:
            return ["Hip Thrust", "Glute Bridge", "Bulgarian Split Squat", "Deadlift"]
        case .abs:
            return ["Crunch", "Hanging Leg Raise", "Plank", "Cable Crunch"]
        }
    }
}
