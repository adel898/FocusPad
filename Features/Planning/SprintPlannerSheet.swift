import SwiftUI
import SwiftData

struct SprintPlannerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var day: Date = Date()
    @State private var morningStart: String = "09:00"
    @State private var eveningStart: String = "16:00"
    @State private var totalMinutes: Int = 240
    @State private var sliceMinutes: Int = 50

    @State private var status: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Day") {
                    DatePicker("Reference day", selection: $day, displayedComponents: .date)
                }

                Section("Window") {
                    HStack {
                        Text("Morning start")
                        Spacer()
                        TextField("HH:mm", text: $morningStart)
                            .multilineTextAlignment(.trailing)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .keyboardType(.numbersAndPunctuation)
                            .monospacedDigit()
                            .frame(maxWidth: 120)
                    }
                    HStack {
                        Text("Evening start")
                        Spacer()
                        TextField("HH:mm", text: $eveningStart)
                            .multilineTextAlignment(.trailing)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .keyboardType(.numbersAndPunctuation)
                            .monospacedDigit()
                            .frame(maxWidth: 120)
                    }
                }

                Section("Budget") {
                    Stepper("Total minutes: \(totalMinutes)", value: $totalMinutes, in: 60...720, step: 10)
                    Stepper("Slice length: \(sliceMinutes) min", value: $sliceMinutes, in: 15...120, step: 5)
                }

                if !status.isEmpty {
                    Section { Text(status).foregroundStyle(.secondary) }
                }
            }
            .navigationTitle("Sprint Planner")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        do {
                            let count = try PlannerEnginePro.planSprint(
                                context: modelContext,
                                day: day,
                                morningStart: morningStart,
                                eveningStart: eveningStart,
                                totalMinutes: totalMinutes,
                                sliceMinutes: sliceMinutes
                            )
                            status = "Created \(count) blocks."
                        } catch {
                            status = "Failed: \(error.localizedDescription)"
                        }
                    } label: {
                        Text("Generate")
                    }
                }
            }
        }
    }
}
