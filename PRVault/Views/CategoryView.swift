import SwiftUI

struct CategoryView: View {
    @Environment(AppViewModel.self) private var viewModel
    let category: SportCategory
    var onAddRecord: (_ name: String?, _ category: SportCategory) -> Void

    private var exerciseNames: [String] { viewModel.exerciseNames(for: category) }

    var body: some View {
        Group {
            if exerciseNames.isEmpty {
                emptyState
            } else {
                list
            }
        }
        .navigationTitle(category.displayName)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { onAddRecord(nil, category) } label: {
                    Image(systemName: "plus")
                        .foregroundStyle(.prAccent)
                }
            }
        }
    }

    private var list: some View {
        List {
            ForEach(exerciseNames, id: \.self) { name in
                NavigationLink(value: AppRoute.exerciseHistory(name: name, category: category)) {
                    ExerciseRow(name: name, category: category)
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    private var emptyState: some View {
        VStack(spacing: 18) {
            Image(systemName: category.icon)
                .font(.system(size: 52))
                .foregroundStyle(.prAccent.opacity(0.5))
            Text("No records yet")
                .font(.title3.bold())
            Text("Tap + to log your first \(category.displayName.lowercased()) PR")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("Add Record") { onAddRecord(nil, category) }
                .buttonStyle(.borderedProminent)
                .tint(.prAccent)
        }
        .padding(32)
        .frame(maxHeight: .infinity)
    }
}

private struct ExerciseRow: View {
    @Environment(AppViewModel.self) private var viewModel
    let name: String
    let category: SportCategory

    private var latest: PersonalRecord? { viewModel.latestRecord(forExercise: name) }
    private var count: Int { viewModel.records(forExercise: name).count }

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: category.icon)
                .foregroundStyle(.prAccent)
                .font(.body)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 3) {
                Text(name)
                    .font(.headline)
                if let latest {
                    Text(latest.date, format: .dateTime.month().day().year())
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            if let latest {
                VStack(alignment: .trailing, spacing: 2) {
                    Text(latest.value, format: .number.precision(.fractionLength(1)))
                        .font(.headline)
                        .foregroundStyle(.prAccent)
                    Text(latest.unit)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(14)
        .glassCard()
    }
}
