import SwiftUI

struct MainTabView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        @Bindable var bindableState = appState

        TabView(selection: $bindableState.selectedTab) {
            NavigationStack {
                HomeView()
            }
            .tabItem {
                Label("Home", systemImage: "banknote.fill")
            }
            .tag(AppState.Tab.home)

            NavigationStack {
                SavingsCalendarView()
            }
            .tabItem {
                Label("Calendar", systemImage: "calendar")
            }
            .tag(AppState.Tab.calendar)
        }
        .tint(ThemeColors.indigoPrimary)
    }
}
