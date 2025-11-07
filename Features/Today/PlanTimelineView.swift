import SwiftUI
import SwiftData

struct PlanTimelineView: View {
    @Environment(\.modelContext) private var modelContext

    // Planner controls (قابلة للتعديل سريعًا)
    @State private var morningStart: String = "09:00"
    @State private var eveningStart: String = "16:00"
    @State private var budget: Int = 240       // دقائق اليوم
    @State private var sliceMinutes: Int = 50  // طول الشريحة

    @State private var lastMessage: String = ""

    // كل البلوكات مرتبة بزمن البدء
    @Query(sort: [SortDescriptor(\PlanBlock.start, order: .forward)])
    private var allBlocks: [PlanBlock]

    // بلوكات اليوم فقط
    private var todayBlocks: [PlanBlock] {
        let tz = TimeZone(identifier: "Africa/Cairo") ?? .current
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = tz
        let s = cal.startOfDay(for: Date())
        let e = cal.date(byAdding: .day, value: 1, to: s) ?? s
        return allBlocks.filter { $0.start >= s && $0.start < e }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {

                    plannerCard

                    if lastMessage.isEmpty == false {
                        Text(lastMessage)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal)
                    }

                    // Summary
                    HStack {
                        Image(systemName: "checkmark.seal")
                        Text("Planned \(todayBlocks.count) blocks.")
                        Spacer()
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)

                    // List of today's plan
                    VStack(spacing: 8) {
                        ForEach(todayBlocks, id: \.id) { b in
                            blockRow(b)
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .navigationTitle("Today")
        }
    }

    // MARK: - Subviews

    private var plannerCard: some View {
        VStack(spacing: 12) {

            HStack {
                Text("Planner")
                    .font(.headline)
                Spacer()
            }

            HStack {
                Text("Morning")
                Spacer()
                Text(morningStart)
                    .monospacedDigit()
            }

            HStack {
                Text("Evening")
                Spacer()
                Text(eveningStart)
                    .monospacedDigit()
            }

            HStack {
                Text("Daily minutes: \(budget)")
                Spacer()
                Stepper("", value: $budget, in: 50...600, step: 10)
                    .labelsHidden()
            }

            HStack {
                Text("Slice length: \(sliceMinutes) min")
                Spacer()
                Stepper("", value: $sliceMinutes, in: 20...120, step: 5)
                    .labelsHidden()
            }

            HStack(spacing: 12) {
                Button {
                    Task {
                        let made = try? PlannerEnginePro.planToday(
                            context: modelContext,
                            morningStart: morningStart,
                            eveningStart: eveningStart,
                            totalMinutes: budget,
                            sliceMinutes: sliceMinutes
                        )
                        lastMessage = "Planned \(made ?? 0) blocks."
                    }
                } label: {
                    Label("Auto-plan today", systemImage: "wand.and.stars")
                }
                .buttonStyle(.borderedProminent)

                Button {
                    seedDemoBlocks()
                } label: {
                    Label("Seed demo blocks", systemImage: "tray.and.arrow.down")
                }
            }
        }
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .padding(.horizontal)
    }

    private func blockRow(_ b: PlanBlock) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(timeRange(b.start, b.end))
                .font(.footnote)
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .frame(width: 120, alignment: .leading)

            VStack(alignment: .leading, spacing: 4) {
                Text(b.taskTitle)
                    .font(.callout)
                Text(b.statusRaw.capitalized)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(12)
        .background(Color.gray.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Helpers

    private func timeRange(_ start: Date, _ end: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        f.timeZone = TimeZone(identifier: "Africa/Cairo") ?? .current
        return "\(f.string(from: start))–\(f.string(from: end))"
    }

    /// يضيف مثالين مبسّطين (للاختبار السريع)
    private func seedDemoBlocks() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Africa/Cairo") ?? .current
        let s = cal.date(bySettingHour: 9, minute: 0, second: 0, of: Date()) ?? Date()
        let e = cal.date(byAdding: .minute, value: 50, to: s) ?? s

        let p1 = PlanBlock(taskTitle: "Demo: CSC111 — Reading",
                           start: s,
                           end: e,
                           statusRaw: "planned",
                           deferReasonRaw: nil,
                           actualMinutes: nil,
                           focusScore: nil,
                           interruptions: 0,
                           notes: nil)

        let e2s = cal.date(byAdding: .minute, value: 60, to: s) ?? s
        let e2e = cal.date(byAdding: .minute, value: 110, to: s) ?? s
        let p2 = PlanBlock(taskTitle: "Demo: CVL281 — Problems",
                           start: e2s,
                           end: e2e,
                           statusRaw: "planned",
                           deferReasonRaw: nil,
                           actualMinutes: nil,
                           focusScore: nil,
                           interruptions: 0,
                           notes: nil)

        modelContext.insert(p1)
        modelContext.insert(p2)
        try? modelContext.save()
        lastMessage = "Seeded demo blocks."
    }
}
