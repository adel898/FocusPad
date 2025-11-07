import SwiftUI
import SwiftData

struct AnalyticsView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var plannedTodayMinutes: Int = 0
    @State private var plannedTodayCount: Int = 0
    @State private var summaries: [ProfileTracker.Summary] = []

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {

                // Today header
                Group {
                    Text("Analytics")
                        .font(.largeTitle).bold()

                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Today plan")
                                .font(.headline)
                            Text("\(plannedTodayCount) slices • ~\(plannedTodayMinutes) minutes")
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button {
                            refresh()
                        } label: {
                            Label("Refresh", systemImage: "arrow.clockwise")
                        }
                        .buttonStyle(.bordered)
                    }
                }

                Divider()

                // Top avoidance first
                VStack(alignment: .leading, spacing: 8) {
                    Text("Subjects overview")
                        .font(.headline)
                    ForEach(summaries, id: \.self) { s in
                        AnalyticsRow(summary: s)
                            .padding(12)
                            .background(.ultraThinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                }
            }
            .padding()
        }
        .onAppear { refresh() }
        .navigationTitle("Analytics")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func refresh() {
        // Pull summaries from ProfileTracker
        summaries = ProfileTracker.shared.summariesSorted()

        // Compute today's planned minutes from PlanBlock
        let cal = Calendar(identifier: .gregorian)
        let tz = TimeZone(identifier: "Africa/Cairo") ?? .current
        var calendar = cal; calendar.timeZone = tz
        let today = calendar.startOfDay(for: Date())
        let end = calendar.date(byAdding: .day, value: 1, to: today)!

        let predicate = #Predicate<PlanBlock> { blk in
            blk.start >= today && blk.start < end
        }
        let fetch = FetchDescriptor<PlanBlock>(predicate: predicate)
        if let blocks = try? modelContext.fetch(fetch) {
            plannedTodayCount = blocks.count
            let minutes = blocks.reduce(0) { acc, b in
                acc + max(0, Int(b.end.timeIntervalSince(b.start) / 60.0))
            }
            plannedTodayMinutes = minutes
        }
    }
}

private struct AnalyticsRow: View {
    let summary: ProfileTracker.Summary

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(summary.courseCode)
                    .font(.headline)
                Spacer()
                if let last = summary.lastLogAt {
                    Text(Self.short(last))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            MetricBar(title: "Mastery", valuePct: summary.masteryPct, tint: .green)
            MetricBar(title: "Confidence", valuePct: summary.confidencePct, tint: .blue)
            MetricBar(title: "Avoidance", valuePct: summary.avoidancePct, tint: .orange)

            HStack {
                Image(systemName: "clock")
                Text("Total minutes: \(summary.totalMinutes)")
                    .foregroundStyle(.secondary)
            }
            .font(.subheadline)
        }
    }

    private static func short(_ d: Date) -> String {
        let f = DateFormatter()
        f.dateStyle = .short
        f.timeStyle = .short
        return f.string(from: d)
    }
}

private struct MetricBar: View {
    let title: String
    let valuePct: Int
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                Spacer()
                Text("\(valuePct)%")
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 8).fill(.quaternary)
                    RoundedRectangle(cornerRadius: 8)
                        .fill(tint.opacity(0.7))
                        .frame(width: max(4, geo.size.width * CGFloat(valuePct) / 100.0))
                }
            }
            .frame(height: 10)
        }
    }
}
