// AppTab.swift
import Foundation

enum AppTab: Int, CaseIterable, Identifiable {
    case home, workout, profile
    var id: Int { rawValue }
    var title: String {
        switch self { case .home: return "Home"; case .workout: return "Workout"; case .profile: return "Profile" }
    }

    var systemImage: String {
        switch self { case .home: return "house.fill"; case .workout: return "dumbbell.fill"; case .profile: return "person.fill" }
    }

    var accessibilityLabel: String { title }
}

