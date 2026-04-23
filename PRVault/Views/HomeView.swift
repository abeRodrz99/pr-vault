import SwiftUI

struct HomeView: View {
    @Environment(AppViewModel.self) private var viewModel
    var onAddRecord: (_ name: String?, _ category: SportCategory) -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 14), count: 3)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                header
                categoryGrid
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
        }
        .background(Color(.systemBackground))
        .navigationBarHidden(true)
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 4) {
                Text("PR Vault")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                Text("\(viewModel.allRecords.count) records logged")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "bolt.fill")
                .foregroundStyle(.prAccent)
                .font(.title2)
        }
    }

    private var categoryGrid: some View {
        LazyVGrid(columns: columns, spacing: 14) {
            ForEach(viewModel.visibleCategories) { category in
                NavigationLink(value: AppRoute.category(category)) {
                    CategoryCard(category: category)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

private struct CategoryCard: View {
    @Environment(AppViewModel.self) private var viewModel
    let category: SportCategory

    private var count: Int { viewModel.exerciseNames(for: category).count }

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: category.icon)
                .font(.title2)
                .foregroundStyle(.prAccent)
                .frame(height: 32)

            Text(category.displayName)
                .font(.caption.bold())
                .multilineTextAlignment(.center)

            Text(count == 1 ? "1 exercise" : "\(count) exercises")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .padding(.horizontal, 8)
        .glassCard()
    }
}
