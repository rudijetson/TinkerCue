import SwiftUI

@main
struct ReviewReadyApp: App {
    @State private var store = ReviewStore.preview

    var body: some Scene {
        WindowGroup {
            AppRootView()
                .environment(store)
        }
    }
}
