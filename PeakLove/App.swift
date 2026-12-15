import SwiftUI

@main
struct PeakLoveApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .ignoresSafeArea()
                .preferredColorScheme(.dark)
        }
    }
}

struct ContentView: View {
    var body: some View {
        ZStack {
            Color(red: 0.03, green: 0.016, blue: 0.05).ignoresSafeArea()
            PanelWebView()
                .ignoresSafeArea(.container, edges: .all)
        }
        .statusBar(hidden: false)
    }
}