import SwiftUI

@main
struct MyApp: App {
    @State private var engine = GameEngine()
    @State private var themeManager = ThemeManager()

    var body: some Scene {
        WindowGroup {
            ContentView(engine: engine)
                .environment(themeManager)
        }
    }
}
