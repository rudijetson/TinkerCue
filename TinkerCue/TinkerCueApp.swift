import SwiftUI

@main
struct TinkerCueApp: App {
    @State private var store = ReviewStore.preview

    var body: some Scene {
        WindowGroup {
            AppRootView()
                .environment(store)
        }
    }
}
