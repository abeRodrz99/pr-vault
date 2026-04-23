import SwiftUI
import Charts

struct GlobalProgressView: View {
    @Environment(AppViewModel.self) private var viewModel
    var onExpandExercise: (_ name: String, _ category: SportCategory) -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 14), count: 2)

    var body: some View {
        Group {
            if viewModel.isPro {
                progressGrid
            } else {
                proLockScreen
            }
        }
        .navigationTitle("Progress")
        .navigationBarTitleDisplayMode(.large)
    }

    // MARK: - Subviews

    private var progressGrid: some View {
        Group {
            if viewModel.allExerciseSummaries.isEmpty {
                emptyState
            } else {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(viewModel.allExerciseSummaries) { summary in
                            ExerciseProgressCard(
                                summary: summary,
                                isPinned: viewModel.pinnedExercises.contains(summary.name),
                                onPin: { viewModel.togglePin(summary.name) },
                                onTap: { onExpandExercise(summary.name, summary.category) }
                            )
                        }
                    }
                    .padding(20)
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 52))
                .foregroundStyle(.prAccent.opacity(0.5))
            Text("No data yet")
                .font(.title3.bold())
            Text("Add some personal records to see your progress here.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(32)
    }

    private var proLockScreen: some View {
        VStack(spacing: 28) {
            Spacer()
            Image(systemName: "lock.fill")
                .font(.system(size: 60))
                .foregroundStyle(.prAccent)

            VStack(spacing: 10) {
                Text("Unlock Progress Analytics")
                    .font(.title2.bold())
                Text("See trends, charts, and insights across all your exercises.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            Button("Unlock for $4.99") {
                // IAP integration point
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .tint(.prAccent)
            Spacer()
        }
    }
}

// MARK: - Exercise Card

private struct ExerciseProgressCard: View {
    let summary: ExerciseSummary
    let isPinned: Bool
    let onPin: () -> Void
    let onTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: summary.category.icon)
                    .font(.caption)
                    .foregroundStyle(.prAccent)
                Spacer()
                Button(action: onPin) {
                    Image(systemName: isPinned ? "pin.fill" : "pin")
                        .font(.caption)
                        .foregroundStyle(isPinned ? .prAccent : .secondary)
                }
            }

            Text(summary.name)
                .font(.subheadline.bold())
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)

            Text("\(summary.latest, specifier: "%.1f") \(summary.unit)")
                .font(.caption)
                .foregroundStyle(.prAccent)

            if summary.chartData.count >= 2 {
                MiniLineChart(data: summary.chartData)
            }

            if let imp = summary.improvement {
                HStack(spacing: 3) {
                    Image(systemName: imp >= 0 ? "arrow.up" : "arrow.down")
                    Text("\(abs(imp), specifier: "%.1f")%")
                }
                .font(.caption2.bold())
                .foregroundStyle(imp >= 0 ? .green : .red)
            }
        }
        .padding(14)
        .glassCard()
        .contentShape(Rectangle())
        .onTapGesture { onTap() }
    }
}

// MARK: - Mini Chart

private struct MiniLineChart: View {
    let data: [ChartPoint]

    var body: some View {
        Chart(data) { point in
            LineMark(
                x: .value("i", point.date),
                y: .value("v", point.value)
            )
            .foregroundStyle(Color.prAccent)
            .lineStyle(StrokeStyle(lineWidth: 1.5))
            .interpolationMethod(.catmullRom)
        }
        .frame(height: 40)
        .chartXAxis(.hidden)
        .chartYAxis(.hidden)
        .chartLegend(.hidden)
    }
}
