import SwiftUI

struct RootTabView: View {
    @EnvironmentObject private var store: ApplicationStore

    var body: some View {
        let followUpCount = store.applicationsNeedingAttention().count

        TabView {
            ApplicationsView()
                .tabItem {
                    Label("Pipeline", systemImage: "tray.full")
                }

            FollowUpQueueView()
                .tabItem {
                    Label("Follow-Up", systemImage: "clock.badge.exclamationmark")
                }
                .badge(followUpCount)

            NavigationStack {
                ContentUnavailableView(
                    "Insights Coming in Phase 4",
                    systemImage: "chart.bar.xaxis",
                    description: Text("Conversion funnel, platform effectiveness, and weekly momentum charts.")
                )
                .navigationTitle("Insights")
            }
            .tabItem {
                Label("Insights", systemImage: "chart.bar.xaxis")
            }
        }
        .tint(AppTheme.accent)
    }
}
