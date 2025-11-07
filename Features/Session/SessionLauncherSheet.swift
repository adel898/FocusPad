import SwiftUI
import SwiftData

struct SessionLauncherSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var courseCode: String = ""
    @State private var topic: String = ""
    @State private var selectedKind: StudyKind = .theory
    @State private var minutes: Int = 25
    @State private var appendDateTime: Bool = true

    private var previewTitle: String {
        let base = titleFromFields()
        return appendDateTime ? "\(base) • \(Self.timestamp())" : base
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Session") {
                    TextField("Course code (e.g., CVL281)", text: $courseCode)
                        .textInputAutocapitalization(.characters)

                    TextField("Topic (optional)", text: $topic)

                    Picker("Kind", selection: $selectedKind) {
                        ForEach(StudyKind.allCases, id: \.self) { k in
                            Text(k.title).tag(k)      // لا تستخدم as أو Array(...)
                        }
                    }

                    HStack {
                        Text("Length")
                        Spacer()
                        Text("\(minutes) min")
                            .foregroundStyle(.secondary)
                        Stepper("", value: $minutes, in: 10...180, step: 5)
                            .labelsHidden()
                    }

                    Toggle("Append date/time to note title", isOn: $appendDateTime)
                }

                Section("Preview") {
                    Text(previewTitle)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
            .navigationTitle("Start Focus Session")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Start") { startTapped() }
                        .keyboardShortcut(.defaultAction)
                }
            }
        }
    }

    private func titleFromFields() -> String {
        let left = courseCode.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        let t = topic.trimmingCharacters(in: .whitespacesAndNewlines)
        let right = t.isEmpty ? selectedKind.rawValue : "\(selectedKind.rawValue): \(t)"
        return left.isEmpty ? right : "\(left) — \(right)"
    }

    private func startTapped() {
        let title = previewTitle
        RuntimeSessionManager.shared.start(
            context: modelContext,
            courseCode: courseCode.isEmpty ? nil : courseCode.uppercased(),
            topic: topic.isEmpty ? nil : topic,
            kind: selectedKind,
            title: title,
            minutes: minutes
        )
        dismiss()
    }

    private static func timestamp() -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd HH:mm"
        return f.string(from: .now)
    }
}
