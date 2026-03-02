import SwiftUI

struct SoundTrainingView: View {
    @Environment(\.dismiss) private var dismiss
    private let backgroundColor = Color(red: 0.86, green: 0.94, blue: 1.0)

    var body: some View {
        ZStack(alignment: .top) {
            backgroundColor
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Text("soundTraining.title")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.primary)

                Text("soundTraining.placeholder")
                    .font(.system(size: 16))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)

                Spacer()

                Button("common.dismiss") {
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
        }
        .navigationTitle("soundTraining.title")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        SoundTrainingView()
    }
}
