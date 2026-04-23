import SwiftUI

struct SettingsView: View {
    @Environment(AppViewModel.self) private var viewModel

    var body: some View {
        Form {
            Section("Interface") {
                Toggle(isOn: lightModeBinding) {
                    Label(
                        viewModel.isLightMode ? "Light Mode" : "Dark Mode",
                        systemImage: viewModel.isLightMode ? "sun.max.fill" : "moon.fill"
                    )
                }
                .tint(.prAccent)
            }

            Section("Disciplines") {
                ForEach(SportCategory.allCases) { category in
                    Toggle(isOn: categoryBinding(category)) {
                        Label(category.displayName, systemImage: category.icon)
                    }
                    .tint(.prAccent)
                }
            }

            Section {
                Toggle(isOn: proBinding) {
                    Label("Pro Access", systemImage: "star.fill")
                }
                .tint(.prAccent)
            } header: {
                Text("Developer")
            } footer: {
                Text("Toggle Pro features for testing without a purchase.")
                    .font(.caption)
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.large)
    }

    // MARK: - Bindings

    private var lightModeBinding: Binding<Bool> {
        Binding(get: { viewModel.isLightMode }, set: { viewModel.isLightMode = $0 })
    }

    private var proBinding: Binding<Bool> {
        Binding(get: { viewModel.isPro }, set: { viewModel.isPro = $0 })
    }

    private func categoryBinding(_ category: SportCategory) -> Binding<Bool> {
        Binding(
            get: { viewModel.visibleCategories.contains(category) },
            set: { _ in viewModel.toggleCategory(category) }
        )
    }
}
