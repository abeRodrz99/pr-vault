import SwiftUI
import Charts

struct ExerciseHistoryView: View {
    @Environment(AppViewModel.self) private var viewModel
    let exerciseName: String
    let category: SportCategory

    private var records: [PersonalRecord] { viewModel.records(forExercise: exerciseName) }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                if viewModel.isPro, records.count >= 2 {
                    chartSection
                } else if !viewModel.isPro, records.count >= 2 {
                    proChartBanner
                }
                historyList
            }
            .padding(20)
        }
        .background(Color(.systemBackground))
        .navigationTitle(exerciseName)
        .navigationBarTitleDisplayMode(.large)
    }

    // MARK: - Subviews

    private var chartSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Progress", systemImage: "chart.line.uptrend.xyaxis")
                .font(.headline)

            Chart(records) { record in
                AreaMark(
                    x: .value("Date", record.date),
                    y: .value("Value", record.value)
                )
                .foregroundStyle(Color.prAccent.opacity(0.15))
                .interpolationMethod(.catmullRom)

                LineMark(
                    x: .value("Date", record.date),
                    y: .value("Value", record.value)
                )
                .foregroundStyle(Color.prAccent)
                .lineStyle(StrokeStyle(lineWidth: 2.5))
                .interpolationMethod(.catmullRom)

                PointMark(
                    x: .value("Date", record.date),
                    y: .value("Value", record.value)
                )
                .foregroundStyle(Color.prAccent)
                .symbolSize(36)
            }
            .frame(height: 200)
            .chartXAxis {
                AxisMarks(values: .stride(by: .month)) {
                    AxisValueLabel(format: .dateTime.month(.abbreviated))
                    AxisGridLine()
                }
            }
            .chartYAxis {
                AxisMarks { value in
                    AxisValueLabel()
                    AxisGridLine()
                }
            }
        }
        .padding(18)
        .glassCard()
    }

    private var proChartBanner: some View {
        HStack(spacing: 14) {
            Image(systemName: "lock.fill")
                .foregroundStyle(.prAccent)
            VStack(alignment: .leading, spacing: 2) {
                Text("Progress Charts")
                    .font(.subheadline.bold())
                Text("Unlock Pro to see trends over time")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(16)
        .glassCard()
    }

    private var historyList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("History", systemImage: "clock.fill")
                .font(.headline)

            ForEach(records.reversed()) { record in
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(record.date, format: .dateTime.month().day().year())
                            .font(.subheadline.bold())
                        Text(record.date, format: .dateTime.hour().minute())
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text("\(record.value, specifier: "%.1f") \(record.unit)")
                        .font(.headline)
                        .foregroundStyle(.prAccent)
                }
                .padding(14)
                .glassCard()
            }
        }
    }
}
