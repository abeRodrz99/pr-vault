import SwiftUI

@main
struct PRVaultApp: App {
    @State private var viewModel = AppViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(viewModel)
                .preferredColorScheme(viewModel.isLightMode ? .light : .dark)
        }
    }
}
