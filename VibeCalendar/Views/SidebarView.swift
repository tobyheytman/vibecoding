import SwiftUI

struct SidebarView: View {
    @Binding var selectedMode: ViewMode
    @Binding var displayedDate: Date

    private let calendar = Calendar.current

    var body: some View {
        List(selection: $selectedMode) {
            Section {
                Button {
                    displayedDate = Date()
                } label: {
                    Label("Today", systemImage: "calendar.circle.fill")
                }
                .keyboardShortcut("t", modifiers: .command)
                .buttonStyle(.plain)
            }

            Section("Views") {
                ForEach(ViewMode.allCases, id: \.self) { mode in
                    Label(mode.title, systemImage: icon(for: mode))
                        .tag(mode)
                }
            }
        }
        .listStyle(.sidebar)
        .navigationSplitViewColumnWidth(min: 180, ideal: 220, max: 280)
    }

    private func icon(for mode: ViewMode) -> String {
        switch mode {
        case .month: return "calendar"
        case .week: return "calendar.badge.clock"
        case .day: return "calendar.day.timeline.left"
        }
    }
}

#Preview {
    SidebarView(selectedMode: .constant(.month), displayedDate: .constant(Date()))
        .frame(width: 220)
}
