import SwiftUI

struct ContentView: View {
    @Environment(AppViewModel.self) private var viewModel
    @State private var selectedTab: Tab = .home
    @State private var homePath: [AppRoute] = []
    @State private var progressPath: [AppRoute] = []
    @State private var isAddRecordPresented = false
    @State private var addRecordName: String? = nil
    @State private var addRecordCategory: SportCategory = .lifting

    enum Tab { case home, progress, settings }

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack(path: $homePath) {
                HomeView(onAddRecord: presentAddRecord)
                    .navigationDestination(for: AppRoute.self, destination: routeDestination)
            }
            .tabItem { Label("Home", systemImage: "house.fill") }
            .tag(Tab.home)

            NavigationStack(path: $progressPath) {
                GlobalProgressView { name, category in
                    progressPath.append(.exerciseHistory(name: name, category: category))
                }
                .navigationDestination(for: AppRoute.self, destination: routeDestination)
            }
            .tabItem { Label("Progress", systemImage: "chart.line.uptrend.xyaxis") }
            .tag(Tab.progress)

            NavigationStack {
                SettingsView()
            }
            .tabItem { Label("Settings", systemImage: "gearshape.fill") }
            .tag(Tab.settings)
        }
        .tint(.prAccent)
        .sheet(isPresented: $isAddRecordPresented) {
            AddRecordView(defaultCategory: addRecordCategory, initialName: addRecordName)
        }
        .overlay(alignment: .bottomTrailing) {
            addButton
        }
    }

    private var addButton: some View {
        Button {
            presentAddRecord(name: nil, category: .lifting)
        } label: {
            Image(systemName: "plus")
                .font(.title2.bold())
                .foregroundStyle(.white)
                .frame(width: 56, height: 56)
                .background(Color.prAccent)
                .clipShape(Circle())
                .shadow(color: .prAccent.opacity(0.45), radius: 14, y: 4)
        }
        .padding(.trailing, 24)
        .padding(.bottom, 96)
    }

    func presentAddRecord(name: String?, category: SportCategory) {
        addRecordName = name
        addRecordCategory = category
        isAddRecordPresented = true
    }

    @ViewBuilder
    private func routeDestination(_ route: AppRoute) -> some View {
        switch route {
        case .category(let cat):
            CategoryView(category: cat, onAddRecord: presentAddRecord)
        case .exerciseHistory(let name, let cat):
            ExerciseHistoryView(exerciseName: name, category: cat)
        }
    }
}
