import SwiftUI

struct ExamDayBanner: View {
    let courseCode: String
    let examStart: Date

    private func hms(_ s: Int) -> String {
        let h = s / 3600
        let m = (s % 3600) / 60
        let sec = s % 60
        if h > 0 {
            return String(format: "%02d:%02d:%02d", h, m, sec)
        } else {
            return String(format: "%02d:%02d", m, sec)
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "flag.checkered")
                .imageScale(.large)
                .foregroundStyle(.orange)

            VStack(alignment: .leading, spacing: 4) {
                Text("Exam today → \(courseCode)")
                    .font(.headline)

                TimelineView(.periodic(from: .now, by: 1)) { context in
                    let remain = max(0, Int(examStart.timeIntervalSince(context.date)))
                    Text("Starts in \(hms(remain))")
                        .font(.subheadline)
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()
        }
        .padding(12)
        .background(.thinMaterial, in: .rect(cornerRadius: 14))
    }
}
