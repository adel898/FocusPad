import SwiftUI
import SwiftData

struct EndSessionFeedbackSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var coverage: Double = 0.25
    @State private var confidence: Double = 0.10
    @State private var hardestRemaining: Bool = false
    @State private var notes: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Performance") {
                    LabeledSlider(title: "Coverage gained", value: $coverage, range: 0...1, tick: 0.05)
                    LabeledSlider(title: "Confidence gained", value: $confidence, range: 0...1, tick: 0.05)
                    Toggle("Hardest part still remaining", isOn: $hardestRemaining)
                }
                Section("Notes") {
                    TextField("Any quick notes…", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Log Session")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveTapped() }
                        .keyboardShortcut(.defaultAction)
                }
            }
        }
    }

    private func saveTapped() {
        let sess = RuntimeSessionManager.shared
        let log = ProgressLog(
            courseCode: sess.courseCode,
            topicTitleHint: sess.topic ?? sess.title,
            noteRefHint: sess.kind?.shortTag,
            deltaCoverage: coverage,
            deltaConfidence: confidence,
            hardestPartStillRemaining: hardestRemaining,
            loggedAt: .now,
            notes: notes.isEmpty ? nil : notes
        )
        modelContext.insert(log)
        try? modelContext.save()

        ProfileTracker.shared.updateAfterLog(
            courseCode: sess.courseCode,
            deltaCoverage: coverage,
            deltaConfidence: confidence,
            minutes: nil
        )

        dismiss()
    }
}

/// شاشة الإدخال السريع — بدون تعارض أسماء
struct QuickLogSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @ObservedObject private var session = RuntimeSessionManager.shared

    @State private var courseCode: String = ""
    @State private var topicHint: String = ""
    @State private var selectedKind: StudyKind = .theory
    @State private var deltaCoverage: Double = 0.25
    @State private var deltaConfidence: Double = 0.10
    @State private var notes: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Context") {
                    TextField("Course code (e.g., CVL281)", text: $courseCode)
                        .textInputAutocapitalization(.characters)
                    TextField("Topic hint", text: $topicHint)

                    Picker("Kind", selection: $selectedKind) {
                        ForEach(StudyKind.allCases, id: \.self) { k in
                            Text(k.title).tag(k)
                        }
                    }
                }

                Section("Gains") {
                    LabeledSlider(title: "Coverage gained", value: $deltaCoverage, range: 0...1, tick: 0.05)
                    LabeledSlider(title: "Confidence gained", value: $deltaConfidence, range: 0...1, tick: 0.05)
                    TextField("Notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(2...6)
                }
            }
            .navigationTitle("Quick Log")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveTapped() }
                        .keyboardShortcut(.defaultAction)
                }
            }
            .onAppear {
                if let cc = session.courseCode { courseCode = cc }
                if let t = session.topic, !t.isEmpty { topicHint = t } else { topicHint = session.title }
                if let k = session.kind { selectedKind = k }
            }
        }
    }

    private func saveTapped() {
        let log = ProgressLog(
            courseCode: courseCode.isEmpty ? nil : courseCode.uppercased(),
            topicTitleHint: topicHint.isEmpty ? nil : topicHint,
            noteRefHint: selectedKind.shortTag,
            deltaCoverage: deltaCoverage,
            deltaConfidence: deltaConfidence,
            hardestPartStillRemaining: false,
            loggedAt: .now,
            notes: notes.isEmpty ? nil : notes
        )
        modelContext.insert(log)
        try? modelContext.save()

        ProfileTracker.shared.updateAfterLog(
            courseCode: courseCode.isEmpty ? session.courseCode : courseCode.uppercased(),
            deltaCoverage: deltaCoverage,
            deltaConfidence: deltaConfidence,
            minutes: nil
        )

        dismiss()
    }
}

/// سلايدر بعنوان + نسبة — نسخة واحدة فقط
struct LabeledSlider: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let tick: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                Spacer()
                Text(String(format: "%.0f%%", value * 100))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            Slider(value: $value, in: range, step: tick)
        }
    }
}
