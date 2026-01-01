// RootTabView.swift (custom host)
import SwiftUI
import UIKit

struct RootTabView: View {
    @State private var selected: AppTab = .home
    @State private var keyboardHeight: CGFloat = 0
    @AppStorage("app.isDark") private var isDark: Bool = false

    @ViewBuilder
    private var content: some View {
        switch selected {
        case .home: HomeView()
        case .workout: WorkoutView()
        case .profile: ProfileView()
        }
    }

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()
            content
                .id(selected)
                .animation(.spring(response: 0.5, dampingFraction: 0.9), value: selected)
        }
        .safeAreaInset(edge: .bottom, alignment: .center) {
            LocalFloatingTabBar(selection: $selected)
                .padding(.bottom, keyboardPadding())
        }
        .onAppear(perform: observeKeyboard)
        .preferredColorScheme(isDark ? .dark : .light)
    }

    private func keyboardAwareBottomInset() -> CGFloat {
        max(8, UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.windows.first(where: { $0.isKeyWindow })?.safeAreaInsets.bottom }
            .max() ?? 0)
    }

    private func keyboardPadding() -> CGFloat {
        max(0, keyboardHeight > 0 ? keyboardHeight - 12 : 0)
    }

    private func observeKeyboard() {
        NotificationCenter.default.addObserver(forName: UIResponder.keyboardWillChangeFrameNotification, object: nil, queue: .main) { note in
            guard let end = (note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect) else { return }
            let screen = UIScreen.main.bounds
            let overlap = max(0, screen.maxY - end.minY)
            withAnimation(.spring(response: 0.5, dampingFraction: 0.9)) {
                keyboardHeight = overlap
            }
        }
    }
}

private struct LocalFloatingTabBar: View {
    @Binding var selection: AppTab

    @Namespace private var highlight
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases) { tab in
                tabItem(tab)
            }
        }
        .frame(height: 44)
        .padding(.horizontal, 6)
        .padding(.vertical, 6)
        .background(
            Capsule(style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    Capsule(style: .continuous)
                        .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
                )
        )
        .shadow(color: Color.black.opacity(0.12), radius: 12, x: 0, y: 4)
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
        .zIndex(1)
    }

    private func tabItem(_ tab: AppTab) -> some View {
        let isSelected = selection == tab
        let isWorkout = tab == .workout
        return Button {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                selection = tab
                let g = UISelectionFeedbackGenerator()
                g.prepare()
                g.selectionChanged()
            }
        } label: {
            ZStack(alignment: .center) {
                if isSelected {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.accentColor.opacity(colorScheme == .dark ? 0.22 : 0.18))
                        .matchedGeometryEffect(id: "highlight", in: highlight)
                        .frame(height: 32)
                        .padding(.horizontal, 4)
                        .transition(.opacity)
                }
                HStack(spacing: 8) {
                    Image(systemName: tab.systemImage)
                        .font(.system(size: isWorkout ? 17 : 15, weight: .semibold))
                    Text(tab.title)
                        .font(.system(size: 12, weight: .semibold))
                        .opacity(isSelected ? 1 : 0.9)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                        .allowsTightening(true)
                }
                .foregroundStyle(isSelected ? .primary : .secondary)
                .padding(.horizontal, isWorkout ? 12 : 10)
                .padding(.vertical, isWorkout ? 7 : 6)
                .frame(maxWidth: .infinity)
                .scaleEffect(isWorkout && isSelected ? 1.04 : 1.0)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.accessibilityLabel)
        .accessibilityHint(isWorkout ? "Primary workout tab" : "")
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}

@main
struct GymAppMain: App {
    @StateObject private var store = GymStore()
    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(store)
        }
    }
}

#Preview {
    RootTabView()
        .environmentObject(GymStore())
}

