import SwiftUI
import SwiftData

struct ContentView: View {
    // SwiftData context
    @Environment(\.modelContext) private var modelContext

    // UI state
    @State private var morningStart: String = "09:00"
    @State private var eveningStart: String = "16:00"
    @State private var budget: Int = 240           // دقائق اليوم
    @State private var sliceMinutes: Int = 50      // طول الشريحة
    @State private var lastMessage: String = ""

    // جلب البلوكات مرتبة
    @Query(sort: [SortDescriptor(\PlanBlock.start, order: .forward)])
    private var allBlocks: [PlanBlock]

    // بلوكات اليوم فقط
    private var todayBlocks: [PlanBlock] {
        let tz = TimeZone(identifier: "Africa/Cairo") ?? .current
        var cal = Calendar(identifier: .gregorian); cal.timeZone = tz
        let start = cal.startOfDay(for: Date())
        let end = cal.date(byAdding: .day, value: 1, to: start)!
        return allBlocks.filter { $0.start >= start && $0.start < end }
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Planner") {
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
                        Stepper("", value: $budget, in: 60...720, step: 10)
                            .labelsHidden()
                    }
                    HStack {
                        Text("Slice length: \(sliceMinutes) min")
                        Spacer()
                        Stepper("", value: $sliceMinutes, in: 15...120, step: 5)
                            .labelsHidden()
                    }

                    Button {
                        do {
                            let created = try PlannerEnginePro.planToday(
                                context: modelContext,
                                morningStart: morningStart,
                                eveningStart: eveningStart,
                                totalMinutes: budget,
                                sliceMinutes: sliceMinutes
                            )
                            lastMessage = "Planned \(created) blocks."
                        } catch {
                            lastMessage = "Failed to auto-plan: \(error.localizedDescription)"
                        }
                    } label: {
                        Label("Auto-plan today", systemImage: "hammer")
                    }
                }

                if !lastMessage.isEmpty {
                    Section {
                        Text(lastMessage).foregroundStyle(.secondary)
                    }
                }

                Section("Today's Plan") {
                    if todayBlocks.isEmpty {
                        Text("No plan yet.").foregroundStyle(.secondary)
                    } else {
                        ForEach(todayBlocks, id: \.persistentModelID) { b in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(b.taskTitle).font(.headline)
                                Text("\(timeRange(b.start, b.end))  •  \(b.statusRaw)")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .onDelete { idx in
                            for i in idx { modelContext.delete(todayBlocks[i]) }
                            try? modelContext.save()
                        }
                    }
                }
            }
            .navigationTitle("Today")
        }
    }

    // MARK: - Helpers

    private func timeRange(_ start: Date, _ end: Date) -> String {
        let tz = TimeZone(identifier: "Africa/Cairo") ?? .current
        var cal = Calendar(identifier: .gregorian); cal.timeZone = tz
        let f = DateFormatter()
        f.calendar = cal
        f.timeZone = tz
        f.dateFormat = "HH:mm"
        return "\(f.string(from: start))–\(f.string(from: end))"
    }
}
