import SwiftUI

public struct PrimaryLargeButton: View {
    private let title: String
    private let action: () -> Void
    private let color: Color

    public init(title: String, action: @escaping () -> Void, color: Color) {
        self.title = title
        self.action = action
        self.color = color
    }

    public var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, minHeight: 88)
                .padding(.horizontal)
                .background(color)
                .cornerRadius(14)
        }
        .buttonStyle(PlainButtonStyle())
        .buttonStyle(PrimaryLargeButtonStyle())
        .accessibilityLabel(Text(title))
    }
}

private struct PrimaryLargeButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.7 : 1.0)
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

#Preview {
    VStack(spacing: 20) {
        PrimaryLargeButton(title: "Continue", action: {}, color: .blue)
        PrimaryLargeButton(title: "Submit", action: {}, color: .green)
    }
    .padding()
    .background(Color(.systemGray6))
}
