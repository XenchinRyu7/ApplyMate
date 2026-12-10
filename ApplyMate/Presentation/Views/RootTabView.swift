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

            InsightsView()
                .tabItem {
                    Label("Insights", systemImage: "chart.bar.xaxis")
                }
        }
        .tint(AppTheme.accent)
    }
}
