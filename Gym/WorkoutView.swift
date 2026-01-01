// WorkoutView.swift
import SwiftUI
import UIKit

struct WorkoutView: View {
    @EnvironmentObject var store: GymStore
    @State private var selectedDate: Date = Date()
    @State private var showingAddSheet = false
    @State private var sessionConfig: SessionConfig? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header

                    metricsRow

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

    // MARK: - Helpers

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

