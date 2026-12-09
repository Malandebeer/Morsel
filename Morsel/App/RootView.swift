import SwiftUI

struct RootView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.modelContext) private var modelContext
    @State private var appeared = false

    var body: some View {
        @Bindable var app = app

        ZStack {
            AtmosphericBackground()

            TabView(selection: $app.selectedTab) {
                TodayView()
                    .tabItem { Label("Today", systemImage: "sun.max.fill") }
                    .tag(AppTab.today)

                HistoryView()
                    .tabItem { Label("Log", systemImage: "list.bullet.rectangle") }
                    .tag(AppTab.history)

                CaptureView()
                    .tabItem { Label("Snap", systemImage: "camera.fill") }
                    .tag(AppTab.capture)

                GoalsView()
                    .tabItem { Label("Goals", systemImage: "target") }
                    .tag(AppTab.goals)

                AccountView()
                    .tabItem { Label("Account", systemImage: "person.crop.circle") }
                    .tag(AppTab.account)
            }
            .tint(MorselTheme.leaf)
            .toolbarBackground(.ultraThinMaterial, for: .tabBar)
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 12)
        }
        .task {
            await app.bootstrap()
            #if DEBUG
            app.ensureDemoUnlockIfNeeded()
            app.meals.seedDemoMealsIfEmpty(context: modelContext)
            #endif
            withAnimation(.spring(response: 0.7, dampingFraction: 0.86)) {
                appeared = true
            }
        }
        .onOpenURL { url in
            handleDeepLink(url)
        }
        #if DEBUG
        .onReceive(Timer.publish(every: 0.6, on: .main, in: .common).autoconnect()) { _ in
            applyDebugOverrides()
        }
        #endif
        .sheet(isPresented: $app.showPaywall) {
            PaywallView()
                .environment(app)
                .presentationDetents([.large])
        }
        .sheet(item: $app.pendingEstimate) { estimate in
            EstimateReviewView(estimate: estimate)
                .environment(app)
        }
    }

    private func handleDeepLink(_ url: URL) {
        guard url.scheme == "morsel" else { return }
        switch url.host {
        case "today": app.selectedTab = .today
        case "history", "log": app.selectedTab = .history
        case "capture", "snap": app.selectedTab = .capture
        case "goals": app.selectedTab = .goals
        case "account": app.selectedTab = .account
        case "paywall": app.showPaywall = true
        case "seed":
            app.meals.seedDemoMealsIfEmpty(context: modelContext)
            app.selectedTab = .today
        default: break
        }
    }

    #if DEBUG
    private func applyDebugOverrides() {
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("morsel-debug.json")
        guard let data = try? Data(contentsOf: url),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return }
        try? FileManager.default.removeItem(at: url)

        if let tab = json["tab"] as? String {
            switch tab {
            case "today": app.selectedTab = .today
            case "history", "log": app.selectedTab = .history
            case "capture", "snap": app.selectedTab = .capture
            case "goals": app.selectedTab = .goals
            case "account": app.selectedTab = .account
            default: break
            }
        }
        if json["paywall"] as? Bool == true {
            app.showPaywall = true
        }
        if json["dismissPaywall"] as? Bool == true {
            app.showPaywall = false
        }
        if json["seed"] as? Bool == true {
            app.meals.seedDemoMealsIfEmpty(context: modelContext)
        }
    }
    #endif
}
