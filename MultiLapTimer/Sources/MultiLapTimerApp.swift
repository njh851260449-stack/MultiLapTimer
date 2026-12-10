import SwiftUI

@main
struct MultiLapTimerApp: App {
    @StateObject private var settings = AppSettings()
    @StateObject private var store = StopwatchStore()

    var body: some Scene {
        WindowGroup {
            ContentView(store: store, settings: settings)
                .preferredColorScheme(.dark)
        }
    }
}
