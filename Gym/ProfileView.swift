// ProfileView.swift
import SwiftUI
import UIKit
import PhotosUI

struct ProfileView: View {
    @EnvironmentObject var store: GymStore

    @AppStorage("app.isDark") private var isDark: Bool = false

    // Profile
    @AppStorage("profile.name") private var profileName: String = "Athlete"
    @AppStorage("profile.photoData") private var profilePhotoData: Data = Data()

    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var isEditingName: Bool = false
    @State private var draftName: String = ""

    // MARK: - Aggregate metrics
    private var totalSessions: Int { store.workouts.count }
    private var totalSets: Int { store.workouts.reduce(0) { $0 + $1.sets.count } }
    private var totalVolume: Double {
        store.workouts.reduce(0) { total, workout in
            total + workout.sets.reduce(0) { $0 + ($1.weight * Double($1.reps)) }
        }
    }
    private var avgSetsPerSession: Double {
        guard totalSessions > 0 else { return 0 }
        return Double(totalSets) / Double(totalSessions)
    }
    private var avgVolumePerSession: Double {
        guard totalSessions > 0 else { return 0 }
        return totalVolume / Double(totalSessions)
    }

    // Week helpers
    private var weekInterval: DateInterval {
        Calendar.current.dateInterval(of: .weekOfYear, for: Date()) ?? DateInterval(start: Date(), end: Date())
    }
    private var weekDays: [Date] {
        let start = weekInterval.start
        return (0..<7).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: start) }
    }
    private func sessions(on date: Date) -> Int {
        store.workouts.filter { Calendar.current.isDate($0.date, inSameDayAs: date) }.count
    }
    private var weekSessionsTotal: Int {
        store.workouts.filter { weekInterval.contains($0.date) }.count
    }
    private var maxSessionsThisWeek: Int {
        let counts = weekDays.map { sessions(on: $0) }
        return max(counts.max() ?? 1, 1)
    }

    private var lastWorkout: Workout? {
        store.workouts.sorted(by: { $0.date > $1.date }).first
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    header

                    profileEditor

                    summaryGrid

                    weeklyOverview

                    lastWorkoutCard

                    historyList

                    dataManagement
                }
                .padding()
            }
            .navigationTitle("Profile")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        let g = UISelectionFeedbackGenerator()
                        g.prepare()
                        g.selectionChanged()
                        isDark.toggle()
                    } label: {
                        Image(systemName: isDark ? "sun.max.fill" : "moon.fill")
                    }
                    .accessibilityLabel(isDark ? "Switch to Light Mode" : "Switch to Dark Mode")
                }
            }
        }
        .onChange(of: selectedPhotoItem) { newItem in
            guard let newItem else { return }
            Task {
                if let data = try? await newItem.loadTransferable(type: Data.self) {
                    await MainActor.run {
                        profilePhotoData = data
                    }
                }
            }
        }
        .alert("Change name", isPresented: $isEditingName) {
            TextField("Name", text: $draftName)
            Button("Save") {
                let trimmed = draftName.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty {
                    profileName = trimmed
                }
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This name will show on your profile.")
        }
    }

    // MARK: - Sections

    private var header: some View {
        HStack(spacing: 16) {
            avatarView(size: 64)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(profileName)
                        .font(.title2)
                        .bold()

                    Button {
                        draftName = profileName
                        isEditingName = true
                    } label: {
                        Image(systemName: "pencil")
                            .font(.subheadline)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
                }

                Text("Keep building — consistency compounds.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
    }

    private var profileEditor: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Profile", systemImage: "person.crop.circle")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                    ZStack(alignment: .bottomTrailing) {
                        avatarView(size: 56)

                        Circle()
                            .fill(.thinMaterial)
                            .frame(width: 22, height: 22)
                            .overlay(
                                Image(systemName: "camera.fill")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            )
                    }
                }
                .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(profileName)
                            .font(.headline)
                        Spacer()
                        Button {
                            draftName = profileName
                            isEditingName = true
                        } label: {
                            Label("Edit", systemImage: "pencil")
                                .font(.caption)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }

                    Text("Tap the photo to change it.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
        .cardStyle()
    }

    private var summaryGrid: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Activity Summary", systemImage: "chart.bar.xaxis")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                MetricCard(title: "Current Streak", value: "\(store.streakDays) days", color: .orange, systemImage: "flame.fill")
                MetricCard(title: "Total Sessions", value: "\(totalSessions)", color: .blue, systemImage: "dumbbell.fill")
                MetricCard(title: "Total Sets", value: "\(totalSets)", color: .indigo, systemImage: "number")
                MetricCard(title: "Total Volume", value: volumeString(totalVolume), color: .purple, systemImage: "chart.bar.fill")
                MetricCard(title: "Avg Sets/Session", value: String(format: "%.1f", avgSetsPerSession), color: .teal, systemImage: "function")
                MetricCard(title: "Avg Volume/Session", value: volumeString(avgVolumePerSession), color: .green, systemImage: "sum")
            }
        }
    }

    private var weeklyOverview: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("This Week", systemImage: "calendar")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(weekSessionsTotal) sessions")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            HStack(alignment: .bottom, spacing: 8) {
                ForEach(Array(weekDays.enumerated()), id: \.offset) { _, day in
                    let count = sessions(on: day)
                    let height: CGFloat = max(6, CGFloat(count) / CGFloat(maxSessionsThisWeek) * 60)
                    VStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(count > 0 ? Color.accentColor : Color.secondary.opacity(0.25))
                            .frame(width: 18, height: height)
                            .animation(.spring(response: 0.5, dampingFraction: 0.8), value: weekSessionsTotal)
                        Text(shortWeekday(day))
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxHeight: 80, alignment: .bottom)
                }
            }
        }
        .padding()
        .cardStyle()
    }

    private var lastWorkoutCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("Last Workout", systemImage: "clock.arrow.circlepath")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
            }

            if let w = lastWorkout {
                Text(w.title)
                    .font(.headline)
                HStack(spacing: 6) {
                    Text(w.date, style: .date)
                    Text("•")
                    Text(w.date, style: .time)
                }
                .font(.caption)
                .foregroundStyle(.secondary)

                Text(w.setsSummary())
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                Text("No workouts yet")
                    .font(.headline)
                Text("Log your first session to see details here.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .cardStyle()
    }

    private var historyList: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("History", systemImage: "list.bullet.rectangle")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
            }

            if store.workouts.isEmpty {
                Text("No history yet.")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(Array(store.workouts.sorted(by: { $0.date > $1.date }).prefix(5))) { w in
                    HStack(alignment: .top, spacing: 12) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(w.title)
                                .font(.headline)
                            Text(w.setsSummary())
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(w.date, style: .date)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Text(w.date, style: .time)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding()
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
        }
    }

    private var dataManagement: some View {
        VStack(spacing: 12) {
            Button(role: .destructive) {
                store.resetAll()
            } label: {
                Label("Reset All Data", systemImage: "trash")
                    .font(.headline)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }

    // MARK: - Avatar

    private func avatarView(size: CGFloat) -> some View {
        Group {
            if !profilePhotoData.isEmpty, let uiImage = UIImage(data: profilePhotoData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    Circle().fill(.thinMaterial)
                    Image(systemName: "person.fill")
                        .font(.system(size: size * 0.45))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .overlay(
            Circle()
                .strokeBorder(Color.primary.opacity(0.10), lineWidth: 1)
        )
    }

    // MARK: - Helpers

    private func shortWeekday(_ date: Date) -> String {
        let index = Calendar.current.component(.weekday, from: date) - 1
        let symbols = Calendar.current.veryShortWeekdaySymbols
        if index >= 0 && index < symbols.count {
            return symbols[index]
        }
        return "?"
    }

    private func volumeString(_ v: Double) -> String {
        if v >= 1000 {
            return String(format: "%.1fk", v / 1000)
        } else {
            return String(format: "%.0f", v)
        }
    }
}

private struct MetricCard: View {
    let title: String
    let value: String
    let color: Color
    let systemImage: String

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(color.opacity(0.15))
                Image(systemName: systemImage)
                    .foregroundStyle(color)
            }
            .frame(width: 36, height: 36)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.headline)
                    .bold()
            }
            Spacer()
        }
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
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
    // Sample data for preview
    let now = Date()
    let cal = Calendar.current
    store.workouts = [
        Workout(date: now, title: "Upper Body", sets: [
            WorkoutSet(exercise: "Bench Press", weight: 60, reps: 8),
            WorkoutSet(exercise: "Row", weight: 50, reps: 10),
            WorkoutSet(exercise: "Shoulder Press", weight: 30, reps: 12)
        ]),
        Workout(date: cal.date(byAdding: .day, value: -1, to: now)!, title: "Leg Day", sets: [
            WorkoutSet(exercise: "Squat", weight: 80, reps: 6),
            WorkoutSet(exercise: "Lunge", weight: 30, reps: 12),
            WorkoutSet(exercise: "Calf Raise", weight: 40, reps: 15)
        ]),
        Workout(date: cal.date(byAdding: .day, value: -3, to: now)!, title: "Pull Day", sets: [
            WorkoutSet(exercise: "Deadlift", weight: 100, reps: 5),
            WorkoutSet(exercise: "Lat Pulldown", weight: 45, reps: 10)
        ])
    ]
    store.streakDays = 5

    return NavigationStack {
        ProfileView()
            .environmentObject(store)
    }
}
