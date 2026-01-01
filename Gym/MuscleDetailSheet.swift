import SwiftUI

struct MuscleDetailSheet: View {
    let muscle: MuscleGroup

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(spacing: 8) {
                        Text(muscle.displayName)
                            .font(.title2)
                            .bold()
                        Text("Engineered by consistency.")
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }

                Section("Exercises") {
                    ForEach(muscle.exercises, id: \.self) { exercise in
                        HStack {
                            Image(systemName: "dumbbell")
                                .foregroundStyle(.secondary)
                            Text(exercise)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundStyle(.tertiary)
                        }
                    }
                }
            }
            .navigationTitle(muscle.displayName)
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
